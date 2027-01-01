# Version: 1
"""Подготовка изменившейся графики перед упаковкой ресурсов."""

import hashlib
import os
import time
from contextlib import contextmanager
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
CACHE = ROOT / "Tmp/Graphics.hash"


def lock_cache(stream):
    """Задерживаем остальные проходы SjASMPlus до завершения экспорта."""
    stream.seek(0)
    if os.name == "nt":
        import msvcrt

        # Блокировка снимается при закрытии файла, в том числе при ошибке.
        deadline = time.monotonic() + 60
        while True:
            try:
                msvcrt.locking(stream.fileno(), msvcrt.LK_NBLCK, 1)
                return
            except PermissionError:
                if time.monotonic() >= deadline:
                    raise TimeoutError(f"Не удалось дождаться освобождения {CACHE}")
                time.sleep(0.02)
    else:
        import fcntl

        fcntl.flock(stream, fcntl.LOCK_EX)


@contextmanager
def graphics_cache():
    CACHE.parent.mkdir(exist_ok=True)
    with CACHE.open("a+b") as stream:
        lock_cache(stream)
        stream.seek(0)
        yield stream


def checksum(script, source, options):
    """Изменение адресов Kernel не влияет на исходную графику."""
    digest = hashlib.sha256()
    for path in (source, script):
        digest.update(hashlib.sha256(path.read_bytes()).digest())
    digest.update("\0".join(options).encode("utf-8"))
    return digest.digest()


def build_graphics(script, source, options, output_signature, export, *, force):
    """Проверяем и обновляем запись только для вызвавшего скрипта."""
    name = script.stem
    with graphics_cache() as stream:
        saved = {}
        for line in stream.read().decode("ascii", errors="replace").splitlines():
            key, sep, value = line.partition("=")
            if sep:
                saved[key] = value

        inputs = checksum(script, source, options)
        if not force and name in saved:
            outputs = output_signature()
            if outputs and saved[name] == hashlib.sha256(inputs + outputs).hexdigest():
                return 0

        print(f"[graphics] {name}")
        result = export()
        if result != 0:
            return result
        outputs = output_signature()
        if not outputs:
            raise RuntimeError(f"{name}: не все файлы графики созданы")
        if checksum(script, source, options) != inputs:
            raise RuntimeError(f"{name}: исходники изменились во время экспорта")

        # Сохраняем контрольную сумму после успешного экспорта.
        value = hashlib.sha256(inputs + outputs).hexdigest()
        if saved.get(name) != value:
            saved[name] = value
            text = "".join(f"{key}={value}\n" for key, value in sorted(saved.items()))
            stream.seek(0)
            stream.truncate()
            stream.write(text.encode("ascii"))
            stream.flush()
        return 0

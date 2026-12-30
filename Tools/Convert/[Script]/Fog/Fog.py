# Version: 1
"""Экспорт первого ряда Hex1-Fog.aseprite в таблицы .inc и именные столбцы Columns/*.bin.

Ячейки 0..5 и биты D0..D5: E, SE, SW, W, NW, NE. Ячейка 6: центр.
Ячейки 7..12: движение в том же порядке. Кадры 0..7.
Pack.inc подключает таблицы Idle, таблицу рассеивания и общие потоки.
При ORG #0000 метки столбцов дают смещения от начала ресурса.
Нулевое смещение означает отсутствие графики столбца. Раскладка печатается при экспорте.
"""

import argparse
import struct
import sys
import zlib
from functools import lru_cache
from pathlib import Path

PAGE = 16384
PHASES = 8
WIDTH, HEIGHT = 48, 42
COLUMNS = WIDTH // 8
# Точки входа FogColumn уже учитывают скос первого знакоместа.
FIRST_ROWS = (2, 6, 8, 8, 6, 2)
ENTRY_POINTS = {2: "x2_", 6: "x6_", 8: "x8"}
HEADER_SIZE = 2 * 2  # две копии адреса функции, обе DW формирует ассемблер
SIDES = 6
RECON = 7
CELLS = SIDES + RECON
INSET = (22, 20, 18, 15, 13, 11, 9, 6, 4, 2)
DIRECTIONS = ((48, 0), (24, 32), (-24, 32), (-48, 0), (-24, -32), (24, -32))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read_cel(data, images, depth, frame):
    """Связанный кадр заимствует изображение, но сохраняет собственную позицию."""
    _, x, y, _, kind = struct.unpack_from("<HhhBH", data)
    if kind == 1:
        link, = struct.unpack_from("<H", data, 16)
        require(link < frame and images[link] is not None,
                f"Кадр {frame + 1}: неверная ссылка на изображение")
        return (x, y, *images[link][2:])

    require(kind in (0, 2), "Для Fog нужен обычный растровый слой")
    w, h = struct.unpack_from("<HH", data, 16)
    size = w * h * (depth // 8)
    require(0 < size <= 64 * 1024 * 1024, "Недопустимый размер изображения слоя")
    pixels = data[20:]
    if kind == 2:
        decoder = zlib.decompressobj()
        pixels = decoder.decompress(pixels, size + 1)
        require(decoder.eof, "Повреждён сжатый кадр Aseprite")
    require(len(pixels) == size, "Длина изображения слоя не совпадает с размерами")
    return x, y, w, h, pixels


def read_sheet(path, layer_name):
    """Читаем блоки Aseprite без сведения слоя Fog с подложкой back."""
    data = path.read_bytes()
    size, magic, frames, width, height, depth = struct.unpack_from("<I5H", data)
    require(magic == 0xA5E0 and size == len(data), "Неверный заголовок Aseprite")
    require(depth in (8, 32), "Поддерживаются Indexed и RGB")
    require(frames == PHASES, "Для экспорта нужны ровно 8 кадров")
    require(width >= CELLS * WIDTH and (height == 48 or height >= 64),
            "Нужны 13 ячеек 48×48 или 48×64 в первой строке")
    cell_height = 48 if height == 48 else 64
    transparent = data[28]
    alpha = [255] * 256
    layers = []
    target = None
    images, masks = [], []
    pos = 128
    for frame in range(frames):
        length, tag, old_count, _, count = struct.unpack_from("<IHHH2xI", data, pos)
        end = pos + length
        require(tag == 0xF1FA and length >= 16 and end <= size, "Повреждён кадр Aseprite")
        pos += 16
        cel = None
        for _ in range(count or old_count):
            length, kind = struct.unpack_from("<IH", data, pos)
            require(6 <= length <= end - pos, "Повреждён блок Aseprite")
            chunk = data[pos + 6:pos + length]
            pos += length
            if kind == 0x2004:
                flags, layer_type = struct.unpack_from("<HH", chunk)
                n, = struct.unpack_from("<H", chunk, 16)
                name = chunk[18:18 + n].decode("utf-8")
                if name == layer_name:
                    require(target is None, f"Несколько слоёв с именем {name}")
                    require(layer_type == 0 and not flags & 8, "Нужен обычный слой с прозрачностью")
                    target = len(layers)
                layers.append(name)
            elif kind == 0x2019 and depth == 8:
                # Учитываем прозрачность палитры текущего кадра и имена цветов.
                first, last = struct.unpack_from("<II", chunk, 4)
                require(first <= last < 256, "Некорректный диапазон палитры")
                offset = 20
                for index in range(first, last + 1):
                    flags, alpha[index] = struct.unpack_from("<H3xB", chunk, offset)
                    offset += 6
                    if flags & 1:
                        offset += 2 + struct.unpack_from("<H", chunk, offset)[0]
            elif kind == 0x2005 and struct.unpack_from("<H", chunk)[0] == target:
                require(cel is None, "Повтор изображения слоя в одном кадре")
                cel = read_cel(chunk, images, depth, frame)
        require(target is not None, f"Слой {layer_name!r} не найден. Слои: {', '.join(layers)}")
        pos = end
        images.append(cel)
        # Сохраняем пустые кадры и положение обрезанных изображений относительно холста.
        opacity = bytes(0 if i == transparent else a for i, a in enumerate(alpha))
        masks.append(extract(cel, cell_height, depth, opacity))
    return width, height, cell_height, masks


def inset(y):
    distance = min(y, HEIGHT - y)
    return INSET[distance] if distance < len(INSET) else 0


def extract(cel, cell_height, depth, opacity):
    """Один столбец — целое из 42 байт, младший байт соответствует нижней строке."""
    cells = [[0] * COLUMNS for _ in range(CELLS)]
    if cel is None:
        return cells
    x0, y0, w, h, pixels = cel
    for y in range(HEIGHT):
        # Контур повторяет нижнее выравнивание Hex Repeat.
        iy = cell_height - HEIGHT + y - y0
        if not 0 <= iy < h:
            continue
        margin = inset(y)
        for side, columns in enumerate(cells):
            for x in range(margin, WIDTH - margin):
                ix = side * WIDTH + x - x0
                if not 0 <= ix < w:
                    continue
                index = iy * w + ix
                a = opacity[pixels[index]] if depth == 8 else pixels[4 * index + 3]
                if a:
                    columns[x // 8] |= 1 << ((HEIGHT - 1 - y) * 8 + 7 - x % 8)
    return cells


def encode(column, first_rows):
    """Подбираем кратчайший поток, затем наименьшее число команд и байтов OR."""
    data = column.to_bytes(HEIGHT, "little")
    first = 8 - first_rows
    require(not any(data[:first]), "Пиксели попали в скос первого знакоместа")

    @lru_cache(None)
    def pack(row):
        # Прозрачный остаток столбца не требует команд пропуска.
        if not any(data[row:]):
            return 1, 0, 0, b"\xff"

        # Граница знакоместа отсчитывается от низа гекса, включая скос.
        end = min(HEIGHT, (row // 8 + 1) * 8)
        best = None

        def offer(next_row, command, pixels=b""):
            nonlocal best
            size, commands, raw, tail = pack(next_row)
            candidate = (size + 1 + len(pixels), commands + 1, raw + len(pixels),
                         bytes([command]) + pixels + tail)
            if best is None or candidate < best:
                best = candidate

        # Старшие единицы до первого нуля пропускают от 1 до 5 знакомест.
        # В первом знакоместе начальная позиция уже задана точкой входа.
        if row == first or row % 8 == 0:
            for count in range(1, 6):
                stop = (row // 8 + count) * 8
                if stop > HEIGHT or any(data[row:stop]):
                    break
                offer(stop, (0xFF << (8 - count)) & 0xFF)

        # Любая серия ограничена текущим знакоместом, включая предварительный пропуск.
        for begin in range(row, end):
            skip = begin - row
            for stop in range(begin + 1, end + 1):
                pixels = data[begin:stop]
                length = len(pixels) - 1
                # %00SSSLLL, за командой следуют байты для OR.
                offer(stop, (skip << 3) | length, pixels)
                # %01VSSLLL, перед повторением разрешён только чётный пропуск.
                if skip % 2 == 0 and pixels[0] in (0, 0xFF) and pixels == pixels[:1] * len(pixels):
                    value = 0x60 if pixels[0] else 0x40
                    offer(stop, value | ((skip // 2) << 3) | length)
            if data[begin]:
                break
        return best

    return pack(first)[3]


def decode(stream, first_rows):
    """Проверяем поток одного .bin с учётом выбранной точки входа FogColumn."""
    result = bytearray(HEIGHT)
    row, pos = 8 - first_rows, 0
    while pos < len(stream):
        cmd = stream[pos]
        pos += 1
        if cmd == 0xFF:
            require(pos == len(stream), "Лишние байты после конца столбца")
            return bytes(result)
        if cmd & 0x80:
            require(cmd < 0xFC, "Зарезервированный код пропуска знакомест")
            require(row == 8 - first_rows or row % 8 == 0, "Пропуск внутри знакоместа")
            while cmd & 0x80:
                row = (row // 8 + 1) * 8
                cmd = (cmd << 1) & 0xFF
            require(row <= HEIGHT, "Пропуск за границу столбца")
            continue

        length = (cmd & 7) + 1
        skip = ((cmd >> 3) & 3) * 2 if cmd & 0x40 else (cmd >> 3) & 7
        stop = row + skip + length
        require(stop <= HEIGHT and (stop - 1) // 8 == row // 8,
                "Серия пересекает границу знакоместа")
        if cmd & 0x40:
            pixels = bytes([0xFF if cmd & 0x20 else 0]) * length
        else:
            require(pos + length <= len(stream), "Оборванная серия графики")
            pixels = stream[pos:pos + length]
            pos += length
        result[row + skip:stop] = pixels
        row = stop
    raise ValueError("Не найден конец столбца")


def build(masks):
    """Собираем таблицы из реально задействованных сторон и общий словарь."""
    layout, entries = [], []
    for x in range(COLUMNS):
        # Учитываем рисунок во всех фазах. У сторон с нулевым вкладом нет бита индекса.
        bits = [i for i in range(SIDES) if any(frame[i][x] for frame in masks)]
        layout.append((len(entries) * 2, sum(1 << i for i in bits)))
        for frame in masks:
            variants = [0]
            for bit in bits:
                variants += [value | frame[bit][x] for value in variants]
            entries.extend((FIRST_ROWS[x], column) for column in variants)
    recon = len(entries) * 2
    # Рассеивание: сначала номер анимации, затем фаза, затем столбец.
    for side in range(SIDES, CELLS):
        for frame in masks:
            entries.extend(zip(FIRST_ROWS, frame[side]))

    start = len(entries) * 2
    # Ссылка ведёт на первое DW, файл содержит только команды после двух DW.
    # Одинаковые пиксели с разными точками входа требуют разных записей.
    offsets, streams, dictionary = [], {}, {}
    size = start
    for first_rows, column in entries:
        if not column:
            offsets.append(0)
            continue
        key = first_rows, column
        if key not in dictionary:
            stream = encode(column, first_rows)
            dictionary[key] = size
            streams[size] = (first_rows, stream)
            size += HEADER_SIZE + len(stream)
        offsets.append(dictionary[key])
    return offsets, streams, layout, recon, start, size


def verify(offsets, streams, masks, layout, recon):
    """Независимо сравниваем все ссылки с пикселями исходных кадров."""
    decoded = {pos: (rows, decode(stream, rows)) for pos, (rows, stream) in streams.items()}

    def check(offset, x, expected):
        pointer = offsets[offset // 2]
        require(pointer == 0 or pointer in decoded, "Ссылка за пределами графики")
        rows, actual = decoded[pointer] if pointer else (FIRST_ROWS[x], bytes(HEIGHT))
        require(rows == FIRST_ROWS[x] and actual == expected.to_bytes(HEIGHT, "little"),
                f"Ошибка распаковки по смещению таблицы 0x{offset:04X}")

    for phase, frame in enumerate(masks):
        for mask in range(64):
            for x, (base, used) in enumerate(layout):
                # Уплотняем биты номера комбинации в порядке от младшего к старшему.
                index, stride, expected = 0, 1, 0
                for side in range(SIDES):
                    bit = 1 << side
                    if mask & bit:
                        expected |= frame[side][x]
                    if used & bit:
                        if mask & bit:
                            index += stride
                        stride *= 2
                check(base + 2 * (phase * stride + index), x, expected)
        for animation in range(RECON):
            for x, column in enumerate(frame[SIDES + animation]):
                check(recon + (animation * PHASES + phase) * 12 + 2 * x, x, column)


def seam_errors(masks):
    """Сравниваем общие пиксели диагональных стыков при любых начальных фазах."""
    shared = {}
    for side, (dx, dy) in enumerate(DIRECTIONS):
        for y in range(HEIGHT):
            margin = inset(y)
            for x in range(margin, WIDTH - margin):
                shared.setdefault((x - dx, y - dy), []).append((side, x, y))
    errors = []
    for points in shared.values():
        if len(points) < 2:
            continue
        # В одной мировой точке обе видимые клетки граничат с общей закрытой.
        values, details = set(), []
        for side, x, y in points:
            shift = (HEIGHT - 1 - y) * 8 + 7 - x % 8
            bits = "".join(str((frame[side][x // 8] >> shift) & 1) for frame in masks)
            values.update(bits)
            details.append((side, x, y, bits))
        if len(values) > 1:
            errors.append(details)
    return errors


FOG_MACRO = """                ; -----------------------------------------
                ; регистрация уникальных кадров одного столбца
                ; In:
                ;   Type?   - Idle, граница тумана или Recon, рассеивание
                ;   Side?   - направление, сочетание направлений либо Center
                ;   Column? - номер столбца от 0 до 5, для имени файла добавляется буква C
                ;   Frames? - маска кадров анимации, для которых подключается файл столбца
                ;             FOG_F_ALL подключает все кадры, FOG_F4_F7 — с F4 по F7 включительно
                ;             порядок воспроизведения задают таблицы Idle и Recon
                ;
                ;          7    6    5    4    3    2    1    0
                ;       +----+----+----+----+----+----+----+----+
                ;       | F8 | F7 | F6 | F5 | F4 | F3 | F2 | F1 |
                ;       +----+----+----+----+----+----+----+----+
                ;
                ;       F8-F1   [7..0]      - флаг, подключение графики столбца для соответствующего кадра анимации
                ;                             бит 0 соответствует кадру F1, бит 7 соответствует кадру F8
                ;                               0 - графика столбца отсутствует или уже подключена
                ;                               1 - подключить файл графики столбца для этого кадра анимации
                ; -----------------------------------------
FOG_ANIMATION   macro Type?, Side?, Column?, Frames?
                define __FOG_TYPE__ Type?
                define __FOG_SIDE__ Side?
                define __FOG_COLUMN__ Column?
                define __FOG_FRAMES__ Frames?
                lua allpass
                    -- чтение параметров анимации
                    local kind = sj.get_define("__FOG_TYPE__")
                    local side = sj.get_define("__FOG_SIDE__")
                    local column = tonumber(sj.get_define("__FOG_COLUMN__"))
                    -- вычисление маски кадров из выражения ассемблера
                    local frames = _c(sj.get_define("__FOG_FRAMES__"))

                    -- восстановление номера комбинации по направлениям
                    local bits = { E=1, SE=2, SW=4, W=8, NW=16, NE=32, Center=0 }
                    local mask = 0
                    for name in side:gmatch("[^_]+") do
                        mask = mask + bits[name]
                    end

                    -- порядок Idle по столбцам и комбинациям, Recon по направлениям и столбцам
                    local group, variant = column, mask
                    if kind == "Recon" then
                        local order = { Center=6, E=7, SE=8, SW=9, W=10, NW=11, NE=12 }
                        group, variant = order[side], column
                    end

                    -- выбор точки входа по числу строк первого знакоместа
                    local entries = { @ENTRIES@ }
                    local entry = "Kernel.Hex.FogColumn." .. entries[column + 1]

                    -- регистрация только первых вхождений графики
                    for frame = 1, 8 do
                        if frames % 2 == 1 then
                            -- формирование имени файла и локальной метки
                            local suffix = "_F" .. frame .. "_C" .. column
                            local file = kind .. "_" .. side .. suffix .. ".bin"
                            local label = "." .. kind:sub(1, 1) .. "_" .. side .. suffix
                            -- сокращение длинных меток по тому же правилу, что и в таблицах
                            if #label > 15 then
                                label = string.format(".I_M%02X", mask) .. suffix
                            end
                            -- сохранение порядка первого появления в таблицах
                            local key = (group * 8 + frame - 1) * 64 + variant
                            FogColumns[key] = { label = label, entry = entry, file = file }
                        end
                        -- переход к следующему биту маски кадров
                        frames = math.floor(frames / 2)
                    end
                endlua
                undefine __FOG_TYPE__
                undefine __FOG_SIDE__
                undefine __FOG_COLUMN__
                undefine __FOG_FRAMES__
                endm

                ; подготовка списка столбцов на текущем проходе
                lua allpass
                    FogColumns = {}
                endlua"""


FOG_INCLUDE = """                ; подключение графики в порядке исходных таблиц
                lua allpass
                    -- сортировка заполненных позиций без пустых и повторяющихся столбцов
                    local keys = {}
                    for key in pairs(FogColumns) do
                        table.insert(keys, key)
                    end
                    table.sort(keys)
                    -- подключение каждого файла один раз
                    for _, key in ipairs(keys) do
                        local col = FogColumns[key]
                        -- первая копия для RESTORE_BC, вторая для перехода через RET Z
                        _pl(string.format("%-16sDW %s", col.label, col.entry))
                        _pl("                DW " .. col.entry)
                        _pl('                incbin "Columns/' .. col.file .. '"')
                    end
                    FogColumns = nil
                endlua"""


def export_tables(folder, offsets, streams, layout, recon):
    """Выводим символические ссылки и потоки, не изменяя Include.inc и Pack.inc."""
    # общий поток получает имя по первому использованию в таблицах
    directions = ("E", "SE", "SW", "W", "NW", "NE")
    labels = {0: "FOG_COLUMN_NONE"}
    filenames = {}
    animations = {}
    bearings = dict(zip(directions, ("восток", "юго-восток", "юго-запад", "запад", "северо-запад", "северо-восток")))
    bearings["Center"] = "из центра во все стороны"

    def annotated(code, description):
        return f"{code:80}; {description}"

    def register(index, kind, sides, phase, x):
        pos = offsets[index]
        if pos:
            require(streams[pos][0] == FIRST_ROWS[x], "Несовпадение точки входа столбца")
        if pos in labels:
            return
        # кадр соответствует шкале Aseprite, столбец отсчитываем от левого края
        name = f"{kind}_{'_'.join(sides)}_F{phase + 1}_C{x}"
        filenames[pos] = name + ".bin"
        # Сохраняем полное имя файла и сокращаем только локальную метку потока.
        local = f".{kind[0]}_{'_'.join(sides)}_F{phase + 1}_C{x}"
        if len(local) > 15:
            mask = sum(1 << directions.index(side) for side in sides)
            local = f".I_M{mask:02X}_F{phase + 1}_C{x}"
        labels[pos] = "Columns" + local
        # Включаем кадр только при первом использовании потока во всех таблицах.
        key = kind, tuple(sides), x
        animations[key] = animations.get(key, 0) | (1 << phase)

    # восстанавливаем стороны из уплотнённого индекса каждой комбинации Idle
    for x, (base, used) in enumerate(layout):
        active = [name for bit, name in enumerate(directions) if used & (1 << bit)]
        stride = 1 << len(active)
        for phase in range(PHASES):
            for index in range(stride):
                sides = [name for bit, name in enumerate(active) if index & (1 << bit)]
                register(base // 2 + phase * stride + index, "Idle", sides, phase, x)
    for i, side in enumerate(("Center", *directions)):
        for phase in range(PHASES):
            for x in range(COLUMNS):
                register(recon // 2 + (i * PHASES + phase) * COLUMNS + x, "Recon", [side], phase, x)
    require(len(set(labels.values())) == len(labels), "Повтор метки столбца")
    # Определяем ширину поля по самой длинной ссылке в обеих таблицах.
    field_width = max(map(len, labels.values())) + 2

    def emit(lines, label, values):
        # Переносим длинные серии, оставляя метку на первой строке данных.
        for index in range(0, len(values), 8):
            prefix = label if index == 0 else ""
            row = values[index:index + 8]
            # Выравниваем начало каждого операнда DW, не добавляя пробелы в конце строки.
            text = "".join((value + ",").ljust(field_width) for value in row[:-1]) + row[-1]
            lines.append(f"{prefix:16}DW " + text)

    def table(lines, name, base, stride, description):
        # Описываем таблицу у метки, чтобы длина строки DW не смещала комментарий.
        lines.append(f"{name:16}; {description}")
        # Сохраняем все фазы, включая пустую последнюю фазу рассеивания.
        for phase in range(PHASES):
            first = base // 2 + phase * stride
            refs = [labels[p] for p in offsets[first:first + stride]]
            emit(lines, "", refs)

    # Определяем номера битов и маски направлений один раз для всех столбцов.
    idle = [annotated(f"{labels[0]:16}EQU #0000", "графика столбца отсутствует"), ""]
    flags = tuple(f"FOG_IDLE_{name}" for name in directions)
    for bit, name in enumerate(directions):
        label = flags[bit] + "_BIT"
        idle.append(annotated(f"{label:16}EQU 0x{bit:02X}", bearings[name]))
    idle.append("")
    for label in flags:
        idle.append(f"{label:16}EQU 1 << {label}_BIT")
    idle.append("")
    idle.append(annotated("Idle            EQU $", "таблицы смещений столбцов анимации границы тумана"))
    for x, (base, used) in enumerate(layout):
        # Объединяем направления, присутствующие хотя бы в одном кадре столбца.
        bits = [bit for bit in reversed(range(SIDES)) if used & (1 << bit)]
        stride = 1 << len(bits)
        terms = " | ".join(flags[bit] for bit in bits) or "0"
        idle.append(f".Mask{x}          EQU {terms}")
        table(idle, f".C{x}", base, stride, f"смещения графики столбца C{x}")
        idle.append("")
    movement = [
        annotated("Recon           EQU $", "таблицы смещений столбцов рассеивания тумана"),
        "                ; для каждого кадра храним шесть смещений слева направо",
    ]
    for i, name in enumerate(("Center", "E", "SE", "SW", "W", "NW", "NE")):
        table(movement, "." + name, recon + i * PHASES * COLUMNS * 2, COLUMNS,
              f"рассеивание, {bearings[name]}, смещения столбцов C0..C5 по кадрам")
        movement.append("")
    # Каждый уникальный непустой столбец сохраняем вместе с командой конца потока.
    directory = folder / "Columns"
    directory.mkdir(parents=True, exist_ok=True)
    columns = [
        "                ; -----------------------------------------",
        "                ; формат упаковки столбца тумана",
        "                ; метка указывает на первую из двух копий адреса функции",
        "                ; первая копия сохраняется в BC для защиты при прерывании, вторая используется RET Z",
        "                ; после двух DW идут команды файла .bin, строки расположены снизу вверх",
        "                ; столбец      C0     C1     C2     C3     C4     C5",
        "                ; функция      x2_    x6_    x8     x8     x6_    x2_",
        "                ; скос         6      2      0      0      2      6",
        "                ; скос уже учтён точкой входа, в потоке он не повторяется",
        "                ; одна серия не пересекает границу знакоместа",
        "                ; -----------------------------------------",
        "                ; управляющий байт столбца тумана",
        "                ;",
        "                ;          7    6    5    4    3    2    1    0",
        "                ;       +----+----+----+----+----+----+----+----+",
        "                ;       | SK | RP | VL | P4 | P3 | P2 | P1 | P0 |",
        "                ;       +----+----+----+----+----+----+----+----+",
        "                ;",
        "                ;       SK      [7]         - флаг, пропуск знакомест",
        "                ;       RP      [6]         - флаг, повторение значения",
        "                ;       VL      [5]         - значение при повторении",
        "                ;                               0 - #00",
        "                ;                               1 - #FF",
        "                ;       P4-P0   [4..0]      - параметры команды",
        "                ; -----------------------------------------",
        "                ;       %000SSLLL           - вывод через OR после пропуска от 0 до 3 строк",
        "                ;       %001SSLLL           - вывод через OR после пропуска от 4 до 7 строк",
        "                ;       %010SSLLL           - пропуск прозрачных строк без обращения к экрану",
        "                ;       %011SSLLL           - заливка строк значением #FF без чтения экрана",
        "                ;",
        "                ;       N = LLL + 1, количество строк от 1 до 8",
        "                ;       %00SSSLLL           - код = (пропуск << 3) | (N - 1), далее N байтов графики",
        "                ;       %01VSSLLL           - код = #40 | (V << 5) | (пропуск / 2 << 3) | (N - 1)",
        "                ;                             пропуск перед повторением равен 0, 2, 4 или 6 строкам",
        "                ;                             байты графики за командой повторения отсутствуют",
        "                ;",
        "                ;       %100xxxxx           - пропуск одного знакоместа",
        "                ;       %101xxxxx           - пропуск одного знакоместа",
        "                ;       %110xxxxx           - пропуск двух знакомест",
        "                ;       %1110xxxx           - пропуск трёх знакомест",
        "                ;       %11110xxx           - пропуск четырёх знакомест",
        "                ;       %111110xx           - пропуск пяти знакомест",
        "                ;       %1111110x           - резерв",
        "                ;       %11111110           - резерв",
        "                ;       %11111111           - конец столбца",
        "                ;",
        "                ; старшие единицы до первого нуля задают количество пропускаемых знакомест",
        "                ; в первом знакоместе пропускаются только строки после скоса",
        "                ; внутри графики #FF задаёт восемь установленных пикселей",
        "                ; в конце столбца пропуск прозрачных строк не записывается",
        "                ; FOG_COLUMN_NONE в таблице означает отсутствие графики столбца",
        "                ; -----------------------------------------",
        "                ; имя по первому использованию, F1..F8 — номер кадра анимации",
        "                ; C0..C5 — столбцы гекса слева направо, ширина каждого столбца 8 пикселей",
        "                ; столбец      C0     C1     C2     C3     C4     C5",
        "                ; пиксели X   0..7  8..15 16..23 24..31 32..39 40..47",
        "                ; I — граница тумана, R — рассеивание, M — маска направлений в шестнадцатеричном виде",
    ]
    # Связываем номера кадров Aseprite с битами маски подключения файлов.
    frame_flags = [f"FOG_F{i + 1}" for i in range(PHASES)]
    columns.append("")
    for bit, flag in enumerate(frame_flags):
        label = flag + "_BIT"
        columns.append(annotated(f"{label:16}EQU 0x{bit:02X}", f"флаг, подключение графики кадра анимации F{bit + 1}"))
    columns.append("")
    for flag in frame_flags:
        columns.append(f"{flag:16}EQU 1 << {flag}_BIT")
    columns.append("")
    columns.append(annotated("FOG_F_ALL       EQU 0xFF", "все кадры анимации"))

    # Объединяем соседние кадры и сохраняем разрывы между сериями.
    ranges = {}
    expressions = {}
    for frames in sorted(set(animations.values())):
        if frames == (1 << PHASES) - 1:
            expressions[frames] = "FOG_F_ALL"
            continue
        terms = []
        bit = 0
        while bit < PHASES:
            # Ищем первый установленный бит очередной серии.
            if not frames & (1 << bit):
                bit += 1
                continue
            first = bit
            while bit < PHASES and frames & (1 << bit):
                bit += 1
            # Для одиночного кадра уже есть константа FOG_F1..FOG_F8.
            if bit == first + 1:
                terms.append(frame_flags[first])
            else:
                label = f"FOG_F{first + 1}_F{bit}"
                ranges[first, bit] = label
                terms.append(label)
        expressions[frames] = " | ".join(terms)

    # Объявляем только используемые диапазоны до первого вызова макроса.
    for (first, end), label in sorted(ranges.items()):
        mask = (1 << end) - (1 << first)
        columns.append(annotated(f"{label:16}EQU 0x{mask:02X}", f"кадры анимации с F{first + 1} по F{end} включительно"))
    columns.append("")
    # Единственный источник порядка точек входа для упаковки и макроса ассемблера.
    functions = ", ".join(f'"{ENTRY_POINTS[rows]}"' for rows in FIRST_ROWS)
    columns.extend(FOG_MACRO.replace("@ENTRIES@", functions).splitlines())
    columns.append(annotated("Columns         EQU $", "общие потоки графики для таблиц Idle и Recon"))
    # Группируем кадры первого использования по анимации и номеру столбца.
    for (kind, sides, x), frames in animations.items():
        side = "_".join(sides)
        purpose = "граница тумана" if kind == "Idle" else "рассеивание"
        description = f"{purpose}, {', '.join(bearings[s] for s in sides)}, столбец C{x}"
        terms = expressions[frames]
        call = f"                FOG_ANIMATION {kind + ',':7}{side + ',':17}{x}, {terms}"
        columns.append(annotated(call, description))
    columns.extend(FOG_INCLUDE.splitlines())
    # Сохраняем графику под исходными именами независимо от группировки вызовов.
    for pos, (_, content) in streams.items():
        target = directory / filenames[pos]
        if not target.exists() or target.read_bytes() != content:
            target.write_bytes(content)
    print(f"{directory} ({len(streams)} .bin)")

    # Подключаем только столбцы, на которые ссылаются текущие таблицы.
    for name, lines in (("Idle", idle), ("Recon", movement), ("Columns", columns)):
        target = folder / (name + ".inc")
        content = ("\r\n".join(lines).rstrip() + "\r\n").encode("utf-8")
        if not target.exists() or target.read_bytes() != content:
            target.write_bytes(content)
        print(target)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Исходный файл .aseprite")
    folder = Path(__file__).resolve().parent
    parser.add_argument("-o", "--output", type=Path, default=folder, help="Каталог таблиц и графики, по умолчанию рядом с Fog.py")
    parser.add_argument("--layer", default="Fog", help="Имя слоя тумана")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--info", action="store_true", help="Расчёт размера без записи")
    mode.add_argument("--verify", action="store_true", help="Проверка упаковки и стыков без записи")
    args = parser.parse_args()
    width, height, cell, masks = read_sheet(args.source, args.layer)
    offsets, streams, layout, recon, start, total = build(masks)
    free = PAGE - total
    unique, empty = len(streams), offsets.count(0)
    repeat = len(offsets) - empty - unique
    headers = unique * HEADER_SIZE
    graphics = total - start - headers
    line = "-" * 38

    def show(name, value):
        print(f"{name:<23}{str(value):>15}")

    print(args.source.name, line, sep="\n")
    show("Canvas", f"{width} x {height}")
    show("Cell", f"{WIDTH} x {cell}")
    show("Hex", f"{WIDTH} x {HEIGHT}")
    show("Frames", len(masks))
    show("Idle", SIDES)
    show("Recon", RECON)
    print(line)
    show("Idle combinations", 1 << SIDES)
    show("Unique columns", unique)
    show("Duplicate columns", repeat)
    show("Empty columns", empty)
    show("Graphics savings", f"{100 * (1 - (graphics + headers) / (start // 2 * HEIGHT)):.1f} %")
    print(line)
    show("Idle table", f"{recon} B")
    show("Recon table", f"{start - recon} B")
    show("Function addresses", f"{headers} B")
    show("Graphics", f"{graphics} B")
    print(line)
    show("Total", f"{total} B")
    show("Available", f"{PAGE} B")
    show("Free" if free >= 0 else "Overflow", f"{abs(free)} B")
    print(line)
    for x, (base, used) in enumerate(layout):
        show(f"Idle {x}   %{used:06b}", f"0x{base:04X}")
    show("Recon offset", f"0x{recon:04X}")
    show("Graphics offset", f"0x{start:04X}")
    print(line)
    # Макрос COMPRESSED_ASSET требует строгое неравенство Size < BankSize.
    require(free > 0, "Размер ресурса должен быть меньше 16 КБ. Файлы не записаны.")
    if args.info:
        return 0

    verify(offsets, streams, masks, layout, recon)
    show("Column verification", "OK")
    errors = seam_errors(masks)
    show("Idle seam mismatches", len(errors))
    if errors:
        print("Внимание: при независимых фазах возможны расхождения на стыках Idle.",
              file=sys.stderr)
    if args.verify:
        if errors:
            print("Canvas (x,y), frames 1..8, 1 = fog")
            names = ("E", "SE", "SW", "W", "NW", "NE")
            for pair in errors:
                print("  /  ".join(
                    f"{names[i]} ({i * WIDTH + x},{cell - HEIGHT + y}) {bits}"
                    for i, x, y, bits in pair))
        return 1 if errors else 0

    export_tables(args.output, offsets, streams, layout, recon)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, struct.error, zlib.error, IndexError) as error:
        print(f"Ошибка: {error}", file=sys.stderr)
        sys.exit(1)

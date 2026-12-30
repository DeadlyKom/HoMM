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
from pathlib import Path

PAGE = 16384
PHASES = 8
WIDTH, HEIGHT = 48, 42
COLUMNS = WIDTH // 8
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


def encode(column):
    """После INC A код FF завершает поток. Старший бит выбирает пропуск."""
    data = column.to_bytes(HEIGHT, "little")
    out = bytearray()
    i = 0
    while i < HEIGHT:
        start = i
        while i < HEIGHT and not data[i]:
            i += 1
        if i == HEIGHT:
            break
        if i > start:
            out.append(0x80 + i - start - 1)
        start = i
        while i < HEIGHT and data[i]:
            i += 1
        out.append(i - start - 1)
        out.extend(data[start:i])
    out.append(0xFF)
    return out


def decode(data, pointer, start):
    """Восстанавливаем столбец непосредственно по ссылке из готовой таблицы."""
    if pointer == 0:
        return bytes(HEIGHT)
    require(start <= pointer < len(data), "Ссылка за пределами графики")
    result = bytearray(HEIGHT)
    row = 0
    while pointer < len(data):
        command = data[pointer] + 1
        pointer += 1
        if command == 256:
            return bytes(result)
        length = command & 127
        require(length and row + length <= HEIGHT, "Некорректная длина серии")
        if command < 128:
            require(pointer + length <= len(data), "Оборванная серия пикселей")
            result[row:row + length] = data[pointer:pointer + length]
            pointer += length
        row += length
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
            entries.extend(variants)
    recon = len(entries) * 2
    # Рассеивание: сначала номер анимации, затем фаза, затем столбец.
    for side in range(SIDES, CELLS):
        for frame in masks:
            entries.extend(frame[side])

    start = len(entries) * 2
    out = bytearray(start)
    offsets = {0: 0}
    for i, column in enumerate(entries):
        if column not in offsets:
            offsets[column] = len(out)
            out.extend(encode(column))
        # Переполнение страницы показываем до записи файла, без усечения смещений.
        if offsets[column] <= 0xFFFF:
            struct.pack_into("<H", out, 2 * i, offsets[column])
    return out, layout, recon, start, len(offsets) - 1, entries.count(0)


def verify(data, masks, layout, recon, start):
    """Читаем таблицы, независимо пересчитываем OR всех исходных масок."""
    def check(offset, expected):
        pointer, = struct.unpack_from("<H", data, offset)
        actual = decode(data, pointer, start)
        require(actual == expected.to_bytes(HEIGHT, "little"),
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
                check(base + 2 * (phase * stride + index), expected)
        for animation in range(RECON):
            for x, column in enumerate(frame[SIDES + animation]):
                check(recon + (animation * PHASES + phase) * 12 + 2 * x, column)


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
                            FogColumns[key] = label .. ' incbin "Columns/' .. file .. '"'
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
                        _pl(FogColumns[key])
                    end
                    FogColumns = nil
                endlua"""


def export_tables(folder, data, layout, recon, start):
    """Выводим символические ссылки и потоки, не изменяя Include.inc и Pack.inc."""
    # общий поток получает имя по первому использованию в таблицах
    offsets = [entry[0] for entry in struct.iter_unpack("<H", data[:start])]
    positions = sorted(set(offsets) - {0})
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
        "                ; формат упаковки столбца графики",
        "                ; строки идут снизу вверх, бит 7 соответствует левому пикселю",
        "                ; поток состоит из команд и байтов графики",
        "                ;",
        "                ; кодовый байт",
        "                ;",
        "                ;          7    6    5    4    3    2    1    0",
        "                ;       +----+----+----+----+----+----+----+----+",
        "                ;       | S  | L6 | L5 | L4 | L3 | L2 | L1 | L0 |",
        "                ;       +----+----+----+----+----+----+----+----+",
        "                ;",
        "                ;       S       [7]         - флаг, пропуск строк",
        "                ;                               0 - вывод N байтов графики через OR",
        "                ;                               1 - пропуск N строк без чтения графики и записи в буфер",
        "                ;       L6-L0   [6..0]      - количество строк в серии минус единица",
        "                ;                             N = (код AND #7F) + 1",
        "                ;",
        "                ; формирование кодового байта",
        "                ;       S = 0               - код = N - 1, следом идут N байтов графики",
        "                ;       S = 1               - код = #80 OR (N - 1)",
        "                ;       #FF                 - конец столбца",
        "                ;",
        "                ; разбор кодового байта на Z80",
        "                ; INC A    восстановить N в младших семи битах",
        "                ; RET Z    выход, если кодовый байт равен #FF",
        "                ; ADD A,A  флаг переноса C = S, в аккумуляторе A = 2 * N",
        "                ;",
        "                ; каждый байт графики задаёт одну строку из восьми пикселей",
        "                ; внутри серии графики #FF задаёт восемь установленных битов",
        "                ; пропуск нулевых строк в конце столбца не записывается",
        "                ; FOG_COLUMN_NONE в таблице означает отсутствие графики столбца",
        "                ;",
        "                ; пример потока #83 #03 #03 #07 #0F #1F #FF",
        "                ; #83 = %10000011 пропустить 3 + 1 строки",
        "                ; #03 = %00000011 вывести 3 + 1 байта графики",
        "                ; #03 #07 #0F #1F данные четырёх строк",
        "                ; #FF             завершить вывод столбца",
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
    columns.extend(FOG_MACRO.splitlines())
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
    for pos, end in zip(positions, positions[1:] + [len(data)]):
        target = directory / filenames[pos]
        content = data[pos:end]
        if not target.exists() or target.read_bytes() != content:
            target.write_bytes(content)
    print(f"{directory} ({len(positions)} .bin)")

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
    data, layout, recon, start, unique, empty = build(masks)
    free = PAGE - len(data)
    repeat = start // 2 - empty - unique
    graphics = len(data) - start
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
    show("Graphics savings", f"{100 * (1 - graphics / (start // 2 * HEIGHT)):.1f} %")
    print(line)
    show("Idle table", f"{recon} B")
    show("Recon table", f"{start - recon} B")
    show("Graphics", f"{graphics} B")
    print(line)
    show("Total", f"{len(data)} B")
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

    verify(data, masks, layout, recon, start)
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

    export_tables(args.output, data, layout, recon, start)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, struct.error, zlib.error, IndexError) as error:
        print(f"Ошибка: {error}", file=sys.stderr)
        sys.exit(1)

# Version: 1

# Назначение:
#   подготовка спрайтов гексагонов для "поля боя"
#
# Позиция на экране:
#   - гексагон 24×21 прижат к нижнему краю области экспорта
#   - строки Y=0…2 пустые, гексагон занимает Y=3…23
#   - обычный гексагон занимает X=0…23
#   - смещённый гексагон занимает X=4…27
#
# Атрибуты:
#   - обычный спрайт использует все 9 атрибутов исходной области
#   - смещённый спрайт использует 4 атрибута среднего ряда знакомест
#   - из готового смещённого спрайта берутся байты AttributeData с индексами 4…7
#   - при автоматическом сдвиге берутся три атрибута среднего ряда
#     обычного спрайта, последний повторяется, A, B, C → A, B, C, C
#
# Методы вывода:
#   Hex
#   HexShift
#   - Hex выводит обычный спрайт
#   - HexShift выводит спрайт со сдвигом на 4 пикселя вправо
#   - целые пиксельные байты копируются через LD
#   - частично заполненные пиксельные байты накладываются через OR
#
# Ограничения:
#   - область экспорта обычного спрайта — 24×24 пикселя
#   - область экспорта готового смещённого спрайта — 32×24 пикселя
#   - обычный спрайт содержит 72 байта InkData и 9 байтов AttributeData
#   - готовый смещённый спрайт содержит 96 байтов InkData и 12 байтов AttributeData
#
# Формат данных:
#   - файл .bin не содержит заголовка
#   - один тайл занимает 136 байтов
#   - обычный спрайт начинается с #00, смещённый — с #40
#   - пиксельные строки гексагона нумеруются от 0 до 20
#   - строки хранятся в порядке вывода, 0…4, 12…5, 13…20
#   - порядок байтов внутри строки соответствует змейке рендера
#
#   Hex:
#     - 64 байта, из них 55 байтов пикселей и 9 атрибутов
#     - верхние атрибуты чередуются с пикселями 4-го ряда справа налево
#     - средние атрибуты идут после 5-го ряда слева направо
#     - нижние атрибуты идут после 20-го ряда слева направо
#
#   HexShift:
#     - 72 байта, из них 68 байтов пикселей и 4 атрибута
#     - атрибуты идут после 5-го ряда слева направо
#
# Свойства:
#   SprName — имя спрайта:
#     - Name — обязательная запись обычного спрайта
#     - Name_shift — необязательная запись готового смещённого спрайта того же тайла
#
# Подготовка данных:
#   - Export.json читается из каталога скрипта
#   - из каждой записи читаются InkData и AttributeData
#   - из InkData берётся 21 пиксельная строка начиная с Y=3
#   - биты за контуром гексагона обнуляются встроенной маской
#   - при наличии Name_shift используются его пиксели и атрибуты
#   - без Name_shift пиксели Name сдвигаются вправо на 4 пикселя,
#     каждая трёхбайтовая строка становится четырёхбайтовой
#   - результат сохраняется в один .bin на тайл
#   - имя файла берётся из SprName обычного спрайта, пробелы заменяются на '_',
#     имя приводится к нижнему регистру, недопустимые символы удаляются

import os
import re
import json

SHIFT_SUFFIX = "_shift"
TOP_MASKS = (
    (0x00, 0x3C, 0x00),
    (0x00, 0xFF, 0x00),
    (0x03, 0xFF, 0xC0),
    (0x0F, 0xFF, 0xF0),
    (0x3F, 0xFF, 0xFC),
)
PIXEL_MASKS = TOP_MASKS + ((0xFF, 0xFF, 0xFF),) * 11 + TOP_MASKS[::-1]


def shift_row(row):
    """
    Формирует четырёхбайтовую строку из трёхбайтовой со сдвигом на 4 пикселя вправо.
    """
    # Добавляем четыре пустых пикселя с каждой стороны строки.
    return (int.from_bytes(bytes(row), "big") << 4).to_bytes(4, "big")


SHIFTED_MASKS = tuple(shift_row(row) for row in PIXEL_MASKS)


def load_sprite(base_dir, sprite, masks):
    """
    Читает пиксели и атрибуты спрайта из файлов экспорта.
    Возвращает строки гексагона с обнулёнными битами за контуром и исходные атрибуты.
    """
    row_bytes = len(masks[0])
    width = row_bytes * 8
    name = sprite["SprName"]
    if (sprite["SprWidth"], sprite["SprHeight"]) != (width, 24):
        raise ValueError(f"{name!r}: ожидается область экспорта {width}×24")

    with open(os.path.join(base_dir, sprite["InkData"]), "rb") as file:
        ink = file.read()
    with open(os.path.join(base_dir, sprite["AttributeData"]), "rb") as file:
        attributes = file.read()
    if len(ink) != 24 * row_bytes:
        raise ValueError(f"{name!r}: InkData должен содержать {24 * row_bytes} байт")
    if len(attributes) != 3 * row_bytes:
        raise ValueError(f"{name!r}: AttributeData должен содержать {3 * row_bytes} байт")

    # Три верхние строки дают нужное выравнивание по знакоместам.
    # Обнуляем пиксели вне контура, чтобы OR сохранял фон на стыках.
    rows = []
    for y, row_mask in enumerate(masks, start=3):
        start = y * row_bytes
        rows.append(bytes(value & mask for value, mask in zip(
            ink[start:start + row_bytes], row_mask)))
    return rows, attributes


def append_row(data, row, columns):
    """
    Добавляет в выходные данные байты пиксельной строки в порядке указанных столбцов.
    """
    data.extend(row[column] for column in columns)


def pack_normal(rows, attributes):
    """
    Формирует 64 байта обычного спрайта в порядке чтения Hex.
    Верхние атрибуты чередуются с пикселями 4-го ряда, остальные записываются между группами строк.
    """
    data = bytearray((rows[0][1], rows[1][1]))
    append_row(data, rows[2], (1, 2, 0))
    data.extend(rows[3])

    # В 4-м ряду пиксели и атрибуты чередуются справа налево.
    for column in (2, 1, 0):
        data.extend((rows[4][column], attributes[column]))

    for y in range(12, 4, -1):
        data.extend(rows[y][::-1] if y & 1 else rows[y])
    data.extend(attributes[3:6])

    for y in range(13, 19):
        data.extend(rows[y] if y & 1 else rows[y][::-1])
    data.extend((rows[19][1], rows[20][1]))
    data.extend(attributes[6:9])
    return data


def pack_shifted(rows, middle_attributes):
    """
    Формирует 72 байта смещённого спрайта в порядке чтения HexShift.
    После пикселей 5-го ряда записывает четыре атрибута среднего ряда знакомест слева направо.
    """
    data = bytearray()
    for y in range(4):
        columns = (2, 1) if y & 1 else (1, 2)
        append_row(data, rows[y], columns)
    data.extend(rows[4][::-1])

    for y in range(12, 4, -1):
        data.extend(rows[y][::-1] if y & 1 else rows[y])
    data.extend(middle_attributes)

    for y in range(13, 17):
        data.extend(rows[y] if y & 1 else rows[y][::-1])
    for y in range(17, 21):
        columns = (1, 2) if y & 1 else (2, 1)
        append_row(data, rows[y], columns)
    return data


def main():
    """
    Читает Export.json и сохраняет пару спрайтов каждого тайла в отдельный .bin.
    При отсутствии готового смещённого спрайта формирует его из обычного.
    """
    base_dir = os.path.dirname(os.path.abspath(__file__))
    json_path = os.path.join(base_dir, "Export.json")

    with open(json_path, "r", encoding="utf-8") as file:
        export = json.load(file)

    sprites = {}
    for sprite in export:
        name = re.sub(r'[\\/*?:"<>|]', "", sprite["SprName"]).replace(" ", "_").lower()
        if not name or name in sprites:
            raise ValueError(f"Недопустимое или повторяющееся имя {sprite['SprName']!r}")
        sprites[name] = sprite

    outputs = {}
    for name, sprite in sprites.items():
        if name.endswith(SHIFT_SUFFIX):
            normal_name = name[:-len(SHIFT_SUFFIX)]
            if normal_name not in sprites or normal_name.endswith(SHIFT_SUFFIX):
                raise ValueError(f"Для {name!r} отсутствует обычный спрайт {normal_name!r}")
            continue

        normal_rows, normal_attributes = load_sprite(base_dir, sprite, PIXEL_MASKS)
        normal = pack_normal(normal_rows, normal_attributes)

        shifted_sprite = sprites.get(name + SHIFT_SUFFIX)
        if shifted_sprite is None:
            shifted_rows = [shift_row(row) for row in normal_rows]
            left, center, right = normal_attributes[3:6]
            middle_attributes = bytes((left, center, right, right))
        else:
            shifted_rows, shifted_attributes = load_sprite(base_dir, shifted_sprite, SHIFTED_MASKS)
            middle_attributes = shifted_attributes[4:8]

        shifted = pack_shifted(shifted_rows, middle_attributes)
        if len(normal) != 64 or len(shifted) != 72:
            raise ValueError(f"{name!r}: ожидается 64 + 72 байта данных")
        outputs[name] = normal + shifted

    for name, data in outputs.items():
        file_name = os.path.join(base_dir, f"{name}.bin")
        with open(file_name, "wb") as file:
            file.write(data)


if __name__ == "__main__":
    main()

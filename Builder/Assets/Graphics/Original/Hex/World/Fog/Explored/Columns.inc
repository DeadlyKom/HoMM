                ; -----------------------------------------
                ; формат упаковки столбца графики
                ; строки идут снизу вверх, бит 7 соответствует левому пикселю
                ; поток состоит из команд и байтов графики
                ;
                ; кодовый байт
                ;
                ;          7    6    5    4    3    2    1    0
                ;       +----+----+----+----+----+----+----+----+
                ;       | S  | L6 | L5 | L4 | L3 | L2 | L1 | L0 |
                ;       +----+----+----+----+----+----+----+----+
                ;
                ;       S       [7]         - флаг, пропуск строк
                ;                               0 - вывод N байтов графики через OR
                ;                               1 - пропуск N строк без чтения графики и записи в буфер
                ;       L6-L0   [6..0]      - количество строк в серии минус единица
                ;                             N = (код AND #7F) + 1
                ;
                ; формирование кодового байта
                ;       S = 0               - код = N - 1, следом идут N байтов графики
                ;       S = 1               - код = #80 OR (N - 1)
                ;       #FF                 - конец столбца
                ;
                ; разбор кодового байта на Z80
                ; INC A    восстановить N в младших семи битах
                ; RET Z    выход, если кодовый байт равен #FF
                ; ADD A,A  флаг переноса C = S, в аккумуляторе A = 2 * N
                ;
                ; каждый байт графики задаёт одну строку из восьми пикселей
                ; внутри серии графики #FF задаёт восемь установленных битов
                ; пропуск нулевых строк в конце столбца не записывается
                ; FOG_COLUMN_NONE в таблице означает отсутствие графики столбца
                ;
                ; пример потока #83 #03 #03 #07 #0F #1F #FF
                ; #83 = %10000011 пропустить 3 + 1 строки
                ; #03 = %00000011 вывести 3 + 1 байта графики
                ; #03 #07 #0F #1F данные четырёх строк
                ; #FF             завершить вывод столбца
                ; -----------------------------------------
                ; имя по первому использованию, F1..F8 — номер кадра анимации
                ; C0..C5 — столбцы гекса слева направо, ширина каждого столбца 8 пикселей
                ; столбец      C0     C1     C2     C3     C4     C5
                ; пиксели X   0..7  8..15 16..23 24..31 32..39 40..47
                ; I — граница тумана, R — рассеивание, M — маска направлений в шестнадцатеричном виде

FOG_F1_BIT      EQU 0x00                                                        ; флаг, подключение графики кадра анимации F1
FOG_F2_BIT      EQU 0x01                                                        ; флаг, подключение графики кадра анимации F2
FOG_F3_BIT      EQU 0x02                                                        ; флаг, подключение графики кадра анимации F3
FOG_F4_BIT      EQU 0x03                                                        ; флаг, подключение графики кадра анимации F4
FOG_F5_BIT      EQU 0x04                                                        ; флаг, подключение графики кадра анимации F5
FOG_F6_BIT      EQU 0x05                                                        ; флаг, подключение графики кадра анимации F6
FOG_F7_BIT      EQU 0x06                                                        ; флаг, подключение графики кадра анимации F7
FOG_F8_BIT      EQU 0x07                                                        ; флаг, подключение графики кадра анимации F8

FOG_F1          EQU 1 << FOG_F1_BIT
FOG_F2          EQU 1 << FOG_F2_BIT
FOG_F3          EQU 1 << FOG_F3_BIT
FOG_F4          EQU 1 << FOG_F4_BIT
FOG_F5          EQU 1 << FOG_F5_BIT
FOG_F6          EQU 1 << FOG_F6_BIT
FOG_F7          EQU 1 << FOG_F7_BIT
FOG_F8          EQU 1 << FOG_F8_BIT

FOG_F_ALL       EQU 0xFF                                                        ; все кадры анимации
FOG_F1_F2       EQU 0x03                                                        ; кадры анимации с F1 по F2 включительно
FOG_F1_F4       EQU 0x0F                                                        ; кадры анимации с F1 по F4 включительно
FOG_F1_F5       EQU 0x1F                                                        ; кадры анимации с F1 по F5 включительно
FOG_F1_F6       EQU 0x3F                                                        ; кадры анимации с F1 по F6 включительно
FOG_F1_F7       EQU 0x7F                                                        ; кадры анимации с F1 по F7 включительно
FOG_F2_F6       EQU 0x3E                                                        ; кадры анимации с F2 по F6 включительно
FOG_F2_F7       EQU 0x7E                                                        ; кадры анимации с F2 по F7 включительно
FOG_F3_F5       EQU 0x1C                                                        ; кадры анимации с F3 по F5 включительно
FOG_F3_F6       EQU 0x3C                                                        ; кадры анимации с F3 по F6 включительно
FOG_F3_F7       EQU 0x7C                                                        ; кадры анимации с F3 по F7 включительно
FOG_F4_F6       EQU 0x38                                                        ; кадры анимации с F4 по F6 включительно
FOG_F4_F7       EQU 0x78                                                        ; кадры анимации с F4 по F7 включительно
FOG_F5_F7       EQU 0x70                                                        ; кадры анимации с F5 по F7 включительно
FOG_F6_F7       EQU 0x60                                                        ; кадры анимации с F6 по F7 включительно
FOG_F6_F8       EQU 0xE0                                                        ; кадры анимации с F6 по F8 включительно

                ; -----------------------------------------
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
                endlua
Columns         EQU $                                                           ; общие потоки графики для таблиц Idle и Recon
                FOG_ANIMATION Idle,  SW,              0, FOG_F_ALL              ; граница тумана, юго-запад, столбец C0
                FOG_ANIMATION Idle,  W,               0, FOG_F_ALL              ; граница тумана, запад, столбец C0
                FOG_ANIMATION Idle,  SW_W,            0, FOG_F_ALL              ; граница тумана, юго-запад, запад, столбец C0
                FOG_ANIMATION Idle,  NW,              0, FOG_F_ALL              ; граница тумана, северо-запад, столбец C0
                FOG_ANIMATION Idle,  SW_NW,           0, FOG_F_ALL              ; граница тумана, юго-запад, северо-запад, столбец C0
                FOG_ANIMATION Idle,  W_NW,            0, FOG_F_ALL              ; граница тумана, запад, северо-запад, столбец C0
                FOG_ANIMATION Idle,  SW_W_NW,         0, FOG_F_ALL              ; граница тумана, юго-запад, запад, северо-запад, столбец C0
                FOG_ANIMATION Idle,  SW,              1, FOG_F_ALL              ; граница тумана, юго-запад, столбец C1
                FOG_ANIMATION Idle,  W,               1, FOG_F_ALL              ; граница тумана, запад, столбец C1
                FOG_ANIMATION Idle,  SW_W,            1, FOG_F1_F7              ; граница тумана, юго-запад, запад, столбец C1
                FOG_ANIMATION Idle,  NW,              1, FOG_F_ALL              ; граница тумана, северо-запад, столбец C1
                FOG_ANIMATION Idle,  SW_NW,           1, FOG_F_ALL              ; граница тумана, юго-запад, северо-запад, столбец C1
                FOG_ANIMATION Idle,  W_NW,            1, FOG_F_ALL              ; граница тумана, запад, северо-запад, столбец C1
                FOG_ANIMATION Idle,  SW_W_NW,         1, FOG_F1_F6              ; граница тумана, юго-запад, запад, северо-запад, столбец C1
                FOG_ANIMATION Idle,  SE,              2, FOG_F_ALL              ; граница тумана, юго-восток, столбец C2
                FOG_ANIMATION Idle,  SW,              2, FOG_F_ALL              ; граница тумана, юго-запад, столбец C2
                FOG_ANIMATION Idle,  NW,              2, FOG_F_ALL              ; граница тумана, северо-запад, столбец C2
                FOG_ANIMATION Idle,  SE_NW,           2, FOG_F_ALL              ; граница тумана, юго-восток, северо-запад, столбец C2
                FOG_ANIMATION Idle,  SW_NW,           2, FOG_F_ALL              ; граница тумана, юго-запад, северо-запад, столбец C2
                FOG_ANIMATION Idle,  NE,              2, FOG_F_ALL              ; граница тумана, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SE_NE,           2, FOG_F_ALL              ; граница тумана, юго-восток, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SW_NE,           2, FOG_F_ALL              ; граница тумана, юго-запад, северо-восток, столбец C2
                FOG_ANIMATION Idle,  NW_NE,           2, FOG_F1_F2 | FOG_F6_F8  ; граница тумана, северо-запад, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SE_NW_NE,        2, FOG_F1_F2 | FOG_F6_F8  ; граница тумана, юго-восток, северо-запад, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SW_NW_NE,        2, FOG_F1_F2 | FOG_F6_F8  ; граница тумана, юго-запад, северо-запад, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SE_SW,           2, FOG_F3_F6              ; граница тумана, юго-восток, юго-запад, столбец C2
                FOG_ANIMATION Idle,  SE_SW_NW,        2, FOG_F3_F6              ; граница тумана, юго-восток, юго-запад, северо-запад, столбец C2
                FOG_ANIMATION Idle,  SE_SW_NE,        2, FOG_F3_F6              ; граница тумана, юго-восток, юго-запад, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SE_SW_NW_NE,     2, FOG_F6                 ; граница тумана, юго-восток, юго-запад, северо-запад, северо-восток, столбец C2
                FOG_ANIMATION Idle,  SE,              3, FOG_F_ALL              ; граница тумана, юго-восток, столбец C3
                FOG_ANIMATION Idle,  SW,              3, FOG_F_ALL              ; граница тумана, юго-запад, столбец C3
                FOG_ANIMATION Idle,  SE_SW,           3, FOG_F1 | FOG_F4        ; граница тумана, юго-восток, юго-запад, столбец C3
                FOG_ANIMATION Idle,  NW,              3, FOG_F_ALL              ; граница тумана, северо-запад, столбец C3
                FOG_ANIMATION Idle,  SE_NW,           3, FOG_F_ALL              ; граница тумана, юго-восток, северо-запад, столбец C3
                FOG_ANIMATION Idle,  SW_NW,           3, FOG_F_ALL              ; граница тумана, юго-запад, северо-запад, столбец C3
                FOG_ANIMATION Idle,  SE_SW_NW,        3, FOG_F1 | FOG_F4        ; граница тумана, юго-восток, юго-запад, северо-запад, столбец C3
                FOG_ANIMATION Idle,  NE,              3, FOG_F_ALL              ; граница тумана, северо-восток, столбец C3
                FOG_ANIMATION Idle,  SE_NE,           3, FOG_F_ALL              ; граница тумана, юго-восток, северо-восток, столбец C3
                FOG_ANIMATION Idle,  SW_NE,           3, FOG_F_ALL              ; граница тумана, юго-запад, северо-восток, столбец C3
                FOG_ANIMATION Idle,  SE_SW_NE,        3, FOG_F1 | FOG_F4        ; граница тумана, юго-восток, юго-запад, северо-восток, столбец C3
                FOG_ANIMATION Idle,  NW_NE,           3, FOG_F2_F6              ; граница тумана, северо-запад, северо-восток, столбец C3
                FOG_ANIMATION Idle,  SE_NW_NE,        3, FOG_F2_F6              ; граница тумана, юго-восток, северо-запад, северо-восток, столбец C3
                FOG_ANIMATION Idle,  SW_NW_NE,        3, FOG_F2_F6              ; граница тумана, юго-запад, северо-запад, северо-восток, столбец C3
                FOG_ANIMATION Idle,  SE_SW_NW_NE,     3, FOG_F4                 ; граница тумана, юго-восток, юго-запад, северо-запад, северо-восток, столбец C3
                FOG_ANIMATION Idle,  E,               4, FOG_F_ALL              ; граница тумана, восток, столбец C4
                FOG_ANIMATION Idle,  SE,              4, FOG_F_ALL              ; граница тумана, юго-восток, столбец C4
                FOG_ANIMATION Idle,  E_SE,            4, FOG_F_ALL              ; граница тумана, восток, юго-восток, столбец C4
                FOG_ANIMATION Idle,  NE,              4, FOG_F_ALL              ; граница тумана, северо-восток, столбец C4
                FOG_ANIMATION Idle,  E_NE,            4, FOG_F_ALL              ; граница тумана, восток, северо-восток, столбец C4
                FOG_ANIMATION Idle,  SE_NE,           4, FOG_F_ALL              ; граница тумана, юго-восток, северо-восток, столбец C4
                FOG_ANIMATION Idle,  E_SE_NE,         4, FOG_F1_F4 | FOG_F6_F8  ; граница тумана, восток, юго-восток, северо-восток, столбец C4
                FOG_ANIMATION Idle,  E,               5, FOG_F_ALL              ; граница тумана, восток, столбец C5
                FOG_ANIMATION Idle,  SE,              5, FOG_F1_F7              ; граница тумана, юго-восток, столбец C5
                FOG_ANIMATION Idle,  E_SE,            5, FOG_F_ALL              ; граница тумана, восток, юго-восток, столбец C5
                FOG_ANIMATION Idle,  NE,              5, FOG_F1_F4 | FOG_F6_F8  ; граница тумана, северо-восток, столбец C5
                FOG_ANIMATION Idle,  E_NE,            5, FOG_F_ALL              ; граница тумана, восток, северо-восток, столбец C5
                FOG_ANIMATION Idle,  SE_NE,           5, FOG_F_ALL              ; граница тумана, юго-восток, северо-восток, столбец C5
                FOG_ANIMATION Idle,  E_SE_NE,         5, FOG_F_ALL              ; граница тумана, восток, юго-восток, северо-восток, столбец C5
                FOG_ANIMATION Recon, Center,          1, FOG_F1_F7              ; рассеивание, из центра во все стороны, столбец C1
                FOG_ANIMATION Recon, Center,          2, FOG_F1_F7              ; рассеивание, из центра во все стороны, столбец C2
                FOG_ANIMATION Recon, Center,          3, FOG_F1_F7              ; рассеивание, из центра во все стороны, столбец C3
                FOG_ANIMATION Recon, Center,          4, FOG_F1_F7              ; рассеивание, из центра во все стороны, столбец C4
                FOG_ANIMATION Recon, Center,          5, FOG_F4_F7              ; рассеивание, из центра во все стороны, столбец C5
                FOG_ANIMATION Recon, Center,          0, FOG_F5_F7              ; рассеивание, из центра во все стороны, столбец C0
                FOG_ANIMATION Recon, E,               0, FOG_F1_F2              ; рассеивание, восток, столбец C0
                FOG_ANIMATION Recon, E,               1, FOG_F1_F4              ; рассеивание, восток, столбец C1
                FOG_ANIMATION Recon, E,               2, FOG_F1_F5              ; рассеивание, восток, столбец C2
                FOG_ANIMATION Recon, E,               3, FOG_F1 | FOG_F4_F6     ; рассеивание, восток, столбец C3
                FOG_ANIMATION Recon, E,               4, FOG_F5_F7              ; рассеивание, восток, столбец C4
                FOG_ANIMATION Recon, E,               5, FOG_F6_F7              ; рассеивание, восток, столбец C5
                FOG_ANIMATION Recon, SE,              0, FOG_F1_F4              ; рассеивание, юго-восток, столбец C0
                FOG_ANIMATION Recon, SE,              1, FOG_F1_F6              ; рассеивание, юго-восток, столбец C1
                FOG_ANIMATION Recon, SE,              2, FOG_F1_F7              ; рассеивание, юго-восток, столбец C2
                FOG_ANIMATION Recon, SE,              3, FOG_F1_F7              ; рассеивание, юго-восток, столбец C3
                FOG_ANIMATION Recon, SE,              4, FOG_F2_F7              ; рассеивание, юго-восток, столбец C4
                FOG_ANIMATION Recon, SE,              5, FOG_F4_F7              ; рассеивание, юго-восток, столбец C5
                FOG_ANIMATION Recon, SW,              2, FOG_F1_F6              ; рассеивание, юго-запад, столбец C2
                FOG_ANIMATION Recon, SW,              3, FOG_F1_F7              ; рассеивание, юго-запад, столбец C3
                FOG_ANIMATION Recon, SW,              4, FOG_F1_F7              ; рассеивание, юго-запад, столбец C4
                FOG_ANIMATION Recon, SW,              5, FOG_F1_F5              ; рассеивание, юго-запад, столбец C5
                FOG_ANIMATION Recon, SW,              1, FOG_F2_F7              ; рассеивание, юго-запад, столбец C1
                FOG_ANIMATION Recon, SW,              0, FOG_F3_F7              ; рассеивание, юго-запад, столбец C0
                FOG_ANIMATION Recon, W,               4, FOG_F1_F4              ; рассеивание, запад, столбец C4
                FOG_ANIMATION Recon, W,               5, FOG_F1_F2              ; рассеивание, запад, столбец C5
                FOG_ANIMATION Recon, W,               3, FOG_F3_F5              ; рассеивание, запад, столбец C3
                FOG_ANIMATION Recon, W,               2, FOG_F4_F6              ; рассеивание, запад, столбец C2
                FOG_ANIMATION Recon, W,               1, FOG_F5_F7              ; рассеивание, запад, столбец C1
                FOG_ANIMATION Recon, W,               0, FOG_F6_F7              ; рассеивание, запад, столбец C0
                FOG_ANIMATION Recon, NW,              2, FOG_F1_F7              ; рассеивание, северо-запад, столбец C2
                FOG_ANIMATION Recon, NW,              3, FOG_F1_F6              ; рассеивание, северо-запад, столбец C3
                FOG_ANIMATION Recon, NW,              4, FOG_F1_F5              ; рассеивание, северо-запад, столбец C4
                FOG_ANIMATION Recon, NW,              5, FOG_F1_F5              ; рассеивание, северо-запад, столбец C5
                FOG_ANIMATION Recon, NW,              1, FOG_F2_F7              ; рассеивание, северо-запад, столбец C1
                FOG_ANIMATION Recon, NW,              0, FOG_F3_F7              ; рассеивание, северо-запад, столбец C0
                FOG_ANIMATION Recon, NE,              0, FOG_F1_F6              ; рассеивание, северо-восток, столбец C0
                FOG_ANIMATION Recon, NE,              1, FOG_F1_F6              ; рассеивание, северо-восток, столбец C1
                FOG_ANIMATION Recon, NE,              2, FOG_F1_F6              ; рассеивание, северо-восток, столбец C2
                FOG_ANIMATION Recon, NE,              3, FOG_F1_F7              ; рассеивание, северо-восток, столбец C3
                FOG_ANIMATION Recon, NE,              4, FOG_F1_F7              ; рассеивание, северо-восток, столбец C4
                FOG_ANIMATION Recon, NE,              5, FOG_F4_F7              ; рассеивание, северо-восток, столбец C5
                ; подключение графики в порядке исходных таблиц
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
                endlua

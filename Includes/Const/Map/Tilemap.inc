
                ifndef _CONST_MAP_TILEMAP_
                define _CONST_MAP_TILEMAP_
TILEMAP_WIDTH_DATA      EQU 5                                                   ; ширина данных в тайловом буфере
TILEMAP_HEIGHT_DATA     EQU 8                                                   ; высота данных в тайловом буфере
TILEMAP_DATA_SIZE       EQU TILEMAP_WIDTH_DATA * TILEMAP_HEIGHT_DATA            ; размер данных в тайловом буфере

; -----------------------------------------
;   смещения от начала Adr.RenderBuffer при отображении мира
; -----------------------------------------
RENDER_BUFFER_FLAGS         EQU 0                                               ; 0..39 флаги и номер анимации гексагона
RENDER_BUFFER_FOG           EQU RENDER_BUFFER_FLAGS + TILEMAP_DATA_SIZE         ; 40..79 маска соседей или направление и кадр рассеивания
RENDER_BUFFER_HEIGHT        EQU RENDER_BUFFER_FOG + TILEMAP_DATA_SIZE           ; 80..255 флаги обновления и биты высоты столбцов

; -----------------------------------------
;      7    6    5    4    3    2    1    0
;   +----+----+----+----+----+----+----+----+
;   | HU | FG | I1 | I0 | A3 | A2 | A1 | A0 |
;   +----+----+----+----+----+----+----+----+
;
;   HU      [7]         - флаг, принудительного обновления гексагона (частично или полностью)
;   FG      [6]         - флаг, тумана (0 - гексагон закрашен туманом целиком)
;   I1-I0   [5..4]      - младшие биты начального сдвига Idle
;   A3-A0   [3..0]      - номер анимации гексагона
; -----------------------------------------
;   флаги работы с тайлами при отрисовки гексагонов (FMapMetadata связан)
; -----------------------------------------
RENDER_FLAG_HEX_UPDATE_BIT  EQU 0x07                                            ; флаг, принудительного обновления гексагона (частично или полностью)
                                                                                ; если установлен, необходимо обновить гексагон
RENDER_FLAG_HEX_FOG_BIT     EQU 0x06                                            ; флаг, тумана (0 - гексагон закрашен туманом целиком)
RENDER_FLAG_IDLE_MASK       EQU %00110000                                       ; маска младших битов начального сдвига Idle
RENDER_FLAG_HEX_ANIM_MASK   EQU %00001111                                       ; маска номера анимации гексагона

RENDER_FLAG_HEX_UPDATE      EQU 1 << RENDER_FLAG_HEX_UPDATE_BIT
RENDER_FLAG_HEX_FOG         EQU 1 << RENDER_FLAG_HEX_FOG_BIT

; -----------------------------------------
;   флаги строки списка отображения гексагонов
; -----------------------------------------
HEX_DL_PARITY_BIT           EQU 0x07                                            ; флаг, чётность строки в байте первого столбца

; -----------------------------------------
;   направления обхода соседей и состояние тумана в буфере рендера
; -----------------------------------------
FOG_ROW_ODD_BIT             EQU 0x00                                            ; флаг, нечётная строка карты

FOG_DIR_E_BIT               EQU 0x00                                            ; номер бита восточного соседа
FOG_DIR_SE_BIT              EQU 0x01                                            ; номер бита юго-восточного соседа
FOG_DIR_SW_BIT              EQU 0x02                                            ; номер бита юго-западного соседа
FOG_DIR_W_BIT               EQU 0x03                                            ; номер бита западного соседа
FOG_DIR_NW_BIT              EQU 0x04                                            ; номер бита северо-западного соседа
FOG_DIR_NE_BIT              EQU 0x05                                            ; номер бита северо-восточного соседа

FOG_DIR_E                   EQU 1 << FOG_DIR_E_BIT                              ; восток
FOG_DIR_SE                  EQU 1 << FOG_DIR_SE_BIT                             ; юго-восток
FOG_DIR_SW                  EQU 1 << FOG_DIR_SW_BIT                             ; юго-запад
FOG_DIR_W                   EQU 1 << FOG_DIR_W_BIT                              ; запад
FOG_DIR_NW                  EQU 1 << FOG_DIR_NW_BIT                             ; северо-запад
FOG_DIR_NE                  EQU 1 << FOG_DIR_NE_BIT                             ; северо-восток

RENDER_FOG_SIDE_COUNT       EQU 6                                               ; количество соседей гексагона
RENDER_FOG_RECON_COUNT      EQU RENDER_FOG_SIDE_COUNT + 1                       ; шесть направлений и рассеивание из центра
RENDER_FOG_FRAME_COUNT      EQU 8                                               ; количество кадров в каждой анимации тумана
RENDER_FOG_HALF_BIT         EQU 0x06                                            ; флаг, сдвиг Idle ещё на четыре кадра
RENDER_FOG_HALF             EQU 1 << RENDER_FOG_HALF_BIT                        ; маска старшего бита начального сдвига Idle
RENDER_FOG_RECON_BIT        EQU 0x07                                            ; флаг, режим тумана
                                                                                ; 0 - граница тумана (Idle)
                                                                                ; 1 - рассеивание тумана (Recon)
RENDER_FOG_NEIGHBORS_MASK   EQU FOG_DIR_E | FOG_DIR_SE | FOG_DIR_SW | \
                                FOG_DIR_W | FOG_DIR_NW | FOG_DIR_NE             ; маска шести соседних гексагонов
RENDER_FOG_FRAME_MASK       EQU RENDER_FOG_FRAME_COUNT - 1                      ; маска номера кадра анимации тумана
RENDER_FOG_DIR_MASK         EQU %00111000                                       ; маска номера анимации рассеивания
RENDER_FOG_RECON_MASK       EQU RENDER_FOG_DIR_MASK | RENDER_FOG_FRAME_MASK     ; маска направления и фазы рассеивания
RENDER_FOG_RECON_FULL       EQU 1 << RENDER_FOG_HALF_BIT                        ; флаг, полное рассеивание внутреннего кольца
RENDER_FOG_WAIT_EDGE        EQU RENDER_FOG_FRAME_MASK                           ; начало короткого рассеивания в текущем тике
RENDER_FOG_WAIT_FULL        EQU RENDER_FOG_WAIT_EDGE - 1                        ; начало полного рассеивания в текущем тике

; -----------------------------------------
; параметры таблиц смещений графики тумана
; -----------------------------------------
FOG_OFFSET_SIZE             EQU 2                                               ; размер смещения одного столбца в байтах
FOG_COLUMNS_SIZE            EQU HEXTILE_SIZE_X * FOG_OFFSET_SIZE                ; размер шести слов кадра в таблице и на стеке
FOG_IDLE_SHIFT              EQU 5                                               ; сдвиг номера кадра, 32 байта для крайних пар и 64 для центральной
FOG_IDLE_PHASE_MASK         EQU RENDER_FOG_FRAME_MASK << FOG_IDLE_SHIFT         ; маска смещения кадра в таблицах Idle
FOG_IDLE_EDGE_SIZE          EQU RENDER_FOG_FRAME_COUNT << FOG_IDLE_SHIFT        ; размер таблицы одной крайней пары столбцов
FOG_IDLE_C10                EQU #0000                                           ; смещение таблицы C1, C0 от начала ресурса
FOG_IDLE_C32                EQU FOG_IDLE_C10 + FOG_IDLE_EDGE_SIZE               ; смещение таблицы C3, C2
FOG_IDLE_C54                EQU FOG_IDLE_C32 + FOG_IDLE_EDGE_SIZE * 2           ; смещение таблицы C5, C4 с учётом двойного размера C3, C2
FOG_RECON_OFFSET            EQU FOG_IDLE_C54 + FOG_IDLE_EDGE_SIZE               ; смещение таблицы рассеивания
FOG_RECON_ANIM_SIZE         EQU RENDER_FOG_FRAME_COUNT * FOG_COLUMNS_SIZE       ; размер таблицы одной анимации рассеивания
FOG_TABLE_SIZE              EQU FOG_RECON_OFFSET + \
                                RENDER_FOG_RECON_COUNT * FOG_RECON_ANIM_SIZE    ; общий размер таблиц Idle и Recon в байтах
FOG_SHADOW_BIT              EQU 0x07                                            ; флаг, теневой экран в старшем байте адреса пикселей

; -----------------------------------------
; границы столбца тумана и адресация экрана
; -----------------------------------------
FOG_COLUMN_CELLS            EQU 6                                               ; высота столбца тумана в знакоместах с учётом скоса
FOG_COLUMN_UNCHANGED        EQU %11111110                                       ; флаг, столбец не обновлялся, все шесть знакомест защищены от тумана
                                                                                ; младший установленный бит даёт ту же высоту экранного блока, что и #00
FOG_HEIGHT_BIT              EQU 0x07                                            ; флаг, текущее знакоместо занято высоким объектом
FOG_SCR_SEGMENT_MASK        EQU %00011000                                       ; биты сегмента экрана в старшем байте адреса
FOG_SCR_ROW_MASK            EQU %11100000                                       ; биты строки знакомест в младшем байте адреса
FOG_SCR_ROW_SHIFT           EQU 5                                               ; сдвиг номера строки знакомест в младшем байте адреса
FOG_CELL_SHIFT              EQU 3                                               ; сдвиг для перевода высоты из знакомест в пиксели
FOG_CELL_ROWS               EQU 1 << FOG_CELL_SHIFT                             ; количество пиксельных строк в знакоместе
FOG_CELL_ROW_MASK           EQU FOG_CELL_ROWS - 1                               ; маска номера пиксельной строки в знакоместе
FOG_CELL_ROW_MASK_INV       EQU (~FOG_CELL_ROW_MASK) & 0xFF                     ; маска адреса верхней строки знакоместа
FOG_SLOPE_2_BIT             EQU 0x01                                            ; сброс бита поднимает начало столбца на две строки
FOG_SLOPE_4_BIT             EQU 0x02                                            ; сброс бита поднимает начало столбца ещё на четыре строки

; -----------------------------------------
; маски для разбора команды вывода столбца
; -----------------------------------------
FOG_SKIP_MASK               EQU %00000111                                       ; маска пропуска от нуля до семи строк перед графикой
FOG_REPEAT_SKIP_MASK        EQU %00000110                                       ; маска чётного пропуска перед повторением
FOG_RUN_MASK                EQU %00000111                                       ; маска длины серии в строках за вычетом единицы
FOG_FILL_XOR_MASK           EQU #80 | FOG_RUN_MASK                              ; инверсия длины и установка бита переноса для заливки

                endif ; ~_CONST_MAP_TILEMAP_

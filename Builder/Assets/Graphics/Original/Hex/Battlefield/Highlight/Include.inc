
                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_HIGHLIGHT_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_HIGHLIGHT_INCLUDE_
; -----------------------------------------
; подключение пары спрайтов подсветки
; In:
;   Label? - константа идентификатора пары спрайтов
;   File?  - имя файла пары спрайтов
; -----------------------------------------
REG_HIGHLIGHT_ID macro Label?, File?
Label?          EQU HIGHLIGHT_ID_COUNTER
HIGHLIGHT_ID_COUNTER = HIGHLIGHT_ID_COUNTER + 1
                incbin File?
                endm
HIGHLIGHT_ID_COUNTER defl 0
Sprites         EQU $                                                           ; адрес массива спрайтов подсветки
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_GRID,             "grid.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_GRID_LAST,        "grid_.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_CORNER_NW,        "highlight_corner_nw.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_EDGE_NW_NE,       "highlight_edge_nw_ne.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_CORNER_NE,        "highlight_corner_ne.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_EDGE_W_NW,        "highlight_edge_w_nw.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_IMPASSABLE,       "impassable.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_EDGE_NE_E,        "highlight_edge_ne_e.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_CORNER_W,         "highlight_corner_w.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_FILL,             "highlight_fill.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_CORNER_E,         "highlight_corner_e.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_EDGE_SW_W,        "highlight_edge_sw_w.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_EDGE_E_SE,        "highlight_edge_e_se.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_CORNER_SW,        "highlight_corner_sw.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_EDGE_SE_SW,       "highlight_edge_se_sw.bin"
                REG_HIGHLIGHT_ID HIGHLIGHT_ID_CORNER_SE,        "highlight_corner_se.bin"

                ; проверка диапазона ID для расчёта адреса спрайта Overlay
                assert HIGHLIGHT_ID_COUNTER <= 64, "HexOverlay supports up to 64 sprite pairs"

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_HIGHLIGHT_INCLUDE_

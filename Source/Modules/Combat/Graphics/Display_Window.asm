
                ifndef _MODULE_COMBAT_GRAPHICS_DISPLAY_WINDOW_
                define _MODULE_COMBAT_GRAPHICS_DISPLAY_WINDOW_
; -----------------------------------------
; отображение окна "сражения" на основном экране
; In:
; Out:
; Corrupt:
;   HL, DE, AF, IX
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Window:         ; подготовка основного экрана
                CLS SCR_ADR_BASE, 0xFF                                          ; заполнение пикселей основного экрана
                ATTR_IPB SCR_ADR_BASE, BLACK, WHITE, 0                          ; установка исходных атрибутов окна
                RET

                endif ; ~_MODULE_COMBAT_GRAPHICS_DISPLAY_WINDOW_

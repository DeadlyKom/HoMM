
                ifndef _MODULE_COMBAT_GRAPHICS_DISPLAY_CURSOR_
                define _MODULE_COMBAT_GRAPHICS_DISPLAY_CURSOR_
; -----------------------------------------
; отображение курсора гексагона "поля боя"
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
; -----------------------------------------
DrawHexCursor:  ; определение позиции гексагона под курсором
                CALL Combat.Utilities.GetPosByMouse
                RET NC                                                          ; выход, если курсор вне поля боя

                ; вывод спрайта в точке привязки гексагона
                LD D, B
                LD E, C
                LD HL, Combat.Display.Cursor
                LD A, (Kernel.Modules.Combat.Page)
                JP Draw.SpriteNotClipping.OR_XOR

                include "Builder/Assets/Graphics/Original/Hex/Battlefield/Cursor/Include.inc"

                endif ; ~_MODULE_COMBAT_GRAPHICS_DISPLAY_CURSOR_

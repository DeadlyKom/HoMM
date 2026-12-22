
                ifndef _MODULE_COMBAT_GRAPHICS_DISPLAY_CURSOR_
                define _MODULE_COMBAT_GRAPHICS_DISPLAY_CURSOR_
Cursor:         ; курсор гексагона "поля боя"
; -----------------------------------------
; обновление положения курсора гексагона "поля боя"
; In:
; Out:
;   при изменении положения отмечены блоки прежнего и нового гексагонов
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
; -----------------------------------------
.UpdateHex      ; определение положения гексагона под курсором
                CALL Combat.Utilities.GetPosByMouse
                JR C, .Compare                                                  ; переход, если курсор попал в гексагон

                LD BC, #FFFF                                                    ; курсор за пределами поля боя

.Compare        ; проверка изменения положения курсора гексагона
.LastPosition   EQU $+1                                                         ; последние координаты гексагона или #FFFF
                LD HL, #FFFF
                OR A
                SBC HL, BC
                RET Z                                                           ; выход, если положение курсора гексагона не изменилось

                ; восстановление предыдущих координат и сохранение новых
                ADD HL, BC
                LD (.LastPosition), BC

                ; проверка наличия курсора в предыдущем кадре
                LD A, H
                INC A
                JR Z, .CheckNew                                                 ; переход, если в предыдущем кадре курсор находился вне поля боя

                ; отметка экранных блоков предыдущего положения курсора
                PUSH BC                                                         ; сохранение новых координат гексагона
                LD B, H
                LD C, L
                CALL .MarkBlocks
                POP BC                                                          ; восстановление новых координат гексагона

.CheckNew       ; проверка нового положения курсора гексагона
                ; при выходе курсора за пределы поля боя координатам присваивается #FFFF
                ; сравнение Y с #FF одновременно определяет состояние двух флагов:
                ;   C - установлен, если позиция курсора определена (Y не равен 255), используется в CALC_FLAG_MODIFY
                ;   Z - установлен, если курсор за пределами поля боя (Y равен 255), используется для выхода
                LD A, B
                CP #FF

                ; обновление флага отображения курсора гексагона с сохранением Z
                CALC_FLAG_MODIFY
                APPLY_FLAG_MODIFY Combat.SharedCode.Render.Pipeline.HexCursorFlag
                RET Z                                                           ; выход, если курсор покинул поле боя
; -----------------------------------------
; отметка экранных блоков под курсором гексагона
; In:
;   BC - координаты гексагона (B - y, C - x)
; Out:
;   в Combat.Adr.ScreenBlock отмечены все блоки под курсором гексагона
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
;   координаты гексагона должны быть определены
;   при обеих версиях спрайта курсор занимает два ряда блоков, начиная с ряда точки привязки
; -----------------------------------------
.MarkBlocks     ; расчёт координаты левого края спрайта курсора
                LD A, C
                ADD A, Hexagon.Cursor.SOx
                LD C, A

                ; расчёт номера правого столбца по последнему пикселю курсора
                ADD A, Hexagon.Cursor.Width - 1
                RRCA
                RRCA
                RRCA
                RRCA

                ; расчёт индекса маски столбцов
                ; index = left * 16 + right
                XOR C
                AND #0F
                XOR C
                LD C, A

                ; расчёт номера начального ряда
                LD A, B
                RRCA
                RRCA
                RRCA
                RRCA
                AND #0F
                LD E, A                                                         ; номер начального ряда
                LD B, #02                                                       ; количество рядов под курсором

                ; расчёт маски столбцов и отметка экранных блоков под курсором
                CALL Combat.Utilities.BoundScrBlock.Calculate.Blocks
                JP Combat.Utilities.BoundScrBlock.Mark.Blocks
; -----------------------------------------
; отображение курсора гексагона "поля боя"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX, IY
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
; -----------------------------------------
.DrawHex        ; сброс флага отображения курсора гексагона
                RES_FLAG_MODIFY Combat.SharedCode.Render.Pipeline.HexCursorFlag

                ; вывод спрайта в сохранённой точке привязки гексагона
                LD DE, (.LastPosition)
                LD HL, Hexagon.Cursor
                LD A, (Kernel.Modules.Combat.Page)
                
                ; -----------------------------------------
                ; отображение спрайта OR & XOR (без поддержки обрезки)
                ; In:
                ;   HL - адрес структуры FSprite
                ;   DE - координаты в пикселях (D - y, E - x)
                ;   A  - страница спрайта
                ; Out:
                ; Corrupt:
                ;   HL, DE, BC, AF, HL', DE', BC', AF', IX, IY, SP
                ; -----------------------------------------
                JP Draw.SpriteNotClipping.OR_XOR

                include "Builder/Assets/Graphics/Original/Hex/Battlefield/Cursor/Include.inc"

                endif ; ~_MODULE_COMBAT_GRAPHICS_DISPLAY_CURSOR_

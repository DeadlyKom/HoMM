
                ifndef _SUBMODULES_HEX_OVERLAY_DISPLAY_HEX_GRID_
                define _SUBMODULES_HEX_OVERLAY_DISPLAY_HEX_GRID_
; -----------------------------------------
; вывод сетки на все гексагоны "поля боя"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', IX, IY
; Note:
;   ℹ️ необходимо включить страницу сабмодуля подсветки
; -----------------------------------------
HexGrid:        ; формирование списка позиций для вывода сетки
                LD HL, Adr.RenderBuffer
                LD (HL), COMBAT_HEX_NUM                                         ; количество позиций в списке
                INC L
                LD D, Submodules.HexOverlay.HIGHLIGHT_ID_GRID
                LD E, Submodules.HexOverlay.HIGHLIGHT_ID_GRID_LAST
                LD C, #00                                                       ; индекс первого ряда
                XOR A                                                           ; индекс первой позиции

.Row            ; расчёт количества обычных клеток в ряду
                LD B, MAX_COMBAT_HEX_X - 1
                BIT 0, C
                JR Z, .Position                                                 ; переход, если ряд чётный
                DEC B

.Position       ; запись номера позиции и ID спрайта сетки
                LD (HL), A
                INC L
                LD (HL), D
                INC L
                INC A
                DJNZ .Position

                ; запись крайней правой позиции ряда
                LD (HL), A
                INC L
                LD (HL), E
                INC L
                INC A

                ; проверка завершения прохода по рядам
                INC C
                CP COMBAT_HEX_NUM
                JR C, .Row                                                      ; переход, если в списке остались незаполненные позиции

                ; вывод сетки по таблице экранных адресов
                LD A, (Submodules.HexOverlay.Launch.Release.Buffer)
                LD D, A
                LD E, #00
                JP Submodules.HexOverlay.Hex.Overlay.DrawField

                endif ; ~_SUBMODULES_HEX_OVERLAY_DISPLAY_HEX_GRID_

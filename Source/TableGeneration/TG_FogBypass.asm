
                ifndef _TABLE_GENERATION_FOG_BYPASS_
                define _TABLE_GENERATION_FOG_BYPASS_

                module Tables
; -----------------------------------------
; формирование таблиц обхода соседей для двух вариантов чётности первой строки
; In:
;   включена страница карты, ширина задана в GameSession.MapSize.Width
; Out:
;   Adr.FogBypassEven, Adr.FogBypassOdd - по 40 записей из шести смещений
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   страница 1, по шесть смещений от начала верхнего ряда с отступом влево на тайл
;   для ширины карты до 48 тайлов наибольшее смещение равно 2 × 48 + 6
; -----------------------------------------
TG_FogBypass:   ; заполнение таблицы для чётной начальной строки
                LD HL, Adr.FogBypassEven
                LD D, #00
                CALL .Fill

                ; заполнение таблицы для нечётной начальной строки
                LD HL, Adr.FogBypassOdd
                LD D, 1 << FOG_ROW_ODD_BIT

.Fill           ; расчёт смещений по ширине загруженной карты
                LD A, (GameSession.MapSize.Width)
                LD C, A

.Row            ; отсчёт столбцов от левого края видимой области
                LD E, #00
                LD B, TILEMAP_WIDTH_DATA

.Hex            ; смещения верхних соседей с учётом чётности строки
                LD A, E
                ADD A, D
                INC A
                LD (HL), A                                                      ; NE, бит 5
                INC L
                DEC A
                LD (HL), A                                                      ; NW, бит 4
                INC L

                ; смещение западного соседа
                LD A, E
                ADD A, C
                LD (HL), A                                                      ; W, бит 3
                INC L

                ; смещения нижних соседей с учётом чётности строки
                ADD A, C
                ADD A, D
                LD (HL), A                                                      ; SW, бит 2
                INC L
                INC A
                LD (HL), A                                                      ; SE, бит 1
                INC L

                ; смещение восточного соседа
                LD A, E
                ADD A, C
                ADD A, 2                                                        ; от западного соседа до восточного два тайла
                LD (HL), A                                                      ; E, бит 0
                INC L
                INC E
                DJNZ .Hex

                ; смена чётности перед переходом к следующей строке
                LD A, D
                XOR 1 << FOG_ROW_ODD_BIT
                LD D, A

                ; проверка заполнения всех 40 записей по шесть соседей
                LD A, L
                CP TILEMAP_DATA_SIZE * RENDER_FOG_SIDE_COUNT
                JR NZ, .Row                                                     ; переход, если остались строки таблицы обхода

                RET

                display " - Fog bypass table generator:\t\t\t", /A, TG_FogBypass, "\t= busy [ ", /D, $-TG_FogBypass, " byte(s)  ]"
                endmodule

                endif ; ~_TABLE_GENERATION_FOG_BYPASS_

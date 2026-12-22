
                ifndef _TABLE_GENERATION_COMBAT_COLUMN_MASKS_
                define _TABLE_GENERATION_COMBAT_COLUMN_MASKS_

                module Tables
; -----------------------------------------
; генерация таблицы масок столбцов экранных блоков "сражения"
; In:
;   HL - адрес начала таблицы
; Out:
;   HL - адрес первого байта за таблицей
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ адрес исполнения неизвестен
;   индекс маски для BoundScrBlock.Calculate:
;       index = left * 16 + right
;   младший байт маски соответствует столбцам 0–7, старший байт соответствует столбцам 8–15
;   при left > right маска равна нулю
; -----------------------------------------
TG_ColumnMasks: ; начальная маска от левого столбца до правого края экрана
                LD DE, #FFFF

.LeftColumn     ; начальная маска правой границы включает только столбец 0
                LD BC, #0001

.RightColumn    ; запись маски пересечения двух диапазонов столбцов
                LD A, E
                AND C
                LD (HL), A                                                      ; столбцы 0–7
                INC HL
                LD A, D
                AND B
                LD (HL), A                                                      ; столбцы 8–15
                INC HL

                ; расширение маски от начала ряда до следующего правого столбца
                SCF                                                             ; флаг, при сдвиге младший бит маски заполняется единицей
                RL C
                RL B
                JR NC, .RightColumn                                             ; переход, если правая граница не вышла за пределы ряда

                ; смещение левой границы на один столбец вправо
                SLA E
                RL D
                JR NZ, .LeftColumn                                              ; переход, если остались столбцы для левой границы
                RET

                display " - Combat column mask table generator:\t\t\t\t= busy [ ", /D, $-TG_ColumnMasks, " byte(s) ]"
                endmodule

                endif ; ~_TABLE_GENERATION_COMBAT_COLUMN_MASKS_

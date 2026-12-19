
                ifndef _TABLE_GENERATION_HEX_OVERLAY_TABLE_
                define _TABLE_GENERATION_HEX_OVERLAY_TABLE_

                module Tables
; -----------------------------------------
; формирование таблицы экранных адресов гексагонов "поля боя"
; In:
;   HL - адрес таблицы выровнен 256 байт!
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу сабмодуля подсветки
; -----------------------------------------
TG_HexOverlay:  ; вычисление экранного адреса верхнего левого гексагона сетки
                SCREEN_ADR_REG DE, SCR_ADR_BASE, COMBAT_HEX_START_X, COMBAT_HEX_START_Y - 1
                LD C, #00                                                       ; индекс ряда

.Row            ; проверка чётности ряда
                LD B, MAX_COMBAT_HEX_X
                BIT 0, C
                JR Z, .CountReady                                               ; переход, если ряд чётный и содержит все позиции
                DEC B

.CountReady     ; сохранение экранного адреса начала ряда
                PUSH DE

.Hexagon        ; запись экранного адреса позиции в таблицу
                LD (HL), E
                INC L
                LD (HL), D
                INC L

                ; шаг по горизонтали на 24 пикселя
                INC E
                INC E
                INC E
                DJNZ .Hexagon

                ; проверка завершения прохода по рядам
                POP DE
                INC C
                LD A, C
                CP MAX_COMBAT_HEX_Y
                RET Z                                                           ; выход, если записаны адреса всех рядов

                ; -----------------------------------------
                ; вычисление экранного адреса начала следующего ряда
                LD A, E
                XOR #01                                                         ; горизонтальное смещение начала ряда
                ADD A, COMBAT_HEXTILE_STEP_Y << 2                               ; шаг вниз в младшем байте экранного адреса
                LD E, A
                SBC A, A
                AND #08
                ADD A, D
                LD D, A
                ; -----------------------------------------

                JR .Row

                display " - HexOverlay address table generator:\t\t\t", /A, TG_HexOverlay, "\t= busy [ ", /D, $-TG_HexOverlay, " byte(s)  ]"
                endmodule

                endif ; ~_TABLE_GENERATION_HEX_OVERLAY_TABLE_

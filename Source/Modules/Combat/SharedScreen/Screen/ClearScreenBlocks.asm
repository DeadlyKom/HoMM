
                ifndef _MODULE_COMBAT_SCREEN_REFRESH_CLEAR_SCREEN_BLOCKS_
                define _MODULE_COMBAT_SCREEN_REFRESH_CLEAR_SCREEN_BLOCKS_
; -----------------------------------------
; очистка карты обновления экранных блоков "сражения"
; In:
; Out:
;   сброшены отметки всех экранных блоков
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ код расположен в странице 7
; -----------------------------------------
ClearScrBlock:  ; расчёт адреса второго байта карты
                LD HL, Combat.Adr.ScreenBlock
                LD D, H
                LD E, L
                INC DE

                ; очистка первого байта и копирование нуля в остальные байты карты
                LD (HL), #00
                rept Combat.Size.ScreenBlock - 1
                LDI
                endr
                RET

                display " - Clear screen blocks:\t\t\t\t", /A, ClearScrBlock, "\t= busy [ ", /D, $ - ClearScrBlock, " byte(s)  ]"

                endif ; ~_MODULE_COMBAT_SCREEN_REFRESH_CLEAR_SCREEN_BLOCKS_


                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_BACKGROUND_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_BACKGROUND_

                module Background
; -----------------------------------------
; восстановление отмеченных блоков статического фона "поля боя"
; In:
; Out:
;   отметки экранных блоков сохранены
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX, IY
; Note:
;   ℹ️ необходимо включить страницу буфера статического фона
; -----------------------------------------
Restore:        ; настройка обхода экранных блоков без очистки отметок
.Copy           EQU $+2
                LD IX, #0000                                                    ; адрес копировщика блока в выделенном буфере
                LD HL, Combat.Adr.ScreenBlock
                OR A                                                            ; сброс переноса для сохранения отметок
                include "Source/Modules/Combat/SharedScreen/Screen/MemcpyScreenBlocks.asm"
                include "Source/Modules/Combat/SharedScreen/Screen/RestoreScreenBlock.asm"

                endmodule

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_BACKGROUND_

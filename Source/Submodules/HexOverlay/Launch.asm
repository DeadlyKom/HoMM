
                ifndef _SUBMODULES_HEX_OVERLAY_LAUNCH_
                define _SUBMODULES_HEX_OVERLAY_LAUNCH_
; -----------------------------------------
; запуск сабмодуля подсветки гексагонов "поля боя"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Launch:         ; сохранение страницы сабмодуля подсветки
                SAVE_ASSETS_PAGE Kernel.Submodules.HexOverlay.Page              ; сохранение страницы загруженного ресурса

                CALL Launch.Allocate                                            ; выделение блока таблицы экранных адресов
                CALL Launch.Relocate                                            ; настройка адресов спрайтов подсветки
                CALL Submodules.HexOverlay.Tables.TG_HexOverlay                 ; формирование таблицы экранных адресов

                RET
                display " - Launch submodule 'HexOverlay':\t\t\t\t\t= busy [ ", /D, $-Launch, " byte(s) ]"

                endif ; ~_SUBMODULES_HEX_OVERLAY_LAUNCH_

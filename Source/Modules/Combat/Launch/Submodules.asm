
                ifndef _MODULE_COMBAT_LAUNCH_SUBMODULES_
                define _MODULE_COMBAT_LAUNCH_SUBMODULES_
; -----------------------------------------
; загрузка сабмодулей "сражения"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Submodules:     ; загрузка и инициализация
                CALL_IN_PAGE Page.AssetManager, Kernel.Submodules.Contour       ; сабмодуля "обводки"
                JP_IN_PAGE Page.AssetManager, Kernel.Submodules.HexOverlay      ; сабмодуля подсветки гексагонов "поля боя"
; -----------------------------------------
; освобождение сабмодулей "сражения"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
.Release        ; освобождение ресурсов
                EXE_ASSETS_NOT_PARAM ASSETS_ID_SUBMODULE_CONTOUR, Contour.Release           ; освобождение сабмодуля "обводки"
                JP_EXE_ASSETS_NOT_PARAM ASSETS_ID_SUBMODULE_HEX_OVERLAY, HexOverlay.Release ; освобождение сабмодуля подсветки гексагонов "поля боя"

                endif ; ~_MODULE_COMBAT_LAUNCH_SUBMODULES_

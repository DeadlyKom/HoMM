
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
Submodules:     ; загрузка и инициализация сабмодуля "обводки"
                JP_IN_PAGE Page.AssetManager, Kernel.Submodules.Contour
; -----------------------------------------
; освобождение сабмодулей "сражения"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
.Release        ; освобождение сабмодуля "обводки"
                JP_EXE_ASSETS_NOT_PARAM ASSETS_ID_SUBMODULE_CONTOUR, Contour.Release

                endif ; ~_MODULE_COMBAT_LAUNCH_SUBMODULES_

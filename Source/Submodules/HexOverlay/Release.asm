
                ifndef _SUBMODULES_HEX_OVERLAY_RELEASE_
                define _SUBMODULES_HEX_OVERLAY_RELEASE_
; -----------------------------------------
; освобождение памяти и ресурса сабмодуля подсветки гексагонов "поля боя"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ необходимо включить страницу сабмодуля подсветки
; -----------------------------------------
Release:        CALL Launch.Release                                             ; освобождение блока таблицы экранных адресов
                JP_RELEASE_ASSETS_IN_PAGE ASSETS_ID_SUBMODULE_HEX_OVERLAY       ; освобождение ресурса сабмодуля подсветки

                endif ; ~_SUBMODULES_HEX_OVERLAY_RELEASE_

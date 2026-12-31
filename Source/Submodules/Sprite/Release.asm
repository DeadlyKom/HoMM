
                ifndef _SUBMODULES_SPRITE_RELEASE_
                define _SUBMODULES_SPRITE_RELEASE_
; -----------------------------------------
; освобождение ресурса сабмодуля регистрации спрайтов
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ необходимо включить страницу сабмодуля регистрации спрайтов
;   Adr.CodeToScr используется временно и не требует освобождения через менеджер ресурсов
; -----------------------------------------
Release:        JP_RELEASE_ASSETS_IN_PAGE ASSETS_ID_SUBMODULE_SPRITE

                endif ; ~_SUBMODULES_SPRITE_RELEASE_

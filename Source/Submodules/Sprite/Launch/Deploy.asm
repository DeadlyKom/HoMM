
                ifndef _SUBMODULES_SPRITE_LAUNCH_DEPLOY_
                define _SUBMODULES_SPRITE_LAUNCH_DEPLOY_
; -----------------------------------------
; копирование процедур регистрации в общую память для переключения страниц графики
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу сабмодуля регистрации спрайтов
; -----------------------------------------
Deploy:         JP_MEMCPY Submodules.Sprite.Code, Adr.CodeToScr, Submodules.Sprite.CodeSize

                endif ; ~_SUBMODULES_SPRITE_LAUNCH_DEPLOY_

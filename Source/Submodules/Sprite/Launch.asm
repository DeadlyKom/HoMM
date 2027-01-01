
                ifndef _SUBMODULES_SPRITE_LAUNCH_
                define _SUBMODULES_SPRITE_LAUNCH_
; -----------------------------------------
; запуск сабмодуля регистрации спрайтов
; In:
; Out:
;   процедуры регистрации доступны в Adr.CodeToScr
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Launch:         ; сохранение страницы сабмодуля регистрации спрайтов
                SAVE_ASSETS_PAGE Kernel.Submodules.Sprite.Page                  ; сохранение страницы загруженного ресурса
                JP Launch.Deploy                                                ; развёртывание процедур регистрации спрайтов
                display " - Launch submodule 'Sprite':\t\t\t\t\t\t= busy [ ", /D, $-Launch, " byte(s) ]"

                endif ; ~_SUBMODULES_SPRITE_LAUNCH_


                ifndef _SUBMODULE_SPRITE_EXECUTE_
                define _SUBMODULE_SPRITE_EXECUTE_
; -----------------------------------------
; запуск сабмодуля регистрации спрайтов
; In:
; Out:
;   процедуры регистрации доступны в Adr.CodeToScr
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   вызывающий модуль восстанавливает свою страницу через CALL_IN_PAGE
; -----------------------------------------
Sprite:         ; точка запуска сабмодуля регистрации спрайтов
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                PRE_LAUNCH_CHECK ASSETS_ID_SUBMODULE_SPRITE                     ; проверка перед запуском ресурса
                LOAD_EXE_ASSETS ASSETS_ID_SUBMODULE_SPRITE                      ; загрузка и запуск сабмодуля регистрации спрайтов
.Page           DB #00                                                          ; страница загруженного сабмодуля

                endif ; ~_SUBMODULE_SPRITE_EXECUTE_

                ifndef _SUBMODULE_HEX_OVERLAY_EXECUTE_
                define _SUBMODULE_HEX_OVERLAY_EXECUTE_
; -----------------------------------------
; запуск сабмодуля подсветки гексагонов "поля боя"
; In:
; Out:
; Corrupt:
; Note:
; -----------------------------------------
HexOverlay:     ; точка запуска сабмодуля подсветки гексагонов "поля боя"
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                PRE_LAUNCH_CHECK ASSETS_ID_SUBMODULE_HEX_OVERLAY                ; проверка перед запуском ресурса
                LOAD_EXE_ASSETS ASSETS_ID_SUBMODULE_HEX_OVERLAY                 ; загрузка и запуск сабмодуля подсветки гексагонов "поля боя"
.Page           DB #00                                                          ; страница расположения загруженного FAssets

                endif ; ~_SUBMODULE_HEX_OVERLAY_EXECUTE_


                ifndef _MODULE_COMBAT_LAUNCH_DEPLOY_
                define _MODULE_COMBAT_LAUNCH_DEPLOY_
; -----------------------------------------
; развёртывание кода "сражения"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF'
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Deploy:         RES_USER_HANDLER                                                ; отключение обработчика прерывания перед заменой SharedCode
                HALT                                                            ; синхронизация

                ; копирование блока SharedCode в общую область памяти
                MEMCPY Combat.Adr.Deploy, Adr.Combat, \
                            Combat.Size.Deploy

                ; копирование кода обновления экранных блоков в страницу теневого экрана
                MEMCPY_PAGE Combat.Adr.ScreenCode, Adr.SharedScreen, \
                            Page.SharedScreen, Combat.Size.ScreenCode
                RET

                endif ; ~_MODULE_COMBAT_LAUNCH_DEPLOY_

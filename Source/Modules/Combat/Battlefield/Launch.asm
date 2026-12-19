
                ifndef _MODULE_COMBAT_BATTLEFIELD_PASS_
                define _MODULE_COMBAT_BATTLEFIELD_PASS_
; -----------------------------------------
; запуск построения карты "поля боя"
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Launch:         RES_USER_HANDLER                                                ; отключение обработчика прерывания перед заменой SharedCode
                HALT                                                            ; синхронизация

                ; копирование блока SharedCode в общую область памяти
                MEMCPY Combat.Battlefield.Adr.Deploy, \
                        Adr.Battlefield, \
                        Combat.Battlefield.Size.Deploy

                PUSH_FUNC_HL SharedCode.Stage.SaveBackground                    ; (5) сохранение статического фона "поля боя"
                PUSH_FUNC_HL SharedCode.Stage.DrawHexGrid                       ; (4) вывод сетки "поля боя"
                PUSH_FUNC_HL SharedCode.Stage.DrawHexagons                      ; (3) вывод гексагонов "поля боя"
                PUSH_FUNC_HL SharedCode.Stage.BuildTilemap                      ; (2) формирование тайлового буфера
                PUSH_FUNC_HL SharedCode.Stage.DrawTrim                          ; (1) вывод обрамления "поля боя"
                JP SharedCode.Stage.PrepareScreen                               ; (0) подготовка основного экрана

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_PASS_

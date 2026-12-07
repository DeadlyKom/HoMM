
                ifndef _MODULE_COMBAT_RESTORE_STATE_
                define _MODULE_COMBAT_RESTORE_STATE_
; -----------------------------------------
; возобновление работы модуля "сражения" (горячий запуск)
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ адрес исполнения неизвестен
;   рабочий код и настройки восстанавливаются из образа ресурса
; -----------------------------------------
RestoreState:   ; восстановление рабочего окружения "сражения"
                CALL Launch.BuildBackground                                     ; формирование карты "поля боя"
                CALL Launch.LoadPreset                                          ; загрузка пресета поля "сражения"
                CALL Launch.Deploy                                              ; восстановление общих блоков кода "сражения"
                CALL Launch.ClearState                                          ; очистка временных состояний "сражения"
                CALL Launch.Window                                              ; отображение окна "сражения"
                CALL Launch.Initialize                                          ; восстановление UI, главного цикла и обработчиков

                RET

                endif ; ~_MODULE_COMBAT_RESTORE_STATE_

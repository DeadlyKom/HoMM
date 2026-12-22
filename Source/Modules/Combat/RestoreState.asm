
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
                CALL Launch.BuildBattlefield                                    ; формирование карты "поля боя"
                CALL Launch.LoadPreset                                          ; загрузка пресета поля "сражения"
                JP Launch.Common                                                ; переход к общей части запуска "сражения"

                endif ; ~_MODULE_COMBAT_RESTORE_STATE_

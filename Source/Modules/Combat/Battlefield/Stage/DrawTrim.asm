
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_TRIM_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_TRIM_
; -----------------------------------------
; вывод обрамления "поля боя"
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
DrawTrim:       ; проверка наличия ресурса обрамления
                LD A, (IY + FBattlefieldPreset.TrimID)
                CP ASSETS_NONE
                RET Z                                                           ; выход, если ресурс обрамления отсутствует

                ; загрузка ресурса обрамления
                PUSH IY                                                         ; сохранение адреса пресета
                EX AF, AF'                                                      ; сохранение идентификатора ресурса
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                EX AF, AF'                                                      ; восстановление идентификатора ресурса
                PUSH AF                                                         ; сохранение идентификатора ресурса для освобождения
                LOAD_ASSETS_A                                                   ; загрузка сжатого ресурса
                JR C, .Release                                                  ; переход, если ресурс обрамления не загружен

                ; распаковка пикселей и атрибутов в основной экран
                LD DE, SCR_ADR_BASE
                CALL Decompressor.Forward

.Release        ; освобождение ресурса обрамления
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                POP AF                                                          ; восстановление идентификатора ресурса
                RELEASE_ASSET_A
                POP IY                                                          ; восстановление адреса пресета
                JP_SET_MODULE_PAGE_Combat                                       ; включение страницы модуля "сражения"

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_TRIM_

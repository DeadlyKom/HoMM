
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEXAGONS_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEXAGONS_
; -----------------------------------------
; вывод гексагонов "поля боя"
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
DrawHexagons:   ; проверка наличия пака тайлов
                LD A, (IY + FBattlefieldPreset.TilesID)
                CP ASSETS_NONE
                RET Z                                                           ; выход, если пак тайлов отсутствует

                ; загрузка ресурса тайлов
                PUSH IY                                                         ; сохранение адреса пресета
                EX AF, AF'                                                      ; сохранение идентификатора ресурса
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                EX AF, AF'                                                      ; восстановление идентификатора ресурса
                PUSH AF                                                         ; сохранение идентификатора ресурса для освобождения
                LOAD_ASSETS_A                                                   ; загрузка и распаковка пака тайлов
                JR C, .Release                                                  ; переход, если пак тайлов не загружен

                ; подготовка старшего адреса массива спрайтов для расчёта адреса тайла
                LD A, H
                ADD A, A    ; x2
                LD (Hex.Trim.DrawField.HextileSprAdrH), A

                ; вывод гексагонов из тайлового буфера
                CALL Hex.Trim.DrawField

.Release        ; освобождение пака тайлов
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                POP AF                                                          ; восстановление идентификатора ресурса
                RELEASE_ASSET_A
                POP IY                                                          ; восстановление адреса пресета
                JP_SET_MODULE_PAGE_Combat                                       ; включение страницы модуля "сражения"

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEXAGONS_


                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_PREPARE_SCREEN_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_PREPARE_SCREEN_
; -----------------------------------------
; подготовка основного экрана
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
PrepareScreen:  ; затемнение теневого экрана перед показом
                SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                CLS SCR_ADR_SHADOW, 0xFF                                        ; очистка теневого экрана
                ATTR_IPB SCR_ADR_SHADOW, BLACK, WHITE, 0                        ; очистка атрибутов теневого экрана                
                HALT                                                            ; синхронизация
                SHOW_SHADOW_SCREEN                                              ; отображение теневого экрана

                ; подготовка основного экрана
                CLS SCR_ADR_BASE, 0xFF                                          ; очистка основного экрана
                ATTR_IPB SCR_ADR_BASE, BLACK, WHITE, 0                          ; очистка атрибутов основного экрана
                JP_SET_MODULE_PAGE_Combat                                       ; включить страницу модуля "сражения"

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_PREPARE_SCREEN_

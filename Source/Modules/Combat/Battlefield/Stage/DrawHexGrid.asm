
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEX_GRID_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEX_GRID_
; -----------------------------------------
; вывод сетки "поля боя"
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
DrawHexGrid:    ; проверка отображения сетки "поля боя"
                CHECK_CONFIG_FLAG_A Graphics, GRAPHICS_HEX_GRID_BIT
                RET Z                                                           ; выход, если сетка выключена

                ; вывод сетки в странице сабмодуля подсветки
                PUSH IY                                                         ; сохранение адреса пресета
                EXE_ASSETS_NOT_PARAM \
                    ASSETS_ID_SUBMODULE_HEX_OVERLAY, \
                    HexOverlay.DrawHexGrid
                POP IY                                                          ; восстановление адреса пресета
                RET

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEX_GRID_

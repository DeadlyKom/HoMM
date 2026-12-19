
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEX_GRID_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEX_GRID_
; -----------------------------------------
; вывод сетки "поля боя"
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   AF
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
DrawHexGrid:    ; проверка отображения сетки "поля боя"
                CHECK_CONFIG_OPTIONS_FLAG_A O_HEX_GRID
                RET Z                                                           ; выход, если сетка выключена

                RET

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_DRAW_HEX_GRID_

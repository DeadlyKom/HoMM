
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_BUILD_TILEMAP_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_BUILD_TILEMAP_
; -----------------------------------------
; формирование тайлового буфера
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   HL, BC, AF, HL', DE', BC'
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
BuildTilemap:   ; заполнение тайлового буфера случайными тестовыми ID
                LD HL, Adr.TilemapBuffer
                LD B, COMBAT_HEX_NUM

.Fill           EXX

.Random         ; выбор ID одного из трёх тайлов тестового пака
                CALL Math.Rand8
                AND #03
                CP #03
                JR Z, .Random                                                   ; переход, если получен ID за пределами тестового пака

                EXX
                LD (HL), A
                INC L
                DJNZ .Fill
                RET

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_BUILD_TILEMAP_

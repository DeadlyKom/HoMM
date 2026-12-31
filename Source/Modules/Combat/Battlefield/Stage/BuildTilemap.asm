
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_BUILD_TILEMAP_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_BUILD_TILEMAP_
; -----------------------------------------
; формирование тайлового буфера
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
BuildTilemap:   ; проверка наличия пака тайлов
                LD A, (IY + FBattlefieldPreset.TilesID)
                CP ASSETS_NONE
                RET Z                                                           ; выход, если пак тайлов отсутствует

                ; получение размера распакованного пака тайлов
                PUSH AF
                SET_PAGE_ASSETS
                POP AF
                ASSETS_ADR_A
                CALL AssetsManager.CalcSizeToBlock
                PUSH BC
                SET_MODULE_PAGE_Combat
                POP BC

                ; расчёт количества тайлов в паке
                LD A, B
                LD DE, COMBAT_HEXTILE_PAIR_SIZE
                CALL Math.Div16x16_16

                ; расчёт маски выбора ID по количеству тайлов
                LD A, #01
.Mask           CP C
                JR NC, .MaskReady                                               ; переход, если диапазон маски вмещает все тайлы

                ADD A, A    ; x2
                JR .Mask

.MaskReady      DEC A
                LD D, A

                ; заполнение тайлового буфера случайными ID
                LD HL, Adr.TilemapBuffer
                LD B, COMBAT_HEX_NUM

.Random         EXX
                CALL Math.Rand8
                EXX
                AND D

                ; проверка диапазона выбранного ID
                CP C
                JR NC, .Random                                                  ; переход, если ID за пределами пака тайлов

                LD (HL), A
                INC L
                DJNZ .Random
                RET

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_BUILD_TILEMAP_

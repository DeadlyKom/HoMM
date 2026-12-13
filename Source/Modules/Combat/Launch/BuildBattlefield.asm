
                ifndef _MODULE_COMBAT_LAUNCH_BUILD_BATTLEFIELD_
                define _MODULE_COMBAT_LAUNCH_BUILD_BATTLEFIELD_
; -----------------------------------------
; формирование карты "поля боя"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX, IY
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
BuildBattlefield; -----------------------------------------
                ; чтение свойств поверхности гексагонального тайла под выбранным героем
                ; In:
                ; Out:
                ;   D - свойство поверхности (FMapSurface.Property)
                ;   E - проходимость поверхности (FMapSurface.Passability)
                ;   флаг переполнения сброшен, если выбранный герой отсутствует
                ; Corrupt:
                ;   HL, DE, BC, AF, AF', IX, IY
                ; -----------------------------------------
                CALL Combat.Utilities.HextileProperty
                DEBUG_BREAK_POINT_NC                                            ; ошибка, выбранный герой отсутствует

                ; -----------------------------------------
                ;   регистр E (FMapSurface.Passability)
                ;
                ;   +----+----+----+----+----+----+----+----+
                ;   |  7 |  6 |  5 |  4 |  3 |  2 |  1 |  0 |
                ;   +----+----+----+----+----+----+----+----+
                ;   | T2 | T1 | T0 | C4 | C3 | C2 | C1 | C0 |
                ;   +----+----+----+----+----+----+----+----+
                ;
                ;   T2-T0   [7..5]  - тип поверхности для построения карты расстояний "Директора"
                ;                     см. Source/Director/DistanceMap/Initialize.asm
                ;                       000 - обычная
                ;                       110 - дорога
                ;                       111 - поселение
                ;   C4-C0   [4..0]  - стоимость перемещения по поверхности
                ; -----------------------------------------

                ; -----------------------------------------
                ; регистр D (FMapSurface.Property)
                ;
                ;   +----+----+----+----+----+----+----+----+
                ;   |  7 |  6 |  5 |  4 |  3 |  2 |  1 |  0 |
                ;   +----+----+----+----+----+----+----+----+
                ;   | R2 | R1 | R0 | T4 | T3 | T2 | T1 | T0 |
                ;   +----+----+----+----+----+----+----+----+
                ;
                ;   R2-R0   [7..5]  - модификатор разведки
                ;                       110 - модификатор  -2
                ;                       111 - модификатор  -1
                ;                       000 - без изменения
                ;                       001 - модификатор  +1
                ;                       010 - модификатор  +2
                ;                       011 - модификатор  +3
                ;   T4-T0   [4..0]  - тип поверхности
                ; -----------------------------------------

                ; расчёт адреса структуры FBattlefieldPreset из таблицы
                LD A, D
                AND SURFACE_TYPE_MASK

                ifdef _DEBUG
                CP .Presets.Num                                                 ; проверка наличия пресета для типа поверхности
                DEBUG_BREAK_POINT_NC                                            ; ошибка, тип поверхности выходит за пределы таблицы пресетов
                endif

                if FBattlefieldPreset != 4
                error "address calculation error"
                endif

                ADD A, A    ; x2
                ADD A, A    ; x4

                LD IY, .Presets
                ADD A, IYL
                LD IYL, A
                ADC A, IYH
                SUB IYL
                LD IYH, A

                ; запуск построения карты "поля боя"
                JP Combat.Battlefield.Launch

MAKE_BATTLEFIELD_PRESET macro TilesID?, TrimID?, Flags?
                FBattlefieldPreset {TilesID?, TrimID?, Flags?, 0x00}
                endm

.Presets        ; пресеты в порядке SURFACE_TYPE_*
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_ID_HEX_BATTLEFIELD_GRASSLANDS, \
                    ASSETS_ID_TRIM_BATTLEFIELD_GRASSLANDS, \
                    BATTLEFIELD_PRESET_FLAG_NONE                                ; SURFACE_TYPE_GRASSLANDS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_ID_HEX_BATTLEFIELD_FORESTS, \
                    ASSETS_ID_TRIM_BATTLEFIELD_FORESTS, \
                    BATTLEFIELD_PRESET_FLAG_NONE                                ; SURFACE_TYPE_FORESTS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_ID_HEX_BATTLEFIELD_MOUNTAINS, \
                    ASSETS_ID_TRIM_BATTLEFIELD_MOUNTAINS, \
                    BATTLEFIELD_PRESET_FLAG_NONE                                ; SURFACE_TYPE_MOUNTAINS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_PLAINS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_STEPPES
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_SWAMPS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_TAIGA
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_TUNDRA
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_ARCTIC_TUNDRA
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_ICE_DESERTS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_SNOWFIELDS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_CAVES
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_CRATERS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_VOLCANIC_AREAS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_CLIFFS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_COAST
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_ISLANDS
                MAKE_BATTLEFIELD_PRESET \
                    ASSETS_NONE, ASSETS_NONE, BATTLEFIELD_PRESET_FLAG_NONE      ; SURFACE_TYPE_LAKES_RIVERS
.Presets.Num    EQU ($-.Presets) / FBattlefieldPreset                           ; количество пресетов

                endif ; ~_MODULE_COMBAT_LAUNCH_BUILD_BATTLEFIELD_

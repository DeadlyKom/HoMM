
                ifndef _CONST_MAP_SURFACE_
                define _CONST_MAP_SURFACE_
; -----------------------------------------
;   проходимость (младший байт)
; -----------------------------------------
SURFACE_DIST_TYPE_BIT       EQU 0x05                                            ; типы поверхностей для построения карты расстояний "Директора"
                                                                                ; см. Source/Director/DistanceMap/Initialize.asm
SURFACE_DIST_TYPE_NORMAL    EQU 0x00 << SURFACE_DIST_TYPE_BIT                   ; тип поверхности - обычная
SURFACE_DIST_TYPE_ROAD      EQU 0x06 << SURFACE_DIST_TYPE_BIT                   ; тип поверхности - дорога      (6)
SURFACE_DIST_TYPE_SETTLEMENT EQU 0x07 << SURFACE_DIST_TYPE_BIT                  ; тип поверхности - поселение   (7)
SURFACE_DIST_TYPE_MASK      EQU %11100000                                       ; маска типа поверхности
SURFACE_STEP_COST_MASK      EQU %00011111                                       ; маска стоимости прохода по поверхности

; -----------------------------------------
;   модификатор разведки в свойстве (старший байт)
; -----------------------------------------
SURFACE_RECON_MOD_BIT       EQU 0x05
SURFACE_RECON_MOD_0         EQU 0x00 << SURFACE_RECON_MOD_BIT                   ; модификатор разведки +0
SURFACE_RECON_POS_MOD_1     EQU 0x01 << SURFACE_RECON_MOD_BIT                   ; модификатор разведки +1
SURFACE_RECON_POS_MOD_2     EQU 0x02 << SURFACE_RECON_MOD_BIT                   ; модификатор разведки +2
SURFACE_RECON_POS_MOD_3     EQU 0x03 << SURFACE_RECON_MOD_BIT                   ; модификатор разведки +3
SURFACE_RECON_NEG_MOD_2     EQU 0x06 << SURFACE_RECON_MOD_BIT                   ; модификатор разведки -2
SURFACE_RECON_NEG_MOD_1     EQU 0x07 << SURFACE_RECON_MOD_BIT                   ; модификатор разведки -1
SURFACE_RECON_MOD_MASK      EQU %11100000                                       ; маска модификатора разведки

; -----------------------------------------
;   типы поверхностей в свойстве (старший байт)
; -----------------------------------------
SURFACE_TYPE_BIT            EQU 0x00                                            ; тип поверхности для выбора паков "сражения"
SURFACE_TYPE_GRASSLANDS     EQU 0x00 << SURFACE_TYPE_BIT                        ; луга
SURFACE_TYPE_FORESTS        EQU 0x01 << SURFACE_TYPE_BIT                        ; леса/плотный лес
SURFACE_TYPE_MOUNTAINS      EQU 0x02 << SURFACE_TYPE_BIT                        ; горы
SURFACE_TYPE_PLAINS         EQU 0x03 << SURFACE_TYPE_BIT                        ; равнины
SURFACE_TYPE_STEPPES        EQU 0x04 << SURFACE_TYPE_BIT                        ; степи
SURFACE_TYPE_SWAMPS         EQU 0x05 << SURFACE_TYPE_BIT                        ; болота
SURFACE_TYPE_TAIGA          EQU 0x06 << SURFACE_TYPE_BIT                        ; тайга
SURFACE_TYPE_TUNDRA         EQU 0x07 << SURFACE_TYPE_BIT                        ; тундра
SURFACE_TYPE_ARCTIC_TUNDRA  EQU 0x08 << SURFACE_TYPE_BIT                        ; арктическая тундра
SURFACE_TYPE_ICE_DESERTS    EQU 0x09 << SURFACE_TYPE_BIT                        ; ледяные пустыни
SURFACE_TYPE_SNOWFIELDS     EQU 0x0A << SURFACE_TYPE_BIT                        ; снеговые поля
SURFACE_TYPE_CAVES          EQU 0x0B << SURFACE_TYPE_BIT                        ; пещеры
SURFACE_TYPE_CRATERS        EQU 0x0C << SURFACE_TYPE_BIT                        ; кратеры
SURFACE_TYPE_VOLCANIC_AREAS EQU 0x0D << SURFACE_TYPE_BIT                        ; вулканические области
SURFACE_TYPE_CLIFFS         EQU 0x0E << SURFACE_TYPE_BIT                        ; морские обрывы
SURFACE_TYPE_COAST          EQU 0x0F << SURFACE_TYPE_BIT                        ; морское побережье
SURFACE_TYPE_ISLANDS        EQU 0x10 << SURFACE_TYPE_BIT                        ; острова
SURFACE_TYPE_LAKES_RIVERS   EQU 0x11 << SURFACE_TYPE_BIT                        ; озёра/реки
SURFACE_TYPE_MASK           EQU %00011111                                       ; маска типа поверхности в свойстве

                endif ; ~_CONST_MAP_SURFACE_

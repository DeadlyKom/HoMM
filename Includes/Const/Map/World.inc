
                ifndef _CONST_MAP_WORLD_
                define _CONST_MAP_WORLD_
MAX_WORLD_HEX           EQU 48
MAX_WORLD_HEX_X         EQU MAX_WORLD_HEX                                       ; максимальное количество гексагонов мира по горизонтали
MAX_WORLD_HEX_Y         EQU MAX_WORLD_HEX                                       ; максимальный количество гексагонов мира по вертикали
MAX_WORLD_CHUNK_X       EQU MAX_WORLD_HEX_X / Page0.ChunkArray.CHUNK_SIZE       ; максимальное количество чанков по горизонтали
MAX_WORLD_CHUNK_Y       EQU MAX_WORLD_HEX_Y / Page0.ChunkArray.CHUNK_SIZE       ; максимальный количество чанков по вертикали
MAX_WORLD_CHUNK_SIZE    EQU 36                                                  ; максимальный размер мира в чанках (MAX_WORLD_CHUNK_X * MAX_WORLD_CHUNK_Y)

HEXTILE_SIZE_X          EQU 6                                                   ; ширина гексагона по горизонтали (в знакоместах)
HEXTILE_SIZE_Y          EQU 5                                                   ; высота гексагона по вертикали (в знакоместах)
HEXTILE_BASE_SIZE_Y     EQU 4                                                   ; высота основания гексагона по вертикали (в знакоместах)
HEXTILE_ALL_Y           EQU 8                                                   ; максимальная высота гексагона по вертикали (в знакоместах)

HEXTILE_HALF_X          EQU (HEXTILE_SIZE_X >> 1) << 3                          ; половина ширины гексагона в пикселях
HEXTILE_SLOPE_Y         EQU (HEXTILE_BASE_SIZE_Y >> 2) << 3                     ; высота скоса гексагона в пикселях
HEXTILE_TG_SCALE        EQU 1 << 8                                              ; масштаб тангенса, 8 бит дробной части
HEXTILE_SLOPE_TG        EQU HEXTILE_SLOPE_Y * HEXTILE_TG_SCALE / HEXTILE_HALF_X ; тангенс угла наклона грани гексагона


                endif ; ~_CONST_MAP_WORLD_

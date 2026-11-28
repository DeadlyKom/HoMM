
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


                endif ; ~_CONST_MAP_WORLD_

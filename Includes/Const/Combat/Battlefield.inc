
                ifndef _CONST_COMBAT_BATTLEFIELD_
                define _CONST_COMBAT_BATTLEFIELD_
MAX_COMBAT_HEX_X            EQU 10                                              ; максимальное количество гексагонов в ряду "сражения"
MAX_COMBAT_HEX_Y            EQU  9                                              ; количество рядов "сражения"

COMBAT_HEX_START_X          EQU 16                                              ; координата X первого занятого байта верхнего левого гексагона в пикселях
COMBAT_HEX_START_Y          EQU 35                                              ; координата Y верхнего левого гексагона в пикселях
                
COMBAT_HEX_NUM              EQU MAX_COMBAT_HEX_X * MAX_COMBAT_HEX_Y \
                                - (MAX_COMBAT_HEX_Y / 2)                        ; общего количества гексагонов, каждый нечётный ряд короче на одну клетку
COMBAT_HEXTILE_SIZE_X       EQU 24                                              ; ширина гексагона по горизонтали (в пикселях)
COMBAT_HEXTILE_BASE_SIZE_Y  EQU 22                                              ; высота основания гексагона по вертикали (в пикселях)
COMBAT_HEXTILE_ALL_Y        EQU 24                                              ; максимальная высота гексагона по вертикали (в пикселях)
COMBAT_HEXTILE_PAIR_SIZE    EQU 136                                             ; размер пары спрайтов тайла
COMBAT_HEX_OVERLAY_SIZE     EQU 58                                              ; размер обычного спрайта подсветки гексагона в байтах

COMBAT_HEXTILE_STEP_X       EQU 12                                              ; шаг соседних рядов по горизонтали (в пикселях)
COMBAT_HEXTILE_STEP_Y       EQU 16                                              ; шаг соседних рядов по вертикали (в пикселях)

COMBAT_MAX_SCR_BLOCK_X      EQU 16                                              ; количество экранных блоков в ряду "сражения"
COMBAT_MAX_SCR_BLOCK_Y      EQU 12                                              ; количество рядов экранных блоков "сражения"
COMBAT_SCR_BLOCK_NUM        EQU COMBAT_MAX_SCR_BLOCK_X * COMBAT_MAX_SCR_BLOCK_Y ; общее количество экранных блоков
COMBAT_SCR_BLOCK_MAP_SIZE   EQU COMBAT_SCR_BLOCK_NUM >> 3                       ; размер карты обновления экранных блоков в байтах

                endif ; ~_CONST_COMBAT_BATTLEFIELD_

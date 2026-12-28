
                ifndef _CONST_COMBAT_TROOP_
                define _CONST_COMBAT_TROOP_
TROOP_MAX               EQU 255                                                 ; максимальное количество отрядов
TROOP_SIZE              EQU 16                                                  ; размер структуры отряда в байтах
TROOP_ID_NONE           EQU #FF                                                 ; идентификатор отсутствия отряда
TROOP_OWNER_ID_NONE     EQU #FF                                                 ; идентификатор отсутствия владельца отряда

TROOP_HERO_MAX          EQU 5                                                   ; максимальное количество слотов под отряды у героя
TROOP_CASTLE_MAX        EQU 8                                                   ; максимальное количество слотов под отряды в замке
TROOP_SETTLEMENT_MIN    EQU 3                                                   ; минимальное количество слотов под отряды в поселении
TROOP_SETTLEMENT_MAX    EQU 4                                                   ; максимальное количество слотов под отряды в поселении
TROOP_CAMP_MIN          EQU 5                                                   ; минимальное количество слотов под отряды в лагере
TROOP_CAMP_MAX          EQU 8                                                   ; максимальное количество слотов под отряды в лагере

                endif ; ~_CONST_COMBAT_TROOP_

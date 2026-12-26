
                ifndef _CONST_COMBAT_FLAGS_
                define _CONST_COMBAT_FLAGS_
; -----------------------------------------
;   значения для поля FCreature.Flags
;   номер бита указан внутри байта, маска учитывает положение байта в поле
;
;   старший байт (FCreature.Flags + 2)
; -----------------------------------------
CREATURE_NO_MORALE_BIT              EQU 0x02                                    ; флаг, отсутствие влияния морали
CREATURE_NO_RETALIATION_BIT         EQU 0x01                                    ; флаг, противник не отвечает на атаку
CREATURE_DOUBLE_ATTACK_BIT          EQU 0x00                                    ; флаг, двойная атака

CREATURE_NO_MORALE                  EQU 1 << (16 + CREATURE_NO_MORALE_BIT)
CREATURE_NO_RETALIATION             EQU 1 << (16 + CREATURE_NO_RETALIATION_BIT)
CREATURE_DOUBLE_ATTACK              EQU 1 << (16 + CREATURE_DOUBLE_ATTACK_BIT)

; -----------------------------------------
;   средний байт (FCreature.Flags + 1)
; -----------------------------------------
CREATURE_NO_MELEE_PENALTY_BIT       EQU 0x07                                    ; флаг, отсутствие штрафа в ближнем бою
CREATURE_AIR_IMMUNITY_BIT           EQU 0x06                                    ; флаг, иммунитет к магии воздуха
CREATURE_FIRE_IMMUNITY_BIT          EQU 0x05                                    ; флаг, иммунитет к магии огня
CREATURE_WATER_IMMUNITY_BIT         EQU 0x04                                    ; флаг, иммунитет к магии воды
CREATURE_EARTH_IMMUNITY_BIT         EQU 0x03                                    ; флаг, иммунитет к магии земли
CREATURE_MIND_IMMUNITY_BIT          EQU 0x02                                    ; флаг, иммунитет к магии разума
CREATURE_ALIVE_BIT                  EQU 0x01                                    ; флаг, живое существо
CREATURE_UNDEAD_BIT                 EQU 0x00                                    ; флаг, существо относится к нежити

CREATURE_NO_MELEE_PENALTY           EQU 1 << (8 + CREATURE_NO_MELEE_PENALTY_BIT)
CREATURE_AIR_IMMUNITY               EQU 1 << (8 + CREATURE_AIR_IMMUNITY_BIT)
CREATURE_FIRE_IMMUNITY              EQU 1 << (8 + CREATURE_FIRE_IMMUNITY_BIT)
CREATURE_WATER_IMMUNITY             EQU 1 << (8 + CREATURE_WATER_IMMUNITY_BIT)
CREATURE_EARTH_IMMUNITY             EQU 1 << (8 + CREATURE_EARTH_IMMUNITY_BIT)
CREATURE_MIND_IMMUNITY              EQU 1 << (8 + CREATURE_MIND_IMMUNITY_BIT)
CREATURE_ALIVE                      EQU 1 << (8 + CREATURE_ALIVE_BIT)
CREATURE_UNDEAD                     EQU 1 << (8 + CREATURE_UNDEAD_BIT)

; -----------------------------------------
;   младший байт (FCreature.Flags)
; -----------------------------------------
CREATURE_DESTROY_WALLS_BIT          EQU 0x07                                    ; флаг, способность разрушать стены
CREATURE_ATTACK_AREA_OF_EFFECT_BIT  EQU 0x06                                    ; флаг, атака по площади
CREATURE_ATTACK_ALL_AROUND_BIT      EQU 0x05                                    ; флаг, атака всех окружающих противников
CREATURE_THREE_HEADED_ATTACK_BIT    EQU 0x04                                    ; флаг, атака трёх ближайших гексагонов
CREATURE_BREATH_ATTACK_BIT          EQU 0x03                                    ; флаг, сквозная атака двух гексагонов
CREATURE_SHOOTER_BIT                EQU 0x02                                    ; флаг, стреляющее существо
CREATURE_FLYER_BIT                  EQU 0x01                                    ; флаг, летающее существо
CREATURE_DOUBLE_WIDE_BIT            EQU 0x00                                    ; флаг, существо занимает два гексагона

CREATURE_DESTROY_WALLS              EQU 1 << CREATURE_DESTROY_WALLS_BIT
CREATURE_ATTACK_AREA_OF_EFFECT      EQU 1 << CREATURE_ATTACK_AREA_OF_EFFECT_BIT
CREATURE_ATTACK_ALL_AROUND          EQU 1 << CREATURE_ATTACK_ALL_AROUND_BIT
CREATURE_THREE_HEADED_ATTACK        EQU 1 << CREATURE_THREE_HEADED_ATTACK_BIT
CREATURE_BREATH_ATTACK              EQU 1 << CREATURE_BREATH_ATTACK_BIT
CREATURE_SHOOTER                    EQU 1 << CREATURE_SHOOTER_BIT
CREATURE_FLYER                      EQU 1 << CREATURE_FLYER_BIT
CREATURE_DOUBLE_WIDE                EQU 1 << CREATURE_DOUBLE_WIDE_BIT

; -----------------------------------------
;   значения для поля FTroop.Flags
; -----------------------------------------
TROOP_RANK_BIT                      EQU 0x06                                    ; младший бит ранга отряда
TROOP_RANK_MASK                     EQU %11000000                               ; маска ранга отряда
TROOP_SIDE_BIT                      EQU 0x05                                    ; флаг, сторона сражения

TROOP_RANK_NORMAL                   EQU 0 << TROOP_RANK_BIT                     ; обычный
TROOP_RANK_ELITE                    EQU 1 << TROOP_RANK_BIT                     ; элитный
TROOP_RANK_BOSS                     EQU 2 << TROOP_RANK_BIT                     ; босс
TROOP_RANK_HERO                     EQU 3 << TROOP_RANK_BIT                     ; герой

TROOP_SIDE_PLAYER                   EQU 0 << TROOP_SIDE_BIT                     ; игрок
TROOP_SIDE_ENEMY                    EQU 1 << TROOP_SIDE_BIT                     ; противник

; -----------------------------------------
;   значения для поля FCombatTroop.Flags
; -----------------------------------------
COMBAT_TROOP_CANNOT_MOVE_BIT        EQU 0x07                                    ; флаг, отряд обездвижен
COMBAT_TROOP_SUMMON_BIT             EQU 0x06                                    ; флаг, отряд призван
COMBAT_TROOP_CLONE_BIT              EQU 0x05                                    ; флаг, отряд является клоном
COMBAT_TROOP_MORALE_BIT             EQU 0x04                                    ; флаг, в текущем раунде сработала мораль
COMBAT_TROOP_DEFENDING_BIT          EQU 0x03                                    ; флаг, отряд находится в режиме защиты
COMBAT_TROOP_WAITING_BIT            EQU 0x02                                    ; флаг, отряд отложил ход
COMBAT_TROOP_DONE_BIT               EQU 0x01                                    ; флаг, отряд завершил ход

COMBAT_TROOP_CANNOT_MOVE            EQU 1 << COMBAT_TROOP_CANNOT_MOVE_BIT
COMBAT_TROOP_SUMMON                 EQU 1 << COMBAT_TROOP_SUMMON_BIT
COMBAT_TROOP_CLONE                  EQU 1 << COMBAT_TROOP_CLONE_BIT
COMBAT_TROOP_MORALE                 EQU 1 << COMBAT_TROOP_MORALE_BIT
COMBAT_TROOP_DEFENDING              EQU 1 << COMBAT_TROOP_DEFENDING_BIT
COMBAT_TROOP_WAITING                EQU 1 << COMBAT_TROOP_WAITING_BIT
COMBAT_TROOP_DONE                   EQU 1 << COMBAT_TROOP_DONE_BIT

                endif ; ~_CONST_COMBAT_FLAGS_

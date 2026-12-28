
                ifndef _CONST_MEMORY_MAP_PAGE_6_
                define _CONST_MEMORY_MAP_PAGE_6_

                ;   +-------+------------------------------------------+-------+
                ;   | #C000 |                      Combat.ObjectsArray | #0800 |
                ;   +-------+------------------------------------------+-------+
                ;   | #C800 |                       Combat.TroopsArray | #0FF0 |
                ;   +-------+------------------------------------------+-------+
                ;   | #D7F0 |                             Combat.State | #0010 |
                ;   +-------+------------------------------------------+-------+
                ;   | #D800 |                                 свободно | #1800 |
                ;   +-------+------------------------------------------+-------+
                ;   | #F000 |                                     Code | #1000 | ; блок кода
                ;   +-------+------------------------------------------+-------+

                module Page
CombatData      EQU PAGE_6                                                      ; страница данных сражений и подземелий
                endmodule

                module Size
                module Combat
ObjectsArray    EQU OBJECT_SIZE * COMBAT_OBJECT_MAX                             ; размер массива объектов "поля боя"
TroopsArray     EQU TROOP_SIZE * TROOP_MAX                                      ; размер массива отрядов
State           EQU #0010                                                       ; размер блока состояния "поля боя"
Code            EQU #1000                                                       ; размер блока кода
                endmodule
                endmodule

                module Adr
                module Combat
ObjectsArray    EQU #C000                                                       ; адрес массива объектов "поля боя"
TroopsArray     EQU #C800                                                       ; адрес массива отрядов
State           EQU #D7F0                                                       ; адрес структуры FCombatState
Code            EQU #F000                                                       ; адрес блока кода
                endmodule
                endmodule

                endif ; ~_CONST_MEMORY_MAP_PAGE_6_

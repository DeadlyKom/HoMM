
                ifndef _CONST_MEMORY_MAP_PAGE_6_
                define _CONST_MEMORY_MAP_PAGE_6_

                ;   +-------+------------------------------------------+-------+
                ;   | #C000 |                             ObjectsArray | #0800 |
                ;   +-------+------------------------------------------+-------+
                ;   | #C800 |                                 свободно | #2800 |
                ;   +-------+------------------------------------------+-------+
                ;   | #F000 |                                     Code | #1000 | ; блок кода
                ;   +-------+------------------------------------------+-------+

                module Page
CombatData      EQU PAGE_6                                                      ; страница данных сражений и подземелий
                endmodule

                module Size
                module Combat
ObjectsArray    EQU OBJECT_SIZE * COMBAT_OBJECT_MAX                             ; размер массива объектов "поля боя"
Code            EQU #1000                                                       ; размер блока кода
                endmodule
                endmodule

                module Adr
                module Combat
ObjectsArray    EQU #C000                                                       ; адрес массива объектов "поля боя"
Code            EQU #F000                                                       ; адрес блока кода
                endmodule
                endmodule

                endif ; ~_CONST_MEMORY_MAP_PAGE_6_

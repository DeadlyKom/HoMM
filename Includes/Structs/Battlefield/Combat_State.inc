
                ifndef _STRUCTS_COMBAT_BATTLEFIELD_COMBAT_STATE_
                define _STRUCTS_COMBAT_BATTLEFIELD_COMBAT_STATE_

                struct FCombatState                                             ; состояние "поля боя"                      [2 байта] / 16
TroopNum        DB #00                                                          ; количество мест в армиях, включая пустые  [1 байт]
ObjectNum       DB #00                                                          ; количество объектов "поля боя"            [1 байт]
                ends

                endif ; ~_STRUCTS_COMBAT_BATTLEFIELD_COMBAT_STATE_

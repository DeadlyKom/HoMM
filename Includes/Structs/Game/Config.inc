
                ifndef _STRUCTS_GAME_CONFIG_
                define _STRUCTS_GAME_CONFIG_

                struct FGameConfig                                              ; переменные конфигурации игры                                  [21 байт] / 32
Keys            FKeys                                                           ; основные клавиши                                              [8 байт]
HotKeys         FHotKeys                                                        ; горячие клавиши                                               [4 байта]
Options         FOptions                                                        ; игровые настройки                                             [9 байт]
                ends

                endif ; ~_STRUCTS_GAME_CONFIG_

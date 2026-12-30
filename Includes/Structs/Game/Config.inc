
                ifndef _STRUCTS_GAME_CONFIG_
                define _STRUCTS_GAME_CONFIG_

                struct FGameConfig                                              ; переменные конфигурации игры                                  [21 байт] / 32
Keys            FKeys                                                           ; основные клавиши                                              [8 байт]
HotKeys         FHotKeys                                                        ; горячие клавиши                                               [4 байта]
Options         FOptions                                                        ; игровые настройки                                             [5 байт]
SpeedCursorMin  DB #00                                                          ; минимальная скорость курсора                                  [1 байт]
SpeedCursorMax  DB #00                                                          ; максимальная скорость курсора                                 [1 байт]
SpeedScroll     DB #00                                                          ; скорость скролла тайловой карты                               [1 байт]
PlaybackSpeed   DB #00                                                          ; масштаб проигрывания мирового времени                         [1 байт]
                ends

                endif ; ~_STRUCTS_GAME_CONFIG_

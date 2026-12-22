
                ifndef _STRUCTS_COMBAT_BATTLEFIELD_PRESET_
                define _STRUCTS_COMBAT_BATTLEFIELD_PRESET_

                struct FBattlefieldPreset                                       ; пресет карты "поля боя"                   [4 байта]
TilesID         DB #00                                                          ; идентификатор пака тайлов                 [1 байт]
TrimID          DB #00                                                          ; идентификатор обрамления                  [1 байт]
Flags           DB #00                                                          ; флаги пресета                             [1 байт]
Dummy           DB #00                                                          ; резерв                                    [1 байт]
                ends

                endif ; ~_STRUCTS_COMBAT_BATTLEFIELD_PRESET_

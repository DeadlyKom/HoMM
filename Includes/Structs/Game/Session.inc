
                ifndef _STRUCTS_GAME_SESSION_
                define _STRUCTS_GAME_SESSION_

                struct FGameSession                                             ; переменные состояния "сессии"                                 [53 байта] / 128
SaveSlotID      DB #00                                                          ; номер активного слота сохранения                              [1 байт]
; ToDo: SaveSlot не должен находиться в текущей структуре, так как это временная структура,
;       которая формируется после загрузки или перед сохранением соответственно.
;       При вынесении необходимо пересмотреть инициализацию зависимых полей FGameSession
SaveSlot        FSaveSlot                                                       ; временные данные слота                                        [28 байт]
WorldInfo       FWorldInfo                                                      ; информация о "мире"                                           [12 байт]
PeriodTick      FTick                                                           ; период тиков                                                  [3 байта]
WorldTime       FWorldTime                                                      ; календарное игровое время                                     [7 байт]
WorldTimeCtrl   FWorldTimeControl                                               ; управление течением игрового времени                          [2 байта]
                ends

                endif ; ~_STRUCTS_GAME_SESSION_

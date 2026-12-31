
                ifndef _STRUCTS_EVENT_RECONNAISSANCE_
                define _STRUCTS_EVENT_RECONNAISSANCE_

                struct FEventReconnaissance                                     ; структура события рекогносцировки                         [11 байт] / 16
Super           FEvent                                                          ; базовая структура события
Group           DB #00                                                          ; группа владельца персонажа
Position        FVector8                                                        ; координаты рекогносцировки
Radius          DB #00                                                          ; радиус обзора персонажа в тайлах
Ring            DB #00                                                          ; радиус текущего кольца разведки
Frames          DB #00                                                          ; число смен кадра до открытия следующего кольца
                ends

                endif ; ~_STRUCTS_EVENT_RECONNAISSANCE_


                ifndef _STRUCTS_COMBAT_BATTLEFIELD_HEX_OVERLAY_
                define _STRUCTS_COMBAT_BATTLEFIELD_HEX_OVERLAY_

                ; первый байт Adr.RenderBuffer содержит количество записей FHexOverlay
                ; записи следуют сразу за счётчиком
                struct FHexOverlay                                              ; запись списка подсветки гексагонов        [2 байта]
Position        DB #00                                                          ; номер гексагона на поле боя (0–85)        [1 байт]
SpriteID        DB #00                                                          ; идентификатор спрайта подсветки           [1 байт]
                ends

                endif ; ~_STRUCTS_COMBAT_BATTLEFIELD_HEX_OVERLAY_

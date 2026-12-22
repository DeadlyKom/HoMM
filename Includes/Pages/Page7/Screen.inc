
                ifndef _PAGE_7_SCREEN_
                define _PAGE_7_SCREEN_

                module World
ScreenBlock:    ; обновление экранных блоков "мира"
.Clear          EQU World.SharedScreen.ScreenRefresh.ClearScrBlock              ; очистка screen block'ов
.HexAnalysis    EQU World.SharedScreen.ScreenRefresh.HexUpdateAnalysis          ; анализ обновления гексагонов
.Memcpy         EQU World.SharedScreen.ScreenRefresh.Memcpy                     ; копирование screen block'и в теневой экран
                endmodule

                module Combat
ScreenBlock:    ; обновление экранных блоков "сражения"
.Clear          EQU Combat.SharedScreen.ScreenRefresh.ClearScrBlock             ; очистка карты обновления экранных блоков
.Memcpy_16x16   EQU Combat.SharedScreen.ScreenRefresh.Memcpy.Screen_16x16       ; копирование блока 16x16 пикселей с атрибутами в теневой экран
                endmodule

                endif ; ~_PAGE_7_SCREEN_

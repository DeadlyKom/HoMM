
                ifndef _CODE_SUBMODULES_HEX_OVERLAY_PACK_
                define _CODE_SUBMODULES_HEX_OVERLAY_PACK_

                ; подготовка модуля для определения перемещаемых адресов
                MMU 3, PAGE_N
                ORG PASS * 0x100
                module HexOverlay

                display "Submodules 'HexOverlay':\t\t\t\t\t-------------------- [ ", /D, Size, " byte(s) ]\t\t\t[-]\t ------------------------"

                ; проверка прохода подготовки исходного кода
                if PASS != 2
Begin:          EQU $
                endif

                ; подключение содержимого модуля
                include "Source/Submodules/HexOverlay/Include.inc"

                ; проверка прохода определения исходного размера
                if     PASS != 2
Size:           EQU $-Begin                                                     ; размер кода
                endif

                ; упаковка перемещаемого кода и спрайтов подсветки
                COMPRESS_ASSET_CODE \
                "Builder/Assets/Code/Original/Submodules/HexOverlay/HexOverlay.pack", \
                "Builder/Assets/Code/Compressed/Submodules.HexOverlay.pack.ar"
                endmodule

                endif ; ~_CODE_SUBMODULES_HEX_OVERLAY_PACK_

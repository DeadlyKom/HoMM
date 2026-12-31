
                ifndef _CODE_SUBMODULES_SPRITE_PACK_
                define _CODE_SUBMODULES_SPRITE_PACK_

                ; подготовка модуля для определения перемещаемых адресов
                MMU 3, PAGE_N
                ORG PASS * 0x100
                module Sprite

                display "Submodules 'Sprite':\t\t\t\t\t-------------------- [ ", /D, Size, " byte(s) ]\t\t\t[-]\t ------------------------"

                ; проверка прохода подготовки исходного кода
                if PASS != 2
Begin:          EQU $
                endif

                ; подключение содержимого модуля
                include "Source/Submodules/Sprite/Include.inc"

                ; проверка прохода определения исходного размера
                if     PASS != 2
Size:           EQU $-Begin                                                     ; размер кода
                endif

                ; упаковка перемещаемого кода регистрации спрайтов
                COMPRESS_ASSET_CODE \
                "Builder/Assets/Code/Original/Submodules/Sprite/Sprite.pack", \
                "Builder/Assets/Code/Compressed/Submodules.Sprite.pack.ar"
                endmodule

                endif ; ~_CODE_SUBMODULES_SPRITE_PACK_

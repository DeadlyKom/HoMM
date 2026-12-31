
                ifndef _CODE_PAGE_1_PACK_
                define _CODE_PAGE_1_PACK_

                ; - компиляция модуля

                MMU 3, Page.Page1
                ORG Adr.Code.Page1
                module Page1

                display "'Page 1':\t\t\t\t\t\t-------------------- [ ", /D, Size, "/", /D, Size.Code.Page1, " byte(s) / free ", /D, Size.Code.Page1 - Size, "]\t[", /D, Page.Page1, "]\t ------------------------"
Begin:          EQU $

                include "Source/Minimap/Include.inc"
                include "Source/Buffers/Include.inc"
                include "Source/Character/Path/Request.asm"
Size:           EQU $-Begin                                                     ; размер кода

                ; проверка размера кода страницы 1
                assert Size <= Size.Code.Page1, "Page 1 code exceeds allocated space"

                COMPRESSED_ASSET \
                "Builder/Assets/Code/Original/Pages/Page1.pack", \
                "Builder/Assets/Code/Compressed/Page1.pack.ar"
                endmodule

                endif ; ~ _CODE_PAGE_1_PACK_

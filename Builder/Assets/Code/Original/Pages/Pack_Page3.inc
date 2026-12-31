
                ifndef _CODE_PAGE_3_PACK_
                define _CODE_PAGE_3_PACK_

                ; - компиляция модуля

                MMU 3, Page.Page3
                ORG Adr.Code.Page3
                module Page3

                display "'Page 3':\t\t\t\t\t\t-------------------- [ ", /D, Size, "/", /D, Size.Code.Page3, " byte(s) / free ", /D, Size.Code.Page3 - Size, "]\t[", /D, Page.Page3, "]\t ------------------------"
Begin:          EQU $

                ; font
                include "Source/Font/Include.inc"

                ; draw font
                include "Source/Draw/Font/Include.inc"
Size:           EQU $-Begin                                                     ; размер кода

                ; проверка размера кода страницы 3
                assert Size <= Size.Code.Page3, "Page 3 code exceeds allocated space"

                COMPRESSED_ASSET \
                "Builder/Assets/Code/Original/Pages/Page3.pack", \
                "Builder/Assets/Code/Compressed/Page3.pack.ar"
                endmodule

                endif ; ~ _CODE_PAGE_3_PACK_

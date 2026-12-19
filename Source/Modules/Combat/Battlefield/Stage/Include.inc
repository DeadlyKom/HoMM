
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_INCLUDE_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_INCLUDE_

                module SharedCode
                DISP Adr.Battlefield

                display "Shared code 'Battlefield':\t\t\t\t-------------------- [ ", /D, Size, "/", /D, Size.SharedPoint, " byte(s) / free ", /D, Size.SharedPoint - Size, "]\t[", /D, Page.Battlefield, "]\t ------------------------"

                module Stage
                include "DrawTrim.asm"
                include "DrawHexGrid.asm"
                include "BuildTilemap.asm"
                include "DrawHexagons.asm"
                include "PrepareScreen.asm"
                include "SaveBackground.asm"
                include "Source/Draw/HEX/Battlefield/Trim/Include.inc"
                endmodule
Size            EQU $-Adr.Battlefield

                ; проверка размещения общего кода
                if Size > Size.SharedPoint
                error "available size exceeded"
                endif

                ENT
                endmodule

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_INCLUDE_

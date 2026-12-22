
                ifndef _MODULE_COMBAT_SHARED_SCREEN_INCLUDE_
                define _MODULE_COMBAT_SHARED_SCREEN_INCLUDE_

                module SharedScreen
                DISP Adr.SharedScreen
                display "'Combat' code block 'shared screen':\t\t\t-------------------- [ ", /D, Size, "/", /D, Size.SharedScreen, " byte(s) / free ", /D, Size.SharedScreen - Size, "]\t[7]\t ------------------------"

                include "Screen/Include.inc"
Size            EQU $-Adr.SharedScreen
                ENT
                endmodule

                endif ; ~_MODULE_COMBAT_SHARED_SCREEN_INCLUDE_

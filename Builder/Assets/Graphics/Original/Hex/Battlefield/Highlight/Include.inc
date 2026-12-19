
                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_HIGHLIGHT_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_HIGHLIGHT_INCLUDE_

                module Highlight                                                ; подсветка гексагонов "поля боя"
                ORG #0000
Begin           EQU $
                include "Pack.inc"
Size            EQU $-Begin
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Hex/Battlefield/Highlight/Pack.pack", \
                "Builder/Assets/Graphics/Compressed/Hex/Battlefield.Highlight.pack.ar"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_HIGHLIGHT_INCLUDE_

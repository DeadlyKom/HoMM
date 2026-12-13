
                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_MOUNTAINS_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_MOUNTAINS_INCLUDE_

                module Mountains                                                ; горы
                ORG #0000
Begin           EQU $
                include "Pack.inc"
Size            EQU $-Begin
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Hex/Battlefield/Mountains/Pack.pack", \
                "Builder/Assets/Graphics/Compressed/Hex/Battlefield.Mountains.pack.ar"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_MOUNTAINS_INCLUDE_


                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_GRASSLANDS_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_GRASSLANDS_INCLUDE_

                module Grasslands                                               ; луга
                ORG #0000
Begin           EQU $
                include "Pack.inc"
Size            EQU $-Begin
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Hex/Battlefield/Grasslands/Pack.pack", \
                "Builder/Assets/Graphics/Compressed/Hex/Battlefield.Grasslands.pack.ar"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_GRASSLANDS_INCLUDE_


                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_FORESTS_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_FORESTS_INCLUDE_

                module Forests                                                  ; леса
                ORG #0000
Begin           EQU $
                include "Pack.inc"
Size            EQU $-Begin
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Hex/Battlefield/Forests/Pack.pack", \
                "Builder/Assets/Graphics/Compressed/Hex/Battlefield.Forests.pack.ar"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_FORESTS_INCLUDE_


                ifndef _GRAPHICS_HEXAGON_FOG_EXPLORED_INCLUDE_
                define _GRAPHICS_HEXAGON_FOG_EXPLORED_INCLUDE_

                module Explored                                                 ; граница тумана и рассеивание
                ORG #0000
                include "CreateSprites.inc"

                ORG #0000
Begin           EQU $
                include "Pack.inc"
Size            EQU $-Begin
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Hex/World/Fog/Explored/Pack.pack", \
                "Builder/Assets/Graphics/Compressed/Hex/World.Fog.Explored.pack.ar"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_FOG_EXPLORED_INCLUDE_

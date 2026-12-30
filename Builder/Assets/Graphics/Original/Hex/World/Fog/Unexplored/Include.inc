
                ifndef _GRAPHICS_HEXAGON_FOG_UNEXPLORED_INCLUDE_
                define _GRAPHICS_HEXAGON_FOG_UNEXPLORED_INCLUDE_

                module Unexplored                                               ; неисследованные гексагоны с блёстками
                ORG #0000
                include "CreateSprites.inc"

                ORG #0000
Begin           EQU $
                include "Pack.inc"
Size            EQU $-Begin
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Hex/World/Fog/Unexplored/Pack.pack", \
                "Builder/Assets/Graphics/Compressed/Hex/World.Fog.Unexplored.pack.ar"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_FOG_UNEXPLORED_INCLUDE_

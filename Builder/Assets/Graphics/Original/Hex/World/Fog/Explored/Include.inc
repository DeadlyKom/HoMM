
                ifndef _GRAPHICS_HEXAGON_FOG_EXPLORED_INCLUDE_
                define _GRAPHICS_HEXAGON_FOG_EXPLORED_INCLUDE_

                module Explored                                                 ; граница тумана и рассеивание
                ORG #0000
Begin           EQU $
                include "CreateSprites.inc"
Size            EQU $-Begin
                include "Pack.inc"
                endmodule

                endif ; ~ _GRAPHICS_HEXAGON_FOG_EXPLORED_INCLUDE_

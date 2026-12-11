
                ifndef _GRAPHICS_SCREEN_BATTLEFIELD_GRASSLANDS_PACK_
                define _GRAPHICS_SCREEN_BATTLEFIELD_GRASSLANDS_PACK_

                module Grasslands                                               ; обрамление "поля боя" для луга
                ORG #0000
Begin           EQU $
                incbin "Tools/Convert/New/Saved/Export/Screen/Battlefield/Grasslands.scr"
Size            EQU $-Begin
                assert Size == SCR_PIXEL_SIZE + SCR_ATTR_SIZE
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Screen/Battlefield/Grasslands.pack", \
                "Builder/Assets/Graphics/Compressed/Battlefield/Trim.Grasslands.pack.ar"

                endmodule

                endif ; ~ _GRAPHICS_SCREEN_BATTLEFIELD_GRASSLANDS_PACK_

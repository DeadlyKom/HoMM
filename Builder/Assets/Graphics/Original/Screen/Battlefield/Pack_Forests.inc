
                ifndef _GRAPHICS_SCREEN_BATTLEFIELD_FORESTS_PACK_
                define _GRAPHICS_SCREEN_BATTLEFIELD_FORESTS_PACK_

                module Forests                                                  ; обрамление "поля боя" для леса
                ORG #0000
Begin           EQU $
                incbin "Tools/Convert/New/Saved/Export/Screen/Battlefield/Forests.scr"
Size            EQU $-Begin
                assert Size == SCR_PIXEL_SIZE + SCR_ATTR_SIZE
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Screen/Battlefield/Forests.pack", \
                "Builder/Assets/Graphics/Compressed/Battlefield/Trim.Forests.pack.ar"

                endmodule

                endif ; ~ _GRAPHICS_SCREEN_BATTLEFIELD_FORESTS_PACK_

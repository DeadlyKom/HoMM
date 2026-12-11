
                ifndef _GRAPHICS_SCREEN_BATTLEFIELD_MOUNTAINS_PACK_
                define _GRAPHICS_SCREEN_BATTLEFIELD_MOUNTAINS_PACK_

                module Mountains                                                ; обрамление "поля боя" для гор
                ORG #0000
Begin           EQU $
                incbin "Tools/Convert/New/Saved/Export/Screen/Battlefield/Mountains.scr"
Size            EQU $-Begin
                assert Size == SCR_PIXEL_SIZE + SCR_ATTR_SIZE
                COMPRESSED_ASSET \
                "Builder/Assets/Graphics/Original/Screen/Battlefield/Mountains.pack", \
                "Builder/Assets/Graphics/Compressed/Battlefield/Trim.Mountains.pack.ar"

                endmodule

                endif ; ~ _GRAPHICS_SCREEN_BATTLEFIELD_MOUNTAINS_PACK_

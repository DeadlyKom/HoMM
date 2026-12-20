
                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_CURSOR_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_CURSOR_INCLUDE_

HEX_CURSOR_VER  defl 0

Cursor:         ; описатель спрайта курсора
                if HEX_CURSOR_VER = 0
                SPRITE 24, 22,  0,  0, OR_XOR, 0, Sprite.Cursor
                elseif HEX_CURSOR_VER = 1
                SPRITE 26, 24,  0,  0, OR_XOR, 0, Sprite.Cursor_
                endif

Sprite:         ; данные спрайта курсора
                if HEX_CURSOR_VER = 0
.Cursor         incbin "hex_cursor.bin"
                elseif HEX_CURSOR_VER = 1
.Cursor_        incbin "hex_cursor_.bin"
                endif

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_CURSOR_INCLUDE_


                ifndef _GRAPHICS_HEXAGON_BATTLEFIELD_CURSOR_INCLUDE_
                define _GRAPHICS_HEXAGON_BATTLEFIELD_CURSOR_INCLUDE_
HEX_CURSOR_VER  defl 1
Hexagon.Cursor: ; описатель спрайта курсора
                if HEX_CURSOR_VER = 0
.Width          EQU 24                                                          ; ширина спрайта курсора в пикселях
.SOx            EQU 0                                                           ; смещение спрайта курсора по горизонтали
                SPRITE Hexagon.Cursor.Width, 22, Hexagon.Cursor.SOx,  0, OR_XOR, 0, Sprite.Cursor
                elseif HEX_CURSOR_VER = 1
.Width          EQU 26                                                          ; ширина спрайта курсора в пикселях
.SOx            EQU -1                                                          ; смещение спрайта курсора по горизонтали
                SPRITE Hexagon.Cursor.Width, 24, Hexagon.Cursor.SOx, -1, OR_XOR, 0, Sprite.Cursor_
                endif

Sprite:         ; данные спрайта курсора
                if HEX_CURSOR_VER = 0
.Cursor         incbin "hex_cursor.bin"
                elseif HEX_CURSOR_VER = 1
.Cursor_        incbin "hex_cursor_.bin"
                endif

                endif ; ~ _GRAPHICS_HEXAGON_BATTLEFIELD_CURSOR_INCLUDE_

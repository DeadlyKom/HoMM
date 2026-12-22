
                ifndef _CONST_COMBAT_RENDER_BUFFER_
                define _CONST_COMBAT_RENDER_BUFFER_

                module Combat
                module Size
ScreenBlock     EQU COMBAT_SCR_BLOCK_MAP_SIZE                                   ; размер карты обновления экранных блоков "сражения"
                endmodule

                module Adr
ScreenBlock     EQU Adr.RenderBuffer + Size.RenderBuffer \
                    - Combat.Size.ScreenBlock                                   ; адрес карты обновления экранных блоков в конце RenderBuffer
                endmodule
                endmodule

                endif ; ~_CONST_COMBAT_RENDER_BUFFER_

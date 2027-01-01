
                ifndef _MODULE_WORLD_SPRITE_INCLUDE_
                define _MODULE_WORLD_SPRITE_INCLUDE_

                module Sprite
Loader          EQU Submodules.Sprite.CodeEnd                                   ; адрес загрузчика мира за блоком регистрации спрайтов
                DISP Loader

                display "'World' sprite:\t\t\t\t\t-------------------- [ ", /D, Submodules.Sprite.CodeSize + Size, "/", /D, Size.CodeToScr, " byte(s) / free ", /D, Size.CodeToScr - Submodules.Sprite.CodeSize - Size, "]\t[5]\t ------------------------"

                include "UI.asm"
                include "Load.asm"
                include "Cursor.asm"
                include "Character.asm"
Size            EQU $-Loader                                                    ; размер загрузчика спрайтов мира

                ENT
                ; проверка суммарного размера кода регистрации и загрузчика мира
                assert Submodules.Sprite.CodeSize + Size <= Size.CodeToScr, "world sprite loader exceeds temporary code buffer"
                endmodule

                endif ; ~_MODULE_WORLD_SPRITE_INCLUDE_

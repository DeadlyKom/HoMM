
                ifndef _SUBMODULES_SPRITE_INCLUDE_
                define _SUBMODULES_SPRITE_INCLUDE_

                include "Kernel/Bind.inc"                                       ; (0)
                include "Launch.asm"
                include "Release.asm"
                include "Launch/Include.inc"

                ; процедуры регистрации работают при включённой странице графического ресурса
Code            EQU $                                                           ; адрес процедур регистрации спрайтов в сабмодуле
                DISP Adr.CodeToScr
                include "Source/Sprite/Include.inc"
CodeEnd         EQU $                                                           ; адрес за блоком процедур в Adr.CodeToScr
CodeSize        EQU CodeEnd - Adr.CodeToScr                                     ; размер блока процедур регистрации спрайтов
                ENT

                endif ; ~_SUBMODULES_SPRITE_INCLUDE_

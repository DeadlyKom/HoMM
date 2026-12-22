
                ifndef _MODULE_COMBAT_INCLUDE_
                define _MODULE_COMBAT_INCLUDE_

                include "Memory/Size.inc"                                       ; размеры дополнительной памяти модуля
                include "Kernel/Bind.inc"                                       ; (0)
                include "Launch.asm"
                include "UI/Include.inc"
                include "RestoreState.asm"
                include "Input/Include.inc"
                include "States/Include.inc"                                    ; состояния
                include "Launch/Include.inc"
                include "Graphics/Include.inc"
                include "Utilities/Include.inc"
                include "Battlefield/Include.inc"

                ; блок кода, копируемый при развёртывании модуля
Adr.Deploy      include "Source/Combat/Include.inc"
Size.Deploy     EQU $-Adr.Deploy

                ; блок кода, копируемый в буфер сразу за статическим фоном "поля боя"
Adr.Background  include "Battlefield/Stage/Background.inc"
Size.Background EQU $-Adr.Background

                ; расчёт количества блоков по 256 байт для снимка экрана и кода восстановления
                DIV_ROUND_UP ScreenSize + Size.Background, #0100, Size.Background.Blocks

                ; блок кода, копируемый в страницу теневого экрана
Adr.ScreenCode  include "SharedScreen/Include.inc"
Size.ScreenCode EQU $-Adr.ScreenCode

                endif ; ~_MODULE_COMBAT_INCLUDE_


                ifndef _MODULE_SESSION_INCLUDE_
                define _MODULE_SESSION_INCLUDE_

                include "Memory/Size.inc"                                       ; размеры дополнительной памяти модуля
                include "Kernel/Bind.inc"                                       ; (0)
                include "Launch.asm"
                include "Kernel/Include.inc"
                include "Utilities/Include.inc"
                include "Map/HextileShading.inc"
                include "Map/HextileShadingTable.inc"
                
                ; блок кода, копируемый при развёртывания модуля
Adr.Deploy      include "Session.inc"
Size.Deploy     EQU $-Adr.Deploy

                endif ; ~_MODULE_SESSION_INCLUDE_

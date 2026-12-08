
                ifndef _MODULE_COMBAT_BATTLEFIELD_INCLUDE_
                define _MODULE_COMBAT_BATTLEFIELD_INCLUDE_

                module Battlefield
                include "Launch.asm"

                ; блок кода, копируемый при построении "поля боя"
Adr.Deploy      include "Stage/Include.inc"
Size.Deploy     EQU $-Adr.Deploy

                endmodule

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_INCLUDE_

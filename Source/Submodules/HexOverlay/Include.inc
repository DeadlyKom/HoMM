
                ifndef _SUBMODULES_HEX_OVERLAY_INCLUDE_
                define _SUBMODULES_HEX_OVERLAY_INCLUDE_

                include "Kernel/Bind.inc"                                       ; (0)
                include "Launch.asm"
                include "Release.asm"
                include "Launch/Include.inc"
                include "Graphics/Include.inc"
                include "Source/TableGeneration/TG_HexOverlayTable.asm"
                include "Source/Draw/HEX/Battlefield/Overlay/Include.inc"
                include "Builder/Assets/Graphics/Original/Hex/Battlefield/Highlight/Include.inc"

                endif ; ~_SUBMODULES_HEX_OVERLAY_INCLUDE_

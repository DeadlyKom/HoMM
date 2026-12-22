
                ifndef _COMBAT_RENDER_INCLUDE_
                define _COMBAT_RENDER_INCLUDE_

                module Render
                include "Draw.asm"
                include "Swap.asm"
                include "Pipeline.asm"
                include "MemcpyScreenBlocks.asm"

                ifdef _DEBUG
                include "DebugInfo.asm"
                endif

                endmodule

                endif ; ~_COMBAT_RENDER_INCLUDE_

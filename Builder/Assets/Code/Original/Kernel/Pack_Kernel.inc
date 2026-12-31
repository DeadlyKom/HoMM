
                ifndef _CODE_KERNEL_PACK_
                define _CODE_KERNEL_PACK_

                ; - компиляция модуля

                MMU 2, Page.Kernel
                ORG Bootloader.KernelMinimal.End                                ; начальный адрес кернеля меняется в разных этапах компиляции
                                                                                ; указан адрес следующий за минимальныйм кернелем
                module Kernel

                display "'Kernel':\t\t\t\t\t\t-------------------- [ ", /D, Size, "/", /D, Size + BufferSize/*размер кода и буферов*/, " byte(s) / free ", /D, #4000 - ($ - #8000 + Size + BufferSize), "]\t[", /D, Page.Kernel, "]\t ------------------------"
Begin:          EQU $

                ; functions
                include "Source/Functions/Include.inc"
                
                ; modules
                include "Source/Modules/Include.inc"

                ; submodules
                include "Source/Submodules/Include.inc"

                ; memory
                include "Source/Memory/MemcpyPages.asm"
                include "Source/Memory/MemcpySprite.asm"

                ; math
                include "Source/Math/Curve.asm"
                include "Source/Math/Sqrt/Sqrt.asm"
                include "Source/Math/RNG/Rand8.asm"
                include "Source/Math/Div/Div8x8.asm"
                include "Source/Math/Mul/16x8_16.asm"
                include "Source/Math/Mul/16x8_24.asm"
                include "Source/Math/Lerp/Lerp8.asm"
                include "Source/Math/Lerp/Lerp16.asm"
                include "Source/Math/Easing/EaseOut.asm"
                include "Source/Math/Hash/Function.asm"
                include "Source/Math/Div/Div16x8_16.asm"
                include "Source/Math/NormalizeVector.asm"
                include "Source/Math/NormalizeScalar.asm"
                include "Source/Math/Div/Div16x16_16.asm"
                include "Source/Math/Rotate/Left_x32.asm"
                include "Source/Math/Rotate/Right_x32.asm"
                include "Source/Math/Sqrt/DistSquared.asm"

                ; utilities
                include "Source/Utilities/String/Include.inc"
                include "Source/Utilities/BinaryToDecimal.asm"
                include "Source/Draw/Utilities/SpriteBound.asm"
                include "Source/Draw/Utilities/TransformPositionObjectToScreen.asm"
                include "Source/Draw/Utilities/ConvertMapPositionToSpriteFormat.asm"

                ; input
                include "Source/Input/Include.inc"

                ; draw world
                include "Source/Draw/Sprite/Include.inc"
                include "Source/Draw/Boundary/Include.inc"
                include "Source/Draw/HEX/World/Include.inc"

                ; курсор
                include "Source/Cursor/Draw.asm"
                include "Source/Cursor/Include.inc"

                ; работа с информацией о спрайтов в буфере Adr.SpriteInfoBuffer
                include "Source/Sprite/Include.inc"

                ; предметы
                include "Source/Item/Include.inc"

                ; UI
                include "Source/UI/Include.inc"
                
                ; event
                include "Source/Event/Include.inc"

                ; time
                include "Source/WorldTime/Include.inc"

                ifdef SHOW_FPS | _DEBUG
                include "Source/Utilities/Debug/Console.asm"
                include "Source/Utilities/Debug/FPS_Counter.asm"
                endif
Size:           EQU $-Begin                                                     ; размер кода

                ; проверка размещения кернела до начала дополнительного буфера
                assert Begin + Size <= Adr.ExtraBuffer, "Kernel overlaps ExtraBuffer"

                display " - Sprite info buffer:\t\t\t\t", /A, Adr.SpriteInfoBuffer, "\t= busy [ ", /D, Size.SpriteInfoBuffer, " byte(s)  ]"
                display " - Extra buffer:\t\t\t\t\t", /A, Adr.ExtraBuffer, "\t= busy [ ", /D, Size.ExtraBuffer, " byte(s)  ]"
                display " - Sort buffer:\t\t\t\t\t", /A, Adr.SortBuffer, "\t= busy [ ", /D, Size.SortBuffer, " byte(s)  ]"
                display " - Shared buffer:\t\t\t\t\t", /A, Adr.SharedBuffer, "\t= busy [ ", /D, Size.SharedBuffer, " byte(s)  ]"
                display " - Render buffer:\t\t\t\t\t", /A, Adr.RenderBuffer, "\t= busy [ ", /D, Size.RenderBuffer, " byte(s)  ]"
                display " - Tilemap buffer:\t\t\t\t\t", /A, Adr.TilemapBuffer, "\t= busy [ ", /D, Size.TilemapBuffer, " byte(s)  ]"
BufferSize:     EQU Size.SpriteInfoBuffer + Size.ExtraBuffer + Size.SortBuffer +  Size.SharedBuffer + Size.RenderBuffer + Size.TilemapBuffer
                COMPRESSED_ASSET \
                "Builder/Assets/Code/Original/Kernel/Kernel.pack", \
                "Builder/Assets/Code/Compressed/Kernel.pack.ar"
                endmodule

                endif ; ~ _CODE_KERNEL_PACK_

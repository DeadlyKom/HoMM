
                ifndef _MACRO_REGISTER_
                define _MACRO_REGISTER_
SET_REGISTER    macro DstRegPair?, SrcRegPair?
                LD A, LOW SrcRegPair?
                LD LOW DstRegPair?, A
                LD A, HIGH SrcRegPair?
                LD HIGH DstRegPair?, A
                endm

SWAP_IX_IY      macro
                PUSH IX
                EX (SP), IY
                POP IX
                endm

                endif ; ~_MACRO_REGISTER_

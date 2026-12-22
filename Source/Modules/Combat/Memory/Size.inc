                ifndef _MODULE_COMBAT_MEMORY_SIZE_
                define _MODULE_COMBAT_MEMORY_SIZE_
; -----------------------------------------
; размеры дополнительной памяти модуля "сражения" в байтах
; -----------------------------------------
                module Size
ColumnMasks     EQU #0200                                                       ; размер таблицы масок столбцов, 256 масок по два байта
Work            EQU ColumnMasks                                                 ; общий объём дополнительной памяти модуля
                endmodule

                endif ; ~_MODULE_COMBAT_MEMORY_SIZE_

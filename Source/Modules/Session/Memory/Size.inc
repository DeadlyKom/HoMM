                ifndef _MODULE_SESSION_MEMORY_SIZE_
                define _MODULE_SESSION_MEMORY_SIZE_
; -----------------------------------------
; размеры дополнительной памяти модуля "сессии" в байтах
; -----------------------------------------
                module Size
BaseGraphics    EQU #0100                                                       ; размер буфера базовых графических пакетов
Work            EQU BaseGraphics                                                ; общий объём дополнительной памяти модуля
                endmodule

                endif ; ~_MODULE_SESSION_MEMORY_SIZE_

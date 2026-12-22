
                ifndef _MODULE_SESSION_MAP_DATA_BLOCK_HEXTILE_
                define _MODULE_SESSION_MAP_DATA_BLOCK_HEXTILE_
; -----------------------------------------
; обработка блока Hextile
; In:
;   DE - указывает на адрес блока данных
;   BC - длина блока
; Out:
; Corrupt:
; Note:
; -----------------------------------------
Hextile:        EX DE, HL                                                       ; меняем местами
                ; -----------------------------------------
                ; копирование данных между страницами
                ; In:
                ;   A HL - адрес исходника  (аккумулятор страница)
                ;   A'DE - адрес назначения (аккумулятор страница)
                ;   BC   - длина блока
                ; Out:
                ; Corrupt:
                ; Note:
                ; -----------------------------------------
                LD A, Page.Hextile
                LD DE, Adr.Hextile
                EX AF, AF'
                GET_PAGE_LOADED_MAP                                             ; получить номер страницы загруженной карты
                CALL Memcpy.BetweenPages
                MEMSET_BYTE Adr.HextileBorder, 0, Size.HextileBorder            ; обнуление бордюрного буфера индексов гексагонов
                CALL Minimap.GenMap                                             ; генерация карты для миникарты

                JP_SET_PAGE_LOADED_MAP                                          ; установка страницы загруженной карты

                display " - Parsing FMapDataBlockInfo for 'hextile':\t\t", /A, Hextile, "\t= busy [ ", /D, $-Hextile, " byte(s)  ]"

                endif ; ~_MODULE_SESSION_MAP_DATA_BLOCK_HEXTILE_

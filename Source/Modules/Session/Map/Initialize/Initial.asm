
                ifndef _MODULE_SESSION_MAP_INITIALIZE_
                define _MODULE_SESSION_MAP_INITIALIZE_
; -----------------------------------------
; первичная инициализация карты после загрузки
; In:
; Out:
; Corrupt:
; Note:
; -----------------------------------------
Initial:        PUSH HL
                CALL Sprite.Initialize

                SET_PAGE_OBJECT                                                 ; включить страницу работы с объектами
                CALL ChunkArray.Initialize                                      ; первичная инициализация массива чанков

                SET_PAGE_MAP                                                    ; включить страницу работы с картой
                CALL Tables.TG_MapAdr                                           ; генерация адресов карты/методанных
                CALL Tables.TG_FogBypass                                        ; формирование смещений соседей по ширине загруженной карты

                ; выбор начального значения для сдвига кадров тумана на карте
                LD A, R
                LD (Page1.Buffer.RenderBuffer.FogSeed), A

                ; очистка структуры управления популяцией ИИ (FAIDirector)
                LD HL, Session.SharedCode.Director.AIDirector
                LD DE, Session.SharedCode.Director.AIDirector + 1
                LD BC, FAIDirector - 1
                LD (HL), #00
                LDIR

                ; -----------------------------------------
                ; копирование данных между страницами
                ; In:
                ;   A HL - адрес исходника  (аккумулятор страница)
                ;   A'DE - адрес назначения (аккумулятор страница)
                ;   BC   - длина блока
                ; -----------------------------------------
                LD A, Page.Hextile
                LD DE, Adr.HexShadingTable
                EX AF, AF'
                GET_PAGE_LOADED_MAP                                             ; получить номер страницы загруженной карты
                LD HL, Session.HexShadingTable
                LD BC, Session.HexShadingTable.Size
                CALL Memcpy.BetweenPages

                ; -----------------------------------------
                ; копирование данных между страницами
                ; In:
                ;   A HL - адрес исходника  (аккумулятор страница)
                ;   A'DE - адрес назначения (аккумулятор страница)
                ;   BC   - длина блока
                ; -----------------------------------------
                LD A, Page.Hextile
                LD DE, Adr.HexShading
                EX AF, AF'
                GET_PAGE_LOADED_MAP                                             ; получить номер страницы загруженной карты
                LD HL, Session.HexShading
                LD BC, Session.HexShading.Size
                CALL Memcpy.BetweenPages

                POP HL
                JP_SET_PAGE_LOADED_MAP                                          ; установка страницы загруженной карты

                display " - Initial initialization of the map after loading:\t", /A, Initial, "\t= busy [ ", /D, $-Initial, " byte(s)  ]"

                endif ; ~_MODULE_SESSION_INITIALIZE_OBJECTS_

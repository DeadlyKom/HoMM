
                ifndef _ASSETS_MANAGER_INITIALIZE_
                define _ASSETS_MANAGER_INITIALIZE_

                module AssetsManager
; -----------------------------------------
; инициализация ресурс менеджера
; In:
; Out:
; Corrupt:
; Note:
;   - код для встраивания (не вызова)
; -----------------------------------------
Initialize:     ; загрузка данных с диска о ресурсах
                LD HL, Adr.ExtraBuffer                                          ; адреса загрузки (размер займёт два буфера ExtraBuffer и SortBuffer)
                LD DE, (TRDOS.CUR_SEC)                                          ; позиция головки дисковода из системной переменн
                LD BC, (Assets.Sector << 8) | TRDOS.RD_SECTORS                  ; регистр B содержит кол-во секторов
                                                                                ; регистр С — номер подпрограммы #05 (чтение секторов)
                CALL TRDOS.EXE_CMD                                              ; переход в TR-DOS

                ; очистка массива ресурсов
                LD HL, Adr.AssetsTable
                LD DE, Adr.AssetsTable + 1
                LD BC, Size.AssetsTable - 1
                LD (HL), ASSETS_EMPTY_ELEMENT
                LDIR

                LD IX, Adr.AssetsTable
                LD HL, Adr.ExtraBuffer
                LD DE, (TRDOS.CUR_SEC)                                          ; позиция головки дисковода из системной переменн
                                                                                ; E - номер сектора, D - номер трека
                ; приведение к линейному адресу в секторах
                LD A, D
                RLCA
                RLCA
                RLCA
                RLCA
                LD D, A
                XOR E
                AND #F0
                XOR E
                LD E, A
                LD A, #0F
                AND D
                LD D, A
                PUSH DE

                LD B, Assets.Num

.Loop           ; сброс адреса расположения ресурса
                LD A, ASSETS_EMPTY_ELEMENT
                LD (IX + FAssets.Address.Page), A
                LD (IX + FAssets.Address.Adr.Low), A
                LD (IX + FAssets.Address.Adr.High), A

                ; чтение количества секторов и флага архивности (ASSETS_ARCHIVE)
                LD C, (HL)  ; %sssssssa                                         ; s - количество секторов
                INC HL

                ; чтение младшей части размера ресурса и флага резервирования памяти (ASSETS_MEMORY_RESERVE)
                LD A, (HL)  ; %bbbbbb0m                                         ; b - младшие биты размера ресурса в байтах
                INC HL

                ; перенос флага резервирования памяти в старший бит количества секторов
                ; перенос флага архивности в младший бит флагов ресурса
                RRCA        ; %mbbbbbb0 : m                                     ; m - флаг, резервирование памяти (ASSETS_MEMORY_RESERVE)
                RR C        ; %msssssss : a                                     ; a - флаг, архивность ресурса (ASSETS_ARCHIVE)
                RLA         ; %bbbbbb0a : m

                ; сохранение размера ресурса и флагов
                LD (IX + FAssets.Location.Size), C
                LD (IX + FAssets.Flags), A
                LD A, (HL)
                INC HL
                LD (IX + FAssets.Size), A

                ; сохранение физического расположения ресурса на диске
                EX (SP), HL
                LD (IX + FAssets.Location.Sector), HL

                ; расчёт положения следующего ресурса без учёта флага резервирования памяти
                LD A, C
                AND ASSETS_SECTORS_MASK
                ADD A, L
                LD L, A
                ADC A, H
                SUB L
                LD H, A

                EX (SP), HL
                
                ; следующий элемент
                LD DE, FAssets
                ADD IX, DE

                DJNZ .Loop
                POP AF                                                          ; освобожение 2х байт на вершине стека

                display " - Assets manager initialize:\t\t\t\t\t\t= busy [ ", /D, $-Initialize, " byte(s) ]"
                endmodule

                endif ; ~ _ASSETS_MANAGER_INITIALIZE_

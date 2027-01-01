
                ifndef _BUFFERS_UPDATE_HEXTILE_
                define _BUFFERS_UPDATE_HEXTILE_
; -----------------------------------------
; обновление Render-буфера указанного гексогонального тайла
; In:
;   DE - адрес обновляемого гексогонального тайла
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
Hextile:        PUSH DE
                LD A, E
                EXX
                ; -----------------------------------------
                ; определение адреса Render-буфера по индексу гексагона
                ; In:
                ;   A - индекс в рендер буфере (0-39)
                ; Out:
                ;   B - -1/0 чётность, нечётность строки
                ;   C - ширина (оставшиеся/целая) гексагона
                ;   A - найденый индекс/смещение в рендер буфере обрабатываемого гексагона +80
                ; Corrupt:
                ;   IX, D, BC, AF, AF'
                ; Note:
                ;   ℹ️ код расположен в странице 1
                ; -----------------------------------------
                CALL BufferUtilities.GetRender                                  ; обновление адреса Render-буфера по индексу гексагона
                POP HL
                EXX
                RET C
                
                EXX
                LD D, H
                LD E, L
                LD L, A
                PUSH BC

.CalcOffset     ; расчёт смещения верёд/назад
                LD A, B
                NEG
                ADD A, TILEMAP_WIDTH_DATA
                LD C, A     ; назад
                LD A, B
                ADD A, TILEMAP_WIDTH_DATA
                LD B, A     ; вперёд

.SetFlagUpdate  ; вперёд
                LD A, E
                ADD A, B
                LD B, E
                CP TILEMAP_DATA_SIZE
                EX DE, HL
                JR NC, .Back1

                LD L, A
                SET RENDER_FLAG_HEX_UPDATE_BIT, (HL)
                INC A
                CP TILEMAP_DATA_SIZE
                JR NC, .Back1

                LD L, A
                SET RENDER_FLAG_HEX_UPDATE_BIT, (HL)
.Back1          EX DE, HL

                ; назад
                LD A, B
                SUB C
                LD E, A
                EX DE, HL
                JP M, .Back2

                SET RENDER_FLAG_HEX_UPDATE_BIT, (HL)
.Back2          INC L
                JP M, .Back3

                SET RENDER_FLAG_HEX_UPDATE_BIT, (HL)
.Back3          EX DE, HL

                POP BC
                LD B, C
.Loop           LD (HL), #01    ; текущий тайл

                ; тайл ниже
                LD A, L
                ADD A, SCR_WORLD_SIZE_X
                JR C, .L1
                LD E, A
                EX DE, HL
                SET 0, (HL)
                ; SET RENDER_FLAG_COLUMN_HALF_BIT, (HL)                           ; ToDo: установка флага обновления половины гексагона
                                                                                ; если под текущим гексагоном тоже обновляется, то данный включенный флаг
                                                                                ; блокирует обновление нижнего.
                                                                                ; необходимо удостовериться что нижний тайл не убновляется перед тем как ставить,
                                                                                ; иначе нужно его сбрасывать!
                EX DE, HL
.L1
                ; тайл выше
                LD A, L
                SUB SCR_WORLD_SIZE_X
                CP RENDER_BUFFER_HEIGHT
                JR C, .L3
                LD E, A
                EX DE, HL
                SET 0, (HL)
                ; RES RENDER_FLAG_COLUMN_HALF_BIT, (HL)
                EX DE, HL
.L3
                INC L
                DJNZ .Loop
                EXX

                OR A
                RET

                display " - Update hextile:\t\t\t\t\t", /A, Hextile, "\t= busy [ ", /D, $-Hextile, " byte(s)  ]"

                endif ; ~_BUFFERS_UPDATE_HEXTILE_

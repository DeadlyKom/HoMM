
                ifndef _BUFFERS_UPDATE_SPRITE_BOUND_
                define _BUFFERS_UPDATE_SPRITE_BOUND_
; -----------------------------------------
; обновление Render-буфера указанного bound спрайта (обёртка)
; In:
;   DE' - позиция спрайта в пикселях (D - y, E - x)
;   BC' - размер bound спрайта в пикселях (B - y, C - x)
; Out:
; Corrupt:
;   все регистры
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
SpriteBound.Wrap:
                EXX
; -----------------------------------------
; обновление Render-буфера указанного bound спрайта
; In:
;   DE - позиция спрайта в пикселях (D - y, E - x)
;   BC - размер bound спрайта в пикселях (B - y, C - x)
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
SpriteBound:    ; проверка наличия bound спрайта
                LD A, C
                OR A
                RET Z                                                           ; выход, если высота bound спрайта нулевая
                OR B
                RET Z                                                           ; выход, если ширина bound спрайта нулевая
                ; -----------------------------------------
                ; представление дисплейного списка
                ; +0 - первая рисуемая колонка первого гексагона (0-5)
                ; +1 - индекс/смещение в рендер буфере обрабатываемого гексагона
                ; +2 - индекс/смещение в рендер буфере обрабатываемого гексагона +80
                ; +3 - номер строки по вертикали в пикселях
                ; +4 - количество пропускаемых знакомест (спрайт находится ниже экрана)
                ; -----------------------------------------
                ;
                PUSH DE
                PUSH BC
                CALL .UpdateRow
                POP BC
                POP DE
                RET C                                                           ; выход, если не получается обнаружить bound спрайта
                JR Z, .LastHex                                                  ; переход, если спрайт на границе гексагона, необходимо
                                                                                ; обновить нижний гексагон

                ; выравнивание позиции спрайта по следующей границе гексагона
                ADD A, D        ; позиция спрайта в пикселях по оси Y
                ADD A, HEXTILE_BASE_SIZE_Y << 3
                LD D, A

                PUSH DE
                PUSH BC
                CALL .UpdateRow
                POP BC
                POP DE
                RET C                                                           ; выход, если не получается обнаружить bound спрайта

.LastHex        ; переход на следующюю позицию гексагона
                LD A, D         ; позиция спрайта в пикселях по оси Y
                ADD A, HEXTILE_BASE_SIZE_Y << 3
                LD D, A

.UpdateRow      ; округление до знакоместа
                LD A, C                                                         ; ширины спрайта в пикселях
                LD C, #00
                SRL A
                ADC A, C
                RRA
                ADC A, C
                RRA
                ADC A, C
                LD C, A

                ; округление до знакоместа
                ; корректировка позиции относительно левого края игрового мира
                LD A, E
                SUB SCR_WORLD_POS_X << 3
                LD E, A
                AND %00000111
                JR Z, $+3
                INC C
                SRL E
                SRL E
                SRL E

                LD IX, (GameState.DisplayList)
                LD A, (GameState.DisplayListLen)
                LD B, A
.Loop           ; следующий элемент списка отображения
                LD A, IXL
                ADD A, -FDisplayList
                LD IXL, A

                ; получение номер линии с учётом пропускаемых знакоместныйх строк
                LD A, (IX + FDisplayList.Skip)                                  ; количество пропускаемых знакомест (спрайт находится ниже экрана)
                ADD A, A    ; x2
                ADD A, A    ; x4
                ADD A, A    ; x8
                ADD A, (IX + FDisplayList.Row)                                  ; номер строки по вертикали в пикселях

                CP D            ; D - позиция спрайта в пикселях по оси Y
                JR NC, .FoundRow; найдена нужная строка
                DJNZ .Loop
                SCF                                                             ; строка не была найдена
                RET

.FoundRow       ; найдена нужная строка
                SUB D           ; отступ от нижней границы гексагона
                PUSH AF         ; оставшаяся высота

                ; расчёт ширины гексагона в ренер буфере
                LD B, (IX + FDisplayList.Column)                                ; первая рисуемая колонка первого гексагона (0-5)
                RES HEX_DL_PARITY_BIT, B                                        ; сброс флага чётности строки, остаётся номер первой видимой колонки (0-5)
                LD A, HEXTILE_SIZE_X
                SUB B
                LD B, A                                                         ; ширина гексагона в ренер буфере (0-5)

                ; чтение индексов
                LD L, (IX + FDisplayList.Index)                                 ; индекс/смещение в рендер буфере обрабатываемого гексагона
                LD A, SCR_WORLD_SIZE_X
                SUB E
                LD H, A
                LD A, E
                LD E, H     ; количество доступных колонок
                EX AF, AF'
                LD A, (IX + FDisplayList.Height)                                ; индекс/смещение в рендер буфере обрабатываемого гексагона +80

                ; цикл поиска
.HexagonLoop    EX AF, AF'
                SUB B                                                           ; ширина гексагона в ренер буфере (0-5)
                JR Z, .Found
                JR C, .Found

                ; смещение колонок в строке
                EX AF, AF'
                ADD A, B
                
                LD B, HEXTILE_SIZE_X                                            ; ширина гексагона (следующего)
                INC L
                JR .HexagonLoop

.Found          EX AF, AF'
                LD H, A
                EX AF, AF'

                ; добавить смещение к столбцам рендер буфера
                ADD A, B
                ; LD B, A           ; смещение внутри гексагона
                ADD A, H            ; сместить строку в гексагоне
                LD H, A

                LD A, E             ; количество доступных колонок
                EX AF, AF'

                ; адрес в рендер буфере гексагонов
                LD E, L

                ; количество доступных гексагонов в строке
                LD D, (IX + FDisplayList.Column)                                ; первая рисуемая колонка первого гексагона (0-5)
                BIT HEX_DL_PARITY_BIT, D                                        ; проверка флага чётности строки
                JR Z, .HexagonsLeft                                             ; переход, если строка без смещения на половину гексагона
                LD A, #82       ; 7 бит флаг чётности, 2 первый рисуемый столбец
                                ; см. генерацию списка отображения
                SUB D
                JR C, .HexagonsLeft                                             ; переход, если первая видимая колонка имеет номер от 3 до 5
                INC L
.HexagonsLeft   LD A, TILEMAP_WIDTH_DATA                                        ;-1
                SUB L
                ADD A, (IX + FDisplayList.Index)                                ; индекс/смещение в рендер буфере обрабатываемого гексагона
                LD L, A

                LD D, HIGH Adr.RenderBuffer
                EX DE, HL

                JR Z, .L2
                SET 7, (HL)     ; текущий гексагон
                ; LD A, HEXTILE_SIZE_X
                ; SUB B           ; смещение внутри гексагона
                ; SUB C           ; ширины спрайта в колонках
                ; JR NC, .L2      ; не нужно следующий гексагон обновлять

                ; проверка доступности следующего гексагона
                DEC E
                JR Z, .L2
                INC L
                SET 7, (HL)     ; следующий гексагон
.L2
                LD B, C
                LD L, D
                EX AF, AF'
.RenderLoop     EX AF, AF'
                SET 0, (HL)
                INC L
                EX AF, AF'
                DEC A
                JR Z, .Finish
                DJNZ .RenderLoop

.Finish         POP AF
                RET

                display " - Update sprite bound:\t\t\t\t", /A, SpriteBound, "\t= busy [ ", /D, $-SpriteBound, " byte(s)  ]"

                endif ; ~_BUFFERS_UPDATE_SPRITE_BOUND_

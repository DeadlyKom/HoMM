                ifndef _DRAW_FOG_DISPLAY_LIST_
                define _DRAW_FOG_DISPLAY_LIST_
; -----------------------------------------
; добавление видимого столбца в стек вывода
; In:
;   DE - адрес спрайта
;   A  - маска видимых столбцов, текущий столбец в старшем бите
; Out:
;   A  - маска оставшихся столбцов
; Corrupt:
;   DE, F
; -----------------------------------------
FOG_PUSH_COLUMN macro
                ; проверка видимости столбца
                ADD A, A    ; << 1
                JR NC, $+7                                                      ; переход, если столбец за границей экрана

                PUSH DE
                LD DE, FogByDL.DrawColumn
                PUSH DE
                endm
; -----------------------------------------
; добавление пары столбцов границы тумана в стек вывода
; In:
;   HL - адрес пары в таблице Idle
;   A' - маска видимых столбцов
; Out:
;   A' - маска оставшихся столбцов
; Corrupt:
;   L, DE, F'
; Note:
;   каждая пара выровнена на четыре байта
; -----------------------------------------
FOG_IDLE_PAIR   macro
                ; чтение адреса правого столбца
                EX AF, AF'
                LD E, (HL)
                INC L
                LD D, (HL)
                INC L
                FOG_PUSH_COLUMN

                ; чтение адреса левого столбца
                LD E, (HL)
                INC L
                LD D, (HL)
                FOG_PUSH_COLUMN
                EX AF, AF'
                endm
; -----------------------------------------
; отображение тумана войны по списку отображения гексагонов
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX, IY
; Note:
;   знакоместа с установленным битом высоты пропускаются
; -----------------------------------------
FogByDL:        SET_PAGE_FOG                                                    ; включить страницу графики тумана войны
                RESTORE_BC

                ; инициализация
                LD IX, (GameState.DisplayList)
                LD IYH, HIGH Adr.RenderBuffer

                ; проверка количества строк в списке отображения
                LD BC, .RowsLoop
                LD A, (GameState.DisplayListLen)
                OR A
                RET Z                                                           ; выход, если список отображения пуст

                ; формирование цикла по вертикали (строк гексагонов)
                NEG
                ADD A, TILEMAP_HEIGHT_DATA
                LD (.RowsJump), A
.RowsJump       EQU $+1
                JR NZ, $                                                        ; переход, если в списке меньше восьми строк

                PUSH BC
                PUSH BC
                PUSH BC
                PUSH BC
                PUSH BC
                PUSH BC
                PUSH BC

.RowsLoop       ; переход к следующей строке списка отображения
                LD BC, -FDisplayList
                ADD IX, BC

                ; -----------------------------------------
                ; расчёт адреса нижней строки на основном экране
                LD H, HIGH Adr.ScrAdrTable
                LD L, (IX + FDisplayList.Row)                                   ; номер нижней видимой строки в пикселях
                LD E, (HL)
                INC E                                                           ; начало с 1 знакоместа
                INC H
                LD D, (HL)
                RES FOG_SHADOW_BIT, D                                           ; сброс бита, переход на основной экран

                ; чтение индексов гексагона и высоты первого видимого столбца
                LD H, HIGH Adr.RenderBuffer
                LD L, (IX + FDisplayList.Index)                                 ; индекс первого гексагона строки в буфере рендера
                LD A, (IX + FDisplayList.Height)                                ; индекс битов высоты первой видимой колонки в буфере рендера
                LD IYL, A
                LD B, SCR_WORLD_SIZE_X
                LD C, (IX + FDisplayList.Column)                                ; номер первой видимой колонки и флаг чётности строки
                RES HEX_DL_PARITY_BIT, C                                        ; сброс флага чётности строки, остаётся номер первой видимой колонки (0-5)

.HexagonLoop    ; проверка обновления гексагона и видимости тайла
                LD A, (HL)
                CPL
                AND RENDER_FLAG_HEX_UPDATE | RENDER_FLAG_HEX_FOG                ; выделение инвертированных флагов обновления и видимости гексагона
                LD A, L                                                         ; индекс текущего гексагона в буфере рендера
                EXX
                JP NZ, .ToNextHexagon                                           ; переход, если гексагон не обновлялся или целиком закрыт туманом

                ; -----------------------------------------
                ; байт состояния тумана в Adr.RenderBuffer + 40..79
                ;          7    6    5    4    3    2    1    0
                ;       +----+----+----+----+----+----+----+----+
                ; Idle  | 0  | I2 | NE | NW | W  | SW | SE | E  |
                ; Recon | 1  | .. | D2 | D1 | D0 | A2 | A1 | A0 |
                ;       +----+----+----+----+----+----+----+----+
                ;       [7]     - флаг, рассеивание тумана
                ; Idle  [6]     - старший бит начального сдвига Idle
                ;                 I1, I0 хранятся в битах 5, 4 флагов гексагона
                ; Idle  [5..0]  - маска закрытых соседей в порядке битов Idle.inc
                ; Recon [5..3]  - номер анимации в порядке таблиц Recon.inc
                ;                 0 - центр, 1..6 - E, SE, SW, W, NW, NE
                ;       [2..0]  - номер кадра рассеивания
                ; -----------------------------------------
                ; расчёт адреса состояния по индексу текущего гексагона
                ADD A, RENDER_BUFFER_FOG
                LD L, A
                LD H, HIGH Adr.RenderBuffer
                LD A, (HL)                                                      ; чтение состояния тумана гексагона

                ; проверка наличия границы тумана или рассеивания
                LD B, A                                                         ; сохранение маски соседей и бита I2
                AND RENDER_FOG_NEIGHBORS_MASK | (1 << RENDER_FOG_RECON_BIT)     ; исключение сдвига при проверке состояния тумана
                JP Z, .ToNextHexagon                                            ; переход, если рассеивание не идёт и все соседи открыты

                ; проверка номера анимации рассеивания
                CP (1 << RENDER_FOG_RECON_BIT) | (RENDER_FOG_RECON_COUNT * RENDER_FOG_FRAME_COUNT)
                JP NC, .ToNextHexagon                                           ; переход, если для направления нет таблицы рассеивания

                ; -----------------------------------------
                ; расчёт маски видимых столбцов, биты 7..2 соответствуют C5..C0
                ; C > 0, отсечение слева, C < 0, отсечение справа
                ; -----------------------------------------
                EX AF, AF'                                                      ; сохранение состояния тумана
                EXX
                LD A, C
                OR A
                LD A, #FF - (#FF >> HEXTILE_SIZE_X)
                JR Z, .Columns                                                  ; переход, если гексагон виден целиком
                JP M, .ClipRight                                                ; переход, если гексагон отсечён справа

.ClipLeft       ADD A, A    ; << 1
                DEC C
                JR NZ, .ClipLeft                                                ; переход, если слева остались отсечённые столбцы
                JR .Columns

.ClipRight      SRL A
                INC C
                JR NZ, .ClipRight                                               ; переход, если справа остались отсечённые столбцы

.Columns        ; формирование стека вывода справа налево
                EXX
                EX AF, AF'                                                      ; сохранение маски видимых столбцов
                LD HL, .NextHexagon
                PUSH HL

                ; проверка режима тумана по старшему биту состояния
.Address        EQU $+1                                                         ; адрес загруженного ресурса
                LD DE, #0000
                OR A
                JP M, .Recon                                                    ; переход, если гексагон раскрывается

                ; -----------------------------------------
                ; таблицы Idle, по два адреса на каждую комбинацию соседей
                ; B - маска соседей и бит I2, C - смещение кадра в таблицах крайних пар
                ; в каждой паре первым записан правый столбец, вторым левый
                ; -----------------------------------------
                ; сборка начального сдвига Idle из битов I2, I1, I0
                EXX
                LD A, (HL)                                                      ; чтение флагов текущего гексагона
                EXX
                AND RENDER_FLAG_IDLE_MASK
                LD C, A
                LD A, B
                AND RENDER_FOG_HALF
                OR C
                ADD A, A    ; << 1

                ; расчёт смещения кадра Idle с переходом от восьмого кадра к первому
.IdlePhase      EQU $+1
                ADD A, #00                                                      ; общее смещение кадра границы тумана
                LD C, A
                LD A, B

                ; расчёт адреса пары C5, C4
                ; биты 7..5 - кадр, 4..2 - NE, SE, E, 1..0 - смещение внутри пары
                AND FOG_DIR_NE
                RRCA
                LD L, A
                LD A, B
                AND FOG_DIR_SE | FOG_DIR_E
                ADD A, A    ; << 1
                ADD A, A    ; << 1
                OR L
                OR C
                LD L, A
                LD A, D
                ADD A, HIGH Graphics.Hexagon.World.Fog.Explored.Idle.C54
                LD H, A
                FOG_IDLE_PAIR

                ; расчёт младшего байта адреса пары C1, C0
                ; биты 7..5 - кадр, 4..2 - NW, W, SW, 1..0 - смещение внутри пары
                LD A, B
                AND FOG_DIR_NW | FOG_DIR_W | FOG_DIR_SW
                OR C
                LD E, A

                ; расчёт смещения пары C3, C2
                ; биты 8..6 - кадр, 5..2 - NE, NW, SW, SE, 1..0 - смещение внутри пары
                LD A, B
                AND FOG_DIR_NE | FOG_DIR_NW
                RRCA
                LD L, A
                LD A, B
                AND FOG_DIR_SW | FOG_DIR_SE
                OR L
                OR C
                ADD A, A    ; << 1
                LD L, A                                                         ; бит 8 смещения остаётся в переносе

                ; сохранение смещения C1, C0 и старшего байта адреса C5, C4
                LD C, E
                LD B, H

                ; расчёт старшего байта адреса C3, C2 с учётом переноса для кадров 5..8
                LD A, H
                ADC A, HIGH (Graphics.Hexagon.World.Fog.Explored.Idle.C32 - Graphics.Hexagon.World.Fog.Explored.Idle.C54)
                LD H, A
                FOG_IDLE_PAIR

                ; расчёт адреса пары C1, C0 по сохранённому смещению
                LD A, B
                SUB HIGH (Graphics.Hexagon.World.Fog.Explored.Idle.C54 - Graphics.Hexagon.World.Fog.Explored.Idle.C10)
                LD H, A
                LD L, C
                FOG_IDLE_PAIR
                JR .DrawHexagon

.Recon          ; -----------------------------------------
                ; расчёт адреса кадра рассеивания, по шесть слов на кадр
                AND RENDER_FOG_RECON_MASK                                       ; выделение номера анимации и кадра рассеивания
                LD L, A
                ADD A, A    ; x2
                ADD A, L    ; x3
                LD L, A
                LD H, E                                                         ; младший байт адреса ресурса равен нулю
                ADD HL, HL  ; x6
                ADD HL, HL  ; x12
                ADD HL, DE

                ; расчёт адреса старшего байта C5 для чтения справа налево
                LD BC, Graphics.Hexagon.World.Fog.Explored.Recon + FOG_COLUMNS_SIZE - 1
                ADD HL, BC

                ; добавление видимых столбцов рассеивания в стек вывода
                EX AF, AF'                                                      ; восстановление маски видимых столбцов
                LD B, HEXTILE_SIZE_X
.ReconLoop      LD D, (HL)
                DEC HL
                LD E, (HL)
                DEC HL
                FOG_PUSH_COLUMN
                DJNZ .ReconLoop

.DrawHexagon    ; восстановление адреса экрана первого видимого столбца
                EXX
                PUSH DE                                                         ; сохранение адреса строки экрана
                EXX
                POP DE                                                          ; восстановление адреса экрана
                RET

.DrawColumn     ; получение адреса спрайта
                POP BC

                ; проверка наличия графики столбца
                LD A, B
                OR C
                JP Z, FogColumn.NextColumn                                      ; переход, если графика столбца отсутствует

                ; проверка обновления фона под туманом
                LD A, (IY + 0)
                CP FOG_COLUMN_UNCHANGED
                JP Z, FogColumn.NextColumn                                      ; переход, если столбец гексагона не обновлялся
                JP EntryPointFog

.ToNextHexagon  ; переход к следующему гексагону
                EXX

                ; расчёт количества пропускаемых столбцов гексагона
                LD A, C
                OR A
                JR Z, .FullHex                                                  ; переход, если гексагон виден целиком
                JP M, $+5                                                       ; переход, если гексагон отсечён справа

                NEG                                                             ; количество отсечённых слева столбцов со знаком минус
.FullHex        ADD A, HEXTILE_SIZE_X
                LD C, A

                ; переход к битам высоты следующего гексагона
                ADD A, IYL
                LD IYL, A

                ; расчёт адреса следующего гексагона на экране
                LD A, C
                ADD A, E
                LD E, A
                EXX

.NextHexagon    ; проверка обновления гексагона, включая полностью закрытый туманом
                EXX
                BIT RENDER_FLAG_HEX_UPDATE_BIT, (HL)
                JR Z, .Advance                                                  ; переход, если гексагон не обновлялся

                ; сброс флага обновления и высот видимых столбцов текущего гексагона
                RES RENDER_FLAG_HEX_UPDATE_BIT, (HL)
                LD A, C
                EXX
                LD B, A                                                         ; количество столбцов с учётом отсечения
                LD A, IYL                                                       ; индекс за последним видимым столбцом
                LD L, A
                LD H, HIGH Adr.RenderBuffer
                XOR A
.ClearHeight    DEC L
                LD (HL), A
                DJNZ .ClearHeight
                EXX

.Advance        INC L                                                           ; переход к следующему гексагону в буфере рендера
                LD A, B
                SUB C
                RET Z                                                           ; выход, если обработан последний гексагон строки

                ; проверка отсечения следующего гексагона справа
                LD C, #00
                LD B, A
                CP HEXTILE_SIZE_X
                JP NC, .HexagonLoop                                             ; переход, если следующий гексагон виден целиком

                ; расчёт количества отсечённых справа столбцов со знаком минус
                ADD A, -HEXTILE_SIZE_X
                LD C, A
                JP .HexagonLoop
; -----------------------------------------
; включение страницы графики границы тумана и рассеивания
; In:
; Out:
; Corrupt:
;   BC, AF
; -----------------------------------------
.SetPage        EQU $
.Page           EQU $+1                                                         ; операнд с номером страницы графики тумана
                LD A, #00
                JP_SET_PAGE_A

                display " - Draw fog by display list:\t\t\t\t", /A, FogByDL, "\t= busy [ ", /D, $-FogByDL, " byte(s)  ]"
                endif ; ~ _DRAW_FOG_DISPLAY_LIST_

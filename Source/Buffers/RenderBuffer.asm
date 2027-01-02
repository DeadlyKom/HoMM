
                ifndef _BUFFERS_RENDER_
                define _BUFFERS_RENDER_
RENDER_BUFFER_COPY macro Offset?
                LD A, (HL)                                                      ; чтение метаданных карты (xFxxFFFx)
                AND C       ; 0F000000
                OR B        ; uF000000
                LD (Adr.RenderBuffer + (Offset?)), A
                endm
; -----------------------------------------
; чтение бита разведки соседа по смещению из таблицы обхода
; In:
;   HL - адрес смещения соседа
;   DE - адрес строки метаданных выше текущей, на один гексагон левее окна карты
; Out:
;   HL - адрес следующего смещения
;   CY - флаг, сосед исследован
; Corrupt:
;   BC, AF
; -----------------------------------------
FOG_NEIGHBOR    macro
                ; расчёт адреса соседа с переносом в старший байт
                LD A, (HL)
                INC L
                ADD A, E
                LD C, A
                ADC A, D
                SUB C
                LD B, A

                ; перенос бита разведки первого игрока из разряда 6 в CY
                LD A, (BC)
                ADD A, A    ; << 1
                ADD A, A    ; << 1                                              ; MAP_META_FOG_PLAYER_1_BIT
                endm
; -----------------------------------------
; обновление Render-буфера
; In:
; Out:
; Corrupt:
; Note:
;   * Tilemap-буфер копируется из тайловой карты на странице 1
;   * Render-буфер формируется для каждого тайла, где:
;
;          7    6    5    4    3    2    1    0
;       +----+----+----+----+----+----+----+----+
;       | HU | FG | I1 | I0 | A3 | A2 | A1 | A0 |
;       +----+----+----+----+----+----+----+----+
;
;       HU      [7]         - флаг, обновление гексагона
;                               0 - обновление не требуется
;                               1 - обновить гексагон частично или полностью
;       FG      [6]         - флаг, разведанность гексагона
;                               0 - гексагон полностью закрыт туманом
;                               1 - гексагон исследован
;       ⚠️ два флага HU и FG позволяют управлять процесом смены видимого гексагона на невидимый ⚠️
;       I1,I0   [5,4]       - выбор начального кадра границы тумана для этого гексагона
;                             I2 берётся из бита 6 байта Idle того же гексагона
;                             I1,I0     %00   %01   %10   %11
;                             I2 = 0     F1    F2    F3    F4
;                             I2 = 1     F5    F6    F7    F8
;       A3-A0   [3..0]      - номер анимации гексагона (0-15)
;
;     - выставляется флаг HU (принудительного обновления гексагона)
;     - копируется флаг FG (тумана, 0 — гексагон закрашен туманом целиком)
;       из буфера метаданных карты
;     - номер анимации гексагона устанавливается в ноль,
;       в последующих шагах он будет модифицирован
;
;       * Render-буфер для каждого столбца гексагона выставляется флаг CU
;           необходимости обновить столбец гексагона (0 - обновление столбца не требуется)
;
;   ℹ️ код расположен в странице 1
; -----------------------------------------
RenderBuffer:   
.LENGTH_LINE    EQU TILEMAP_WIDTH_DATA                                          ; длина линии 
.LINE_REPEAT    EQU TILEMAP_HEIGHT_DATA                                         ; количество повторений строки

                ; инициализация
                LD HL, (GameSession.WorldInfo + FWorldInfo.Tilemap)             ; начальный адрес видимой части тайловой карты
                LD BC, Size.Hextile + Size.HextileBorder
                ADD HL, BC

                LD A, (GameSession.MapSize.Width)
                SUB .LENGTH_LINE - 1
                LD E, A
                LD D, #00
                LD BC, (RENDER_FLAG_HEX_UPDATE << 8) | MAP_META_FOG_PLAYER_1_MASK

                ; копирование
.Offset         defl RENDER_BUFFER_FLAGS
                dup .LINE_REPEAT - 1
                ; -----------------------------------------
                dup .LENGTH_LINE - 1
                RENDER_BUFFER_COPY RenderBuffer.Offset
.Offset         = .Offset + 1
                INC HL
                edup
                RENDER_BUFFER_COPY RenderBuffer.Offset
.Offset         = .Offset + 1
                ; -----------------------------------------
                ADD HL, DE
                edup

                ; -----------------------------------------
                dup .LENGTH_LINE - 1
                RENDER_BUFFER_COPY RenderBuffer.Offset
.Offset         = .Offset + 1
                INC HL
                edup
                RENDER_BUFFER_COPY RenderBuffer.Offset
                ; -----------------------------------------

                ; было 1737 тактов для 6 копирований в ширину
                ; сократил с 6 до 5 ширину копирования,
                ; стало 1465 тактов, что позволит корректно работать с областью 5*8 = 40 байт!

                ; проверка настройки анимации тумана войны
                CHECK_CONFIG_FLAG Graphics, GRAPHICS_FOG_ANIMATION_BIT
                CALL NZ, .FogIdle                                               ; вызов, если для границы тумана нужны маски соседей

                ; инициализация 22 * 8 стобов гексагона
                LD HL, Adr.RenderBuffer + Size.RenderBuffer
                LD DE, #0101
                JP SafeFill.b176
; -----------------------------------------
; формирование масок закрытых соседей и выбор начальных кадров Idle
; In:
;   Adr.RenderBuffer + RENDER_BUFFER_FLAGS - флаги разведанности гексагонов, биты I1,I0 сброшены
;   Adr.FogBypassEven, Adr.FogBypassOdd    - таблицы смещений соседей
; Out:
;   Adr.RenderBuffer + RENDER_BUFFER_FLAGS - биты I1,I0 начального кадра Idle
;   Adr.RenderBuffer + RENDER_BUFFER_FOG   - маска закрытых соседей и бит I2 начального кадра Idle
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   начальный кадр зависит от координат гексагона на карте и значения .FogSeed
;   ℹ️ код расположен в странице 1
; -----------------------------------------
.FogIdle        PUSH IX
                EXX
                PUSH HL
                PUSH DE
                PUSH BC
                EXX

                ; расчёт адреса метаданных на строку выше и на гексагон левее окна карты
                LD HL, (GameSession.WorldInfo + FWorldInfo.Tilemap)
                LD BC, Size.Hextile + Size.HextileBorder - 1
                ADD HL, BC
                LD A, (GameSession.MapSize.Width)
                LD C, A
                LD B, #00
                ; OR A                                                          ; флаг переноса уже сброшен
                SBC HL, BC
                EX DE, HL

                ; выбор таблицы по чётности первой строки карты
                LD HL, Adr.FogBypassEven
                LD A, (GameSession.WorldInfo + FWorldInfo.MapPosition.Y)
                RRA                                                             ; FOG_ROW_ODD_BIT
                JR NC, .FogStart                                                ; переход, если первая строка карты чётная

                LD HL, Adr.FogBypassOdd

.FogStart       EXX
                LD DE, (GameSession.WorldInfo + FWorldInfo.MapPosition)
                LD IX, Adr.RenderBuffer

.FogRow         ; проверка наличия верхних соседей
                PUSH DE
                LD B, .LENGTH_LINE
                LD H, RENDER_FOG_NEIGHBORS_MASK
                LD A, D
                OR A
                JR NZ, .FogBottom                                               ; переход, если над текущей строкой есть тайлы карты

                LD H, FOG_DIR_E | FOG_DIR_SE | FOG_DIR_SW | FOG_DIR_W           ; исключение NE и NW

.FogBottom      ; проверка нижней границы карты
                LD A, (GameSession.MapSize.Height)
                DEC A
                CP D
                JR C, .FogNoRow                                                 ; переход, если текущая строка за пределами карты
                JR NZ, .FogHex                                                  ; переход, если под текущей строкой есть тайлы карты

                LD A, H
                AND FOG_DIR_E | FOG_DIR_W | FOG_DIR_NW | FOG_DIR_NE             ; исключение SW и SE
                LD H, A
                JR .FogHex

.FogNoRow       LD H, #00                                                       ; исключение всех соседей за нижней границей карты
.FogHex         ; проверка видимости текущего гексагона
                BIT RENDER_FLAG_HEX_FOG_BIT, (IX + RENDER_BUFFER_FLAGS)
                JR NZ, .FogLeft                                                 ; переход, если гексагон исследован

                ; пропуск шести смещений соседей закрытого гексагона
                EXX
                LD A, L
                ADD A, RENDER_FOG_SIDE_COUNT
                LD L, A
                EXX

                ; сброс маски закрытого гексагона
                XOR A
                JP .FogWrite

.FogLeft        ; проверка левой границы карты
                LD A, E
                OR A
                LD A, H
                JR NZ, .FogRight                                                ; переход, если слева есть тайл карты

                ; проверка смещения диагональных соседей у левого края
                BIT FOG_ROW_ODD_BIT, D
                JR NZ, .FogLeftOdd                                              ; переход, если у левого края отсутствует только западный сосед

                AND FOG_DIR_NE | FOG_DIR_E | FOG_DIR_SE                         ; исключение NW, W и SW
                JR .FogRight

.FogLeftOdd     AND RENDER_FOG_NEIGHBORS_MASK - FOG_DIR_W                       ; исключение W

.FogRight       ; проверка правой границы карты
                LD L, A
                LD A, (GameSession.MapSize.Width)
                DEC A
                CP E
                JR C, .FogNoHex                                                 ; переход, если гексагон правее границы карты
                JR NZ, .FogMask                                                 ; переход, если справа есть тайл карты

                ; проверка смещения диагональных соседей у правого края
                LD A, L
                BIT FOG_ROW_ODD_BIT, D
                JR Z, .FogRightEven                                             ; переход, если у правого края отсутствует только восточный сосед

                AND FOG_DIR_NW | FOG_DIR_W | FOG_DIR_SW                         ; исключение NE, E и SE
                LD L, A
                JR .FogMask

.FogRightEven   RES FOG_DIR_E_BIT, L                                            ; исключение E
                JR .FogMask

.FogNoHex       LD L, #00                                                       ; за границей карты нет соседей для чтения
.FogMask        ; проверка доступности всех шести соседей
                LD A, L
                CP RENDER_FOG_NEIGHBORS_MASK
                JR NZ, .FogClip                                                 ; переход, если обход ограничен краем карты

                ; сборка маски в порядке NE, NW, W, SW, SE, E
                dup RENDER_FOG_SIDE_COUNT
                EXX
                FOG_NEIGHBOR
                EXX
                RL C
                edup
                JR .FogStore

.FogClip        ; перенос первого направления из бита 5 в бит 7
                ADD A, A    ; << 1
                ADD A, A    ; << 1
                LD L, A
                PUSH BC
                LD B, RENDER_FOG_SIDE_COUNT

.FogSide        ; проверка наличия очередного соседа на карте
                SLA L                                                           ; обход направлений от FOG_DIR_NE_BIT до FOG_DIR_E_BIT
                JR NC, .FogSkip                                                 ; переход, если сосед за пределами карты

                EXX
                FOG_NEIGHBOR
                EXX
                JR .FogAppend

.FogSkip        ; пропуск смещения без чтения метаданных за краем карты
                EXX
                INC L
                EXX
                SCF

.FogAppend      RL C
                DJNZ .FogSide

                LD A, C
                POP BC
                LD C, A

.FogStore       ; преобразование битов разведки в маску закрытых соседей
                LD A, C
                CPL
                AND RENDER_FOG_NEIGHBORS_MASK
                JR Z, .FogWrite                                                 ; переход, если все соседи открыты

                ; расчёт сдвига Idle по координатам карты, E - X, D - Y
                LD C, A
                LD A, D
                RRCA
                RRCA
                RRCA
                ADD A, E
.FogSeed        EQU $+1                                                         ; начальное значение для текущей карты
                ADD A, #00
                XOR D
                LD L, A
                ADD A, A    ; x2
                ADD A, A    ; x4
                ADD A, L    ; x5

                ; выбор одного из восьми кадров по старшей и младшей тетрадам
                LD L, A
                RRCA
                RRCA
                RRCA
                RRCA
                XOR L

                ; сохранение I1,I0 во флагах гексагона и I2 в байте тумана
                LD L, A
                AND RENDER_FLAG_IDLE_MASK
                OR (IX + RENDER_BUFFER_FLAGS)
                LD (IX + RENDER_BUFFER_FLAGS), A
                LD A, L
                AND RENDER_FOG_HALF
                OR C

.FogWrite       ; запись маски и переход к следующему гексагону
                LD (IX + RENDER_BUFFER_FOG), A
                INC IXL
                INC E
                DEC B
                JP NZ, .FogHex                                                  ; переход, если в строке остались гексагоны

                ; проверка завершения обхода видимой области
                POP DE
                INC D
                LD A, IXL
                CP TILEMAP_DATA_SIZE
                JR Z, .FogDone                                                  ; переход, если записаны маски всех гексагонов

                ; смещение начала обхода на ширину строки метаданных
                EXX
                LD A, (GameSession.MapSize.Width)
                ADD A, E
                LD E, A
                ADC A, D
                SUB E
                LD D, A
                EXX
                JP .FogRow

.FogDone        POP BC
                POP DE
                POP HL
                EXX
                POP IX
                RET

                display " - Update render buffer:\t\t\t\t", /A, RenderBuffer, "\t= busy [ ", /D, $-RenderBuffer, " byte(s)  ]"

                endif ; ~_BUFFERS_RENDER_

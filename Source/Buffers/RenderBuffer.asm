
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
;   DE - адрес верхнего ряда метаданных на тайл левее видимой области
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
                ADD A, A    ; << 1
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
;       HU      [7]         - флаг, принудительного обновления гексагона (частично или полностью)
;       FG      [6]         - флаг, тумана (0 - гексагон закрашен туманом целиком)
;       ⚠️ два флага HU и FG позволяют управлять процесом смены видимого гексагона на невидимый ⚠️
;       I1-I0   [5..4]      - младшие биты начального сдвига Idle
;       A3-A0   [3..0]      - номер анимации гексагона (локальный)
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

                ; сохранение рассеивания при обновлении видимой части карты
                CALL .SyncFog

                ; инициализация
                LD HL, (GameSession.WorldInfo + FWorldInfo.Tilemap)             ; начальный адрес видимой части тайловой карты
                LD BC, Size.Hextile + Size.HextileBorder
                ADD HL, BC
                LD (.FogMap), HL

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

                ; блыор 1737 тактов для 6 копирований в ширину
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
                ; обход гексагонов по шести смещениям и запись масок со смещения RENDER_BUFFER_FOG
                ; в основном наборе регистров HL ведёт по таблице, DE задаёт начало ряда
                ; в альтернативном наборе DE хранит координаты карты, C собирает биты соседей
                ; -----------------------------------------
.FogIdle        PUSH IX
                EXX
                PUSH HL
                PUSH DE
                PUSH BC
                EXX

                ; расчёт адреса на строку выше и на тайл левее начала видимой области
                LD HL, (GameSession.WorldInfo + FWorldInfo.Tilemap)
                LD BC, Size.Hextile + Size.HextileBorder - 1
                ADD HL, BC
                LD A, (GameSession.MapSize.Width)
                LD C, A
                LD B, #00
                OR A
                SBC HL, BC
                EX DE, HL

                ; выбор таблицы по чётности первой строки карты
                LD HL, Adr.FogBypassEven
                LD A, (GameSession.WorldInfo + FWorldInfo.MapPosition.Y)
                RRA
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

.FogNoRow       LD H, #00                                                       ; за границей карты все направления закрыты для чтения

.FogHex         ; проверка левой границы карты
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
                SLA L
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

.FogStore       ; проверка видимости текущего гексагона
                XOR A
                BIT RENDER_FLAG_HEX_FOG_BIT, (IX + RENDER_BUFFER_FLAGS)
                JR Z, .FogWrite                                                 ; переход, если гексагон целиком закрыт туманом

                ; проверка активного рассеивания после обновления видимости
                BIT RENDER_FOG_RECON_BIT, (IX + RENDER_BUFFER_FOG)
                JR NZ, .FogNext                                                 ; переход, если нужно сохранить направление и кадр рассеивания

                ; преобразование битов разведки в маску закрытых соседей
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

                ; смешивание старшей и младшей тетрад для выбора одного из восьми кадров
                LD L, A
                RRCA
                RRCA
                RRCA
                RRCA
                XOR L

                ; сохранение I1, I0 во флагах гексагона и I2 в маске соседей
                LD L, A
                AND RENDER_FLAG_IDLE_MASK
                OR (IX + RENDER_BUFFER_FLAGS)
                LD (IX + RENDER_BUFFER_FLAGS), A
                LD A, L
                AND RENDER_FOG_HALF
                OR C

.FogWrite       ; запись маски и переход к следующему гексагону
                LD (IX + RENDER_BUFFER_FOG), A

.FogNext        INC IXL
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

                ; -----------------------------------------
                ; перенос состояния тумана при смещении начала видимой части карты
                ; -----------------------------------------
.SyncFog        LD HL, (GameSession.WorldInfo + FWorldInfo.MapPosition)
.FogOrigin      EQU $+1
                LD DE, #0000                                                    ; координаты предыдущего окна карты
                LD (.FogOrigin), HL

                ; проверка настройки анимации и входа в мир
                CHECK_CONFIG_FLAG_A Graphics, GRAPHICS_FOG_ANIMATION_BIT
                JR Z, .ClearFog                                                 ; переход, если анимация тумана выключена
                CHECK_MAIN_FLAG_A ML_ENTER_BIT
                JR NZ, .ClearFog                                                ; переход, если карта отображается впервые

                ; расчёт координат нового окна относительно предыдущего
                LD A, L
                SUB E
                LD C, A
                LD A, H
                SUB D
                LD B, A
                OR C
                RET Z                                                           ; выход, если начало окна не изменилось

                ; сохранение старых состояний на месте обновляемых флагов гексагонов
                PUSH BC
                LD HL, Adr.RenderBuffer + RENDER_BUFFER_FOG
                LD DE, Adr.RenderBuffer + RENDER_BUFFER_FLAGS
                LD BC, TILEMAP_DATA_SIZE
                LDIR
                POP BC
                LD DE, Adr.RenderBuffer + RENDER_BUFFER_FOG
                LD H, HIGH Adr.RenderBuffer

.ShiftRow       ; расчёт индекса первого гексагона в старом окне
                LD A, B
                ADD A, A    ; x2
                ADD A, A    ; x4
                ADD A, B    ; x5
                ADD A, C
                LD L, A
                PUSH BC

                ; проверка наличия строки в старом окне
                LD A, B
                CP TILEMAP_HEIGHT_DATA
                JR C, .InRow                                                    ; переход, если строка была в старом окне
                LD C, TILEMAP_WIDTH_DATA

.InRow          LD B, TILEMAP_WIDTH_DATA
.ShiftHex       ; проверка наличия гексагона в старом окне
                LD A, C
                CP TILEMAP_WIDTH_DATA
                LD A, #00
                JR NC, .ShiftWrite                                              ; переход, если гексагон появился при прокрутке
                LD A, (HL)

.ShiftWrite     LD (DE), A
                INC L
                INC E
                INC C
                DJNZ .ShiftHex

                ; переход к следующей строке окна
                POP BC
                INC B
                LD A, E
                CP RENDER_BUFFER_HEIGHT
                JR NZ, .ShiftRow                                                ; переход, если остались строки тумана
                RET

.ClearFog       ; сброс состояний тумана для всего окна карты
                LD HL, Adr.RenderBuffer + RENDER_BUFFER_FOG
                LD DE, Adr.RenderBuffer + RENDER_BUFFER_FOG + 1
                LD BC, TILEMAP_DATA_SIZE - 1
                LD (HL), #00
                LDIR
                RET
                ; -----------------------------------------
                ; запуск рассеивания для гексагонов, открытых текущим событием
                ; IY - адрес структуры FEventReconnaissance
                ; -----------------------------------------
.Reveal         PUSH IX
                LD IX, Adr.RenderBuffer
                LD DE, (.FogOrigin)
.FogMap         EQU $+1
                LD HL, #0000                                                    ; адрес метаданных первого гексагона старого окна

.RevealRow      ; проверка нижней границы карты
                LD A, (GameSession.MapSize.Height)
                CP D
                JR Z, .RevealDone                                               ; переход, если достигнут конец карты
                JR C, .RevealDone                                               ; переход, если строка ниже границы карты
                PUSH DE
                PUSH HL
                LD A, (GameSession.MapSize.Width)
                LD C, A
                LD B, .LENGTH_LINE

.RevealHex      ; проверка правой границы карты
                LD A, E
                CP C
                JR NC, .RevealNext                                              ; переход, если гексагон за правой границей карты

                ; сравнение прежней видимости с результатом рекогносцировки
                BIT RENDER_FLAG_HEX_FOG_BIT, (IX + RENDER_BUFFER_FLAGS)
                JR NZ, .RevealNext                                              ; переход, если гексагон был открыт
                BIT MAP_META_FOG_PLAYER_1_BIT, (HL)
                JR Z, .RevealNext                                               ; переход, если гексагон остался закрытым

                ; проверка повторной разведки до обновления буфера
                BIT RENDER_FOG_RECON_BIT, (IX + RENDER_BUFFER_FOG)
                JR NZ, .RevealNext                                              ; переход, если рассеивание уже началось

                ; расчёт направления от центра рекогносцировки
                PUSH BC
                PUSH HL
                CALL .Direction
                SET RENDER_FOG_RECON_BIT, A
                LD C, A

                ; проверка необходимости полного рассеивания внутри радиуса обзора
                LD A, (IY + FEventReconnaissance.Ring)
                CP (IY + FEventReconnaissance.Radius)
                JR NC, .Edge                                                    ; переход, если открывается граница тумана

                ; удержание первого кадра внутреннего кольца до вывода
                LD A, (Fog.TickCounter)
                DEC A
                LD A, RENDER_FOG_WAIT_FULL
                JR Z, .First                                                    ; переход, если кадр сменится до отрисовки
                LD A, RENDER_FOG_RECON_FULL
                JR .First

.Edge           ; удержание первого кадра границы до вывода
                LD A, (Fog.TickCounter)
                DEC A
                LD A, #00
                JR NZ, .First                                                   ; переход, если до смены кадра остались тики
                LD A, RENDER_FOG_WAIT_EDGE

.First          OR C
                LD (IX + RENDER_BUFFER_FOG), A
                POP HL
                POP BC

.RevealNext     INC HL
                INC E
                INC IXL
                DJNZ .RevealHex

                ; переход к метаданным следующей строки карты
                POP HL
                POP DE
                LD B, #00
                ADD HL, BC
                INC D
                LD A, IXL
                CP TILEMAP_DATA_SIZE
                JR NZ, .RevealRow                                               ; переход, если остались строки буфера

.RevealDone     POP IX
                RET
                ; -----------------------------------------
                ; направление рассеивания в сетке со сдвигом нечётных строк на полгексагона
                ; -----------------------------------------
.Direction      ; расчёт смещения по горизонтали в половинах гексагона
                LD A, D
                AND 1 << FOG_ROW_ODD_BIT
                LD C, A
                LD A, E
                SUB (IY + FEventReconnaissance.Position.X)
                ADD A, A    ; x2
                ADD A, C
                BIT FOG_ROW_ODD_BIT, (IY + FEventReconnaissance.Position.Y)
                JR Z, .DeltaX                                                   ; переход, если центр находится в чётной строке
                DEC A

.DeltaX         LD C, A
                ; проверка совпадения с центром рекогносцировки
                LD A, D
                SUB (IY + FEventReconnaissance.Position.Y)
                LD H, A
                OR C
                RET Z                                                           ; выход, если туман расходится из центра во все стороны

                ; расчёт границы между боковым и диагональным направлениями
                LD A, H
                OR A
                JP P, .AbsY                                                     ; переход, если гексагон на уровне центра или ниже
                NEG

.AbsY           LD L, A
                ADD A, A    ; x2
                ADD A, L    ; x3
                LD L, A
                LD A, C
                OR A
                JP P, .AbsX                                                     ; переход, если гексагон на оси центра или правее
                NEG

.AbsX           CP L
                JR C, .Diagonal                                                 ; переход, если гексагон в диагональном секторе
                JR Z, .Diagonal                                                 ; переход, если гексагон на границе секторов

                ; выбор восточного или западного направления
                LD A, C
                OR A
                LD A, RENDER_FOG_FRAME_COUNT * (FOG_DIR_E_BIT + 1)
                RET P                                                           ; выход, если гексагон восточнее центра
                LD A, RENDER_FOG_FRAME_COUNT * (FOG_DIR_W_BIT + 1)
                RET

.Diagonal       ; проверка положения относительно строки центра
                LD A, H
                OR A
                JP M, .North                                                    ; переход, если гексагон севернее центра

                ; выбор южного направления
                LD A, C
                OR A
                LD A, RENDER_FOG_FRAME_COUNT * (FOG_DIR_SE_BIT + 1)
                RET P                                                           ; выход, если туман рассеивается на юго-восток
                LD A, RENDER_FOG_FRAME_COUNT * (FOG_DIR_SW_BIT + 1)
                RET

.North          ; выбор северного направления
                LD A, C
                OR A
                LD A, RENDER_FOG_FRAME_COUNT * (FOG_DIR_NE_BIT + 1)
                RET P                                                           ; выход, если туман рассеивается на северо-восток
                LD A, RENDER_FOG_FRAME_COUNT * (FOG_DIR_NW_BIT + 1)
                RET
                ; -----------------------------------------

                display " - Update render buffer:\t\t\t\t", /A, RenderBuffer, "\t= busy [ ", /D, $-RenderBuffer, " byte(s)  ]"

                endif ; ~_BUFFERS_RENDER_

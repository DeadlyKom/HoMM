
                ifndef _BUFFERS_FOG_
                define _BUFFERS_FOG_

                module Fog

Const:          ; константные значения
.MaxAnimations  EQU #0A                                                         ; максимальное количество одновременно активных анимаций
.InitialTicks   EQU #03                                                         ; начальное значение счётчиков периодов анимации
.ReconFrames    EQU 4                                                           ; количество кадров рассеивания до перехода к границе тумана

; -----------------------------------------
; запуск анимации невидимого гексагона
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
Make:           ; проверка периода запуска анимации
                LD HL, MakeCounter
                DEC (HL)
                RET NZ                                                          ; выход, если период анимации ещё не завершён

                ; расчёт задержки до следующего запуска анимации
                LD A, R
                AND %00000111
                ADD A, #0A
                LD (HL), A

                ; проверка наличия свободных мест в буфере анимаций
                LD A, (BufferNum)
                OR A
                RET Z                                                           ; выход, если свободные места в буфере отсутствуют
                EX AF, AF'

                EXX
                ; A = rand() % 40
                CALL Math.Rand8
                ; -----------------------------------------
                ; деление D на E
                ; In:
                ;   D - делимое
                ;   E - делитель
                ; Out:
                ;   D - результат деления (D / E)
                ;   A - остаток (D % E)
                ; Corrupt:
                ;   D, AF
                ; -----------------------------------------
                LD D, A
                LD E, TILEMAP_DATA_SIZE - TILEMAP_WIDTH_DATA
                CALL Math.Div8x8                                                ; mod
                EXX
                ; LD A, 0
                LD E, A

                LD D, HIGH Adr.RenderBuffer
                ; проверка разведанности выбранного гексагона
                LD A, (DE)
                BIT MAP_META_FOG_PLAYER_1_BIT, A
                RET NZ                                                          ; выход, если гексагон уже разведан

                LD BC, Const.MaxAnimations
                LD HL, Buffer

                ; поиск одинакового индекса
.IdxLoop        CPI
                RET Z                                                           ; выход, если найдено совпадение в буфере
                JP PE, .IdxLoop                                                 ; переход, если просмотрены не все элементы буфера

                ; поиск свободного индекса
                EX AF, AF'
                LD C, A
                LD A, #FF
                DEC HL

.FreeLoop       CPD
                JR Z, .Make                                                     ; переход, если найден свободный элемент буфера
                JP PE, .FreeLoop                                                ; переход, если просмотрены не все элементы буфера
                RET

.Make           ; сохранение индекса гексагона
                INC HL
                ; LD D, HIGH Adr.RenderBuffer
                ; -----------------------------------------
                ; обновление вокруг указанного гексагона
                ; In:
                ;   DE - адрес обновляемого гексогонального тайла
                ; Out:
                ; Corrupt:
                ;   AF, HL', D', BC', AF', IX
                ; Note:
                ;   ℹ️ код расположен в странице 1
                ; -----------------------------------------
                CALL BufferUtilities.UpdateHextile
                RET C                                                           ; выход, если обновление гексагона отклонено

                LD (HL), E

                LD A, %10001111
                LD (DE), A

                LD A, (BufferNum)
                DEC A
                LD (BufferNum), A
                RET
; -----------------------------------------
; обновление анимаций тумана войны
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
Tick:           ; проверка периода обновления анимаций
                LD HL, TickCounter
                DEC (HL)
                RET NZ                                                          ; выход, если период анимации ещё не завершён
                LD (HL), #04

                ; расчёт количества активных анимаций
                LD A, (BufferNum)
                LD B, A
                LD A, Const.MaxAnimations
                SUB B
                ; проверка наличия активных анимаций
                JR Z, .Explored                                                 ; переход, если анимации невидимых гексагонов отсутствуют

                LD B, A
                LD HL, Buffer-1
                LD D, HIGH Adr.RenderBuffer

.Loop           ; проверка занятости элемента буфера анимаций
                INC HL
                LD A, (HL)
                CP #FF
                JR Z, .Loop                                                     ; переход, если элемент буфера свободен

                LD E, A

                ; расчёт следующей фазы анимации гексагона
                LD A, (DE)
                AND %00000111
                DEC A
                ; проверка завершения анимации гексагона
                JP P, .SetFog                                                   ; переход, если анимация гексагона ещё не завершена

                LD (HL), #FF
                LD A, (BufferNum)
                INC A
                LD (BufferNum), A

                LD A, %10000000
                JR .Set

.SetFog         OR %10001000
.Set            LD (DE), A
                ; -----------------------------------------
                ; обновление вокруг указанного гексагона
                ; In:
                ;   A - индекс в рендер буфере (0-39)
                ; Out:
                ; Corrupt:
                ;   AF, HL', D', BC', AF', IX
                ; Note:
                ;   ℹ️ код расположен в странице 1
                ; -----------------------------------------
                CALL BufferUtilities.UpdateHextile
                DJNZ .Loop

; -----------------------------------------
; обновление тумана на исследованных гексагонах
; -----------------------------------------
.Explored       ; проверка настройки анимации тумана войны
                CHECK_CONFIG_FLAG Graphics, GRAPHICS_FOG_ANIMATION_BIT
                RET Z                                                           ; выход, если анимация тумана выключена

                ; расчёт смещения следующего кадра границы тумана
                LD HL, Kernel.Hex.FogByDL.IdlePhase
                LD A, (HL)
                ADD A, 1 << FOG_IDLE_SHIFT
                AND FOG_IDLE_PHASE_MASK
                LD (HL), A

                ; проверка наличия видимых строк карты
                LD A, (GameState.DisplayListLen)
                OR A
                RET Z                                                           ; выход, если список отображения пуст

                ; обход флагов гексагонов и соответствующих им состояний тумана
                LD HL, Adr.RenderBuffer + RENDER_BUFFER_FLAGS
                LD DE, Adr.RenderBuffer + RENDER_BUFFER_FOG
                LD B, TILEMAP_DATA_SIZE
                LD C, #00                                                       ; количество гексагонов, завершивших рассеивание

.HexagonLoop    ; проверка видимости гексагона
                BIT RENDER_FLAG_HEX_FOG_BIT, (HL)
                JR Z, .NextHexagon                                              ; переход, если гексагон целиком закрыт туманом

                ; проверка режима тумана и наличия закрытых соседей
                LD A, (DE)
                BIT RENDER_FOG_RECON_BIT, A
                JR NZ, .Recon                                                   ; переход, если идёт рассеивание тумана

                AND RENDER_FOG_NEIGHBORS_MASK
                JR Z, .NextHexagon                                              ; переход, если у гексагона нет закрытых соседей

.Update         ; отметка столбцов для восстановления фона под предыдущей маской
                EX DE, HL
                CALL BufferUtilities.UpdateHextile
                EX DE, HL
                JR C, .NextHexagon                                              ; переход, если гексагон за пределами видимой области

                ; установка флага обновления гексагона перед выводом новой маски
                SET RENDER_FLAG_HEX_UPDATE_BIT, (HL)

.NextHexagon    INC L
                INC E
                DJNZ .HexagonLoop

                ; восстановление масок соседей после последнего кадра рассеивания
                LD A, C
                OR A
                RET Z                                                           ; выход, если ни один гексагон не закончил рассеивание
                JP Page1.Buffer.RenderBuffer.FogIdle

.Recon          ; проверка последнего кадра границы и внутренних колец
                AND RENDER_FOG_RECON_FULL | RENDER_FOG_FRAME_MASK
                CP Const.ReconFrames - 1
                JR Z, .Complete                                                 ; переход, если завершилось рассеивание на границе
                CP RENDER_FOG_RECON_FULL | RENDER_FOG_FRAME_MASK
                JR Z, .Complete                                                 ; переход, если завершилось полное рассеивание

                ; проверка начала рассеивания перед текущей сменой кадра
                CP RENDER_FOG_WAIT_EDGE
                JR Z, .FirstEdge                                                ; переход, если начинается рассеивание на границе
                CP RENDER_FOG_WAIT_FULL
                JR Z, .FirstFull                                                ; переход, если начинается полное рассеивание

                ; смена кадра с сохранением направления рассеивания
                LD A, (DE)
                INC A
                LD (DE), A
                JR .Update

.FirstFull      ; установка первого кадра внутреннего кольца
                LD A, (DE)
                AND (1 << RENDER_FOG_RECON_BIT) | RENDER_FOG_DIR_MASK
                OR RENDER_FOG_RECON_FULL
                JR .First

.FirstEdge      ; установка первого кадра границы
                LD A, (DE)
                AND (1 << RENDER_FOG_RECON_BIT) | RENDER_FOG_DIR_MASK
.First          LD (DE), A
                JR .NextHexagon

.Complete       ; завершение рассеивания и возврат к границе тумана
                XOR A
                LD (DE), A
                INC C
                JR .Update
; -----------------------------------------
; сброс буфера анимаций невидимых гексагонов
; In:
; Out:
; Corrupt:
;   HL, BC, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
Reset:          LD HL, Buffer
                LD A, Const.MaxAnimations
                LD (BufferNum), A
                LD B, A
.Loop           LD (HL), #FF
                INC HL
                DJNZ .Loop

                ; инициализация счётчиков периодов анимации
                LD A, Const.InitialTicks
                LD (MakeCounter), A

                ; сохранение общего периода анимации при прокрутке и разведке
                CHECK_CONFIG_FLAG_A Graphics, GRAPHICS_FOG_ANIMATION_BIT
                JR Z, .InitTicks                                                ; переход, если анимация тумана выключена
                CHECK_MAIN_FLAG_A ML_ENTER_BIT
                RET Z                                                           ; выход, если мир уже отображается

.InitTicks      LD A, Const.InitialTicks
                LD (TickCounter), A
                RET

Buffer          EQU Adr.FogBuffer
BufferNum       EQU Buffer + Const.MaxAnimations
MakeCounter     EQU BufferNum + 1
TickCounter     EQU MakeCounter + 1

                display " - Fog animation:\t\t\t\t\t", /A, Make, "\t= busy [ ", /D, $-Make, " byte(s)  ]"
                endmodule

                endif ; ~_BUFFERS_FOG_

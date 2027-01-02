
                ifndef _BUFFERS_RENDER_
                define _BUFFERS_RENDER_
RENDER_BUFFER_COPY macro Offset?
                LD A, (HL)                                                      ; чтение метаданных карты (xFxxFFFx)
                AND C       ; 0F000000
                OR B        ; uF000000
                LD (Adr.RenderBuffer + (Offset?)), A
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

                ; сброс состояния тумана для видимых гексагонов
                LD HL, Adr.RenderBuffer + RENDER_BUFFER_FOG
                LD B, TILEMAP_DATA_SIZE
                XOR A
.ClearFog       LD (HL), A
                INC L
                DJNZ .ClearFog

                ; инициализация 22 * 8 стобов гексагона
                LD HL, Adr.RenderBuffer + Size.RenderBuffer
                LD DE, #0101
                JP SafeFill.b176

                display " - Update render buffer:\t\t\t\t", /A, RenderBuffer, "\t= busy [ ", /D, $-RenderBuffer, " byte(s)  ]"

                endif ; ~_BUFFERS_RENDER_

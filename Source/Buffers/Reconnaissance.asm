
                ifndef _BUFFERS_RECONNAISSANCE_
                define _BUFFERS_RECONNAISSANCE_
; -----------------------------------------
; рекогносцировка по событию
; In:
;   IY - адрес структуры FEventReconnaissance
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
Reconnaissance.Event
                ; получение номера бита разведки группы
                LD A, (IY + FEventReconnaissance.Group)
                ; -----------------------------------------
                ; получение номера бита разведки группы
                ; In:
                ;   A - номер группы
                ; Out:
                ;   C - номер бита разведки
                ; Corrupt:
                ;   HL, AF
                ; -----------------------------------------
                CALL Utilities.GetFogBit

                ; чтение радиуса текущего кольца разведки
                LD A, (IY + FEventReconnaissance.Ring)

                ; чтение координат рекогносцировки
                LD DE, (IY + FEventReconnaissance.Position)
                PUSH BC                                                         ; сохранение номера бита разведки
                CALL Reconnaissance                                             ; рекогносцировка
                POP BC

                ; проверка принадлежности разведки отображаемой группе
                LD A, C
                CP MAP_META_FOG_PLAYER_1_BIT
                JR NZ, .Refresh                                                 ; переход, если разведку провела другая группа

                ; проверка настройки анимации тумана войны
                CHECK_CONFIG_FLAG_A Graphics, GRAPHICS_FOG_ANIMATION_BIT
                CALL NZ, RenderBuffer.Reveal                                    ; вызов, если анимация тумана включена

.Refresh        SET_VIEW_FLAG_A UPDATE_RENDER_BUF_BIT                           ; установка флага обновления Render-буфера

                ; ToDo: вызывает принудительно FORCED_FRAME_UPDATE_BIT
                ;       и вызывает фриз!
                JP World.SharedCode.Render.Update.Minimap                       ; обновление миникарты теневого экрана
; -----------------------------------------
; рекогносцировка
; In:
;   A  - радиус обзора в тайлах
;   C  - номер бита туман отвечающий за игрока
;   DE - координаты в тайлах (D - y, E - x)
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
Reconnaissance: ; расчёт адреса из таблицы
                ADD A, A    ; x2
                ADD A, LOW .RadiusTable
                LD L, A
                ADC A, HIGH .RadiusTable
                SUB L
                LD H, A

                ; установить номер бита игрока
                LD A, C
                ADD A, A    ; x2
                ADD A, A    ; x4
                ADD A, A    ; x8
                OR #C6      ; SET n, (HL)
                LD (.PlayerBit), A

                ; чтение адреса
                LD A, (HL)
                INC HL
                LD H, (HL)
                LD L, A

                ; проверка достижения вехней границы по оси Y 
                LD A, D         ; D - Y
                LD (.Y), A
                SUB (HL)
                JR NC, .SetNewY ; переход, если окружность не обрезается сверху
                NEG
                ADD A, L
                LD L, A
                XOR A
.SetNewY        LD D, A         ; D - новое значение Y (верхняя точка)
                INC HL

.Loop           ; чтение значения
                LD B, (HL)
                INC B
                RET Z                                                           ; выход, если #FF
                DEC B
                INC HL
                PUSH HL

                ; проверка достижения левой границы по оси X
                LD A, E         ; E - X
                SUB B
                JR NC, .SetNewX
                LD C, #00
                JR .SkipIndent_R

.SetNewX        LD C, A         ; C - новое значение X (левая точка)

                ; проверка на смещение по горизонтали, чётной/нечётной строки
                BIT 0, D
                JR NZ, .SkipIndent_R                                            ; переход, если отступ справа вначале не требуется

                ; определение растояние между хордой и центром окружности
.Y              EQU $+1
                LD A, #00
                SUB D
                RRA
                JR NC, .SkipIndent_R                                            ; переход, если отступ справа не требуется
                INC C

.SkipIndent_R   ; определение длины хорды
                LD A, (GameSession.MapSize.Width)                               ; размер какрты по горизонтали
                LD L, A
                LD A, E         ; E - X
                ADD A, B        ; B - радиус
                CP L            ; L - ширина карты
                JR C, .NotClipped
                LD A, L
                DEC A
.NotClipped     SUB C           ; C - левая точка хорды
                INC A           ; +1 тайл центр отсчёта
                LD B, A         ; В - длина хорды

                ; корректирвка длины хорды
                LD A, (.Y)
                RRA
                JR C, .SkipIndent_L                                             ; переход, если нет необходимости изменять длину хорды
                BIT 0, D
                JR Z, .SkipIndent_L                                             ; переход, если нет необходимости изменять длину хорды
                DEC B
                JR NZ, $+3      ; реультат нулевой?
                INC B

.SkipIndent_L   ; расчёт адреса метаданных
                LD L, D
                SET 6, L                    ; 6 бит отвечает за адреса карты/метаданных
                LD H, HIGH Adr.MapAdrTable
                LD A, (HL)
                SET 7, L                    ; 7 бит отвечает за младший/старший адрес
                LD H, (HL)
                ADD A, C
                LD L, A
                JR NC, $+3      ; переполнение младшего байта?
                INC H

.PlayerBit      EQU $+1
.ChordsLoop     SET 0, (HL)
                INC HL
                DJNZ .ChordsLoop

                POP HL
                
                INC D
                LD A, (GameSession.MapSize.Height)                              ; размер какрты по вертикали
                LD C, A
                LD A, D
                CP C
                JP C, .Loop

                RET

.RadiusTable    DW .Radius_0
                DW .Radius_1
                DW .Radius_2
                DW .Radius_3
                DW .Radius_4
                DW .Radius_5
                DW .Radius_6
                DW .Radius_7

                ; первое значение, смещение по оси Y от центра
                ; последующие значения смещения влево и вправо от центра, 
                ; начиная от вехней точки окружности до нижней
.Radius_0       DB 0, 0, #FF                                                    ; только гексагон героя
.Radius_1       DB 1, 1,1,1, #FF
.Radius_2       DB 2, 1,2,2,2,1, #FF
.Radius_3       DB 3, 2,2,3,3,3,2,2, #FF
.Radius_4       DB 4, 2,3,3,4,4,4,3,3,2, #FF
.Radius_5       DB 5, 3,3,4,4,5,5,5,4,4,3,3, #FF
.Radius_6       DB 6, 3,4,4,5,5,6,6,6,5,5,4,4,3, #FF
.Radius_7       DB 7, 4,4,5,5,6,6,7,7,7,6,6,5,5,4,4, #FF

; -----------------------------------------
; первичная разведка при появлении героя
; In:
;   Adr.EventBuffer - группа, координаты и радиус обзора героя
; Out:
; Corrupt:
;   HL, DE, BC, AF
; -----------------------------------------
Reconnaissance.Initial
                ; проверка принадлежности героя отображаемой группе
                LD A, (Adr.EventBuffer + FEventReconnaissance.Group)
                CALL Utilities.GetFogBit
                LD DE, (Adr.EventBuffer + FEventReconnaissance.Position)
                LD A, C
                CP MAP_META_FOG_PLAYER_1_BIT
                JR NZ, .Instant                                                 ; переход, если герой принадлежит другой группе

                ; проверка видимости центра при возврате в мир
                CALL Utilities.GetMetaArrayAdr
                BIT MAP_META_FOG_PLAYER_1_BIT, (HL)
                JR NZ, .Instant                                                 ; переход, если гексагон героя уже открыт

                ; запуск разведки с нулевого радиуса
                XOR A
                LD (Adr.EventBuffer + FEventReconnaissance.Ring), A
                LD (Adr.EventBuffer + FEventReconnaissance.Frames), A
                JR .Add

.Instant        ; восстановление полного обзора без повторного рассеивания
                LD A, (Adr.EventBuffer + FEventReconnaissance.Radius)
                JP Reconnaissance
                ; -----------------------------------------
                ; раскрытие следующего кольца по таймеру тумана
                ; -----------------------------------------
.NextRingFrame  EQU 5                                                           ; кадр текущего кольца, на котором открывается следующее
.Wave           ; проверка смены кадра рассеивания
                LD A, (Fog.TickCounter)
                DEC A
                JR NZ, .Queue                                                   ; переход, если кадр тумана ещё не сменился

                ; проверка завершения анимации предыдущего кольца
                LD A, (IY + FEventReconnaissance.Frames)
                OR A
                JR Z, .Open                                                     ; переход, если открывается гексагон героя
                DEC (IY + FEventReconnaissance.Frames)
                JR NZ, .Queue                                                   ; переход, если задержка ещё не истекла

.Open           ; проверка достижения радиуса обзора героя
                LD A, (IY + FEventReconnaissance.Ring)
                CP (IY + FEventReconnaissance.Radius)
                JP NC, Reconnaissance.Event                                     ; переход, если открывается последнее кольцо

                ; сохранение следующего кольца до обновления миникарты
                LD (IY + FEventReconnaissance.Frames), .NextRingFrame - 1       ; отсчёт с первого кадра
                INC (IY + FEventReconnaissance.Ring)
                CALL .Queue
                DEC (IY + FEventReconnaissance.Ring)
                JP Reconnaissance.Event

.Queue          ; перенос данных обработанного события для следующего прохода
                LD HL, Adr.ExtraBuffer
                LD DE, Adr.EventBuffer + FEvent
                LD BC, FEventReconnaissance - FEvent
                LDIR

.Add            ; создание события перед отрисовкой мира
                LD HL, Adr.EventBuffer
                LD (HL), EVENT_BEFORE_RENDER | EVENT_LIFETIME_ONCE
                INC L
                LD (HL), #00
                INC L
                LD (HL), Page.Page1
                LD HL, .Wave
                LD (Adr.EventBuffer + FEventReconnaissance.Super.Function), HL
                JP Event.Add
                ; -----------------------------------------
                display " - Reconnaissance:\t\t\t\t\t", /A, Reconnaissance.Event, "\t= busy [ ", /D, $-Reconnaissance.Event, " byte(s)  ]"
                endif ; ~_BUFFERS_RECONNAISSANCE_

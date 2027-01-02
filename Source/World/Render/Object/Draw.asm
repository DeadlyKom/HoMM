
                ifndef _WORLD_RENDER_OBJECT_DRAW_
                define _WORLD_RENDER_OBJECT_DRAW_
; -----------------------------------------
; отображение объектов мира и интерфейса
; In:
; Out:
; Corrupt:
; Note:
;   обход SortBuffer начинается с области Decal
;   при переполнении младшего байта адреса обход продолжается с начала SortBuffer
;   Draw.FromUI начинает обход с первого объекта интерфейса в порядке ZOrder
; -----------------------------------------
Draw:           ; расчёт количества объектов без UI
.NumUI          EQU $+1                                                         ; количество объектов UI в SortBuffer
.Num            EQU $+2                                                         ; общее количество объектов в SortBuffer
                LD BC, #0000                                                    ; B - общее количество объектов, C - количество объектов UI
                LD A, B
                SUB C
                RET Z                                                           ; выход, если нет объектов без UI

                ; начало обхода с первой декали
                LD B, A
                LD A, (AddObjects.OffsetDecal)                                  ; смещение начала области Decal
.Start          LD D, HIGH Adr.SortBuffer                                       ; старший байт адреса SortBuffer
                LD E, A                                                         ; адрес первого элемента списка

.Loop           ; чтение адреса объекта
                LD A, (DE)
                LD IYL, A
                INC E
                LD A, (DE)
                LD IYH, A
                INC E

                PUSH BC
                SET_PAGE_OBJECT                                                 ; включить страницу работы с объектами

                ; проверка видимости объекта по положению в гексагонах
                OR A                                                            ; сброс флага переполнения перед условной проверкой
                BIT OBJECT_SELF_CALCULATED_POSITION_BIT, (IY + FObject.FastFlags)
                CALL Z, IsVisible                                               ; проверка видимости объекта
                JR C, .NextObject                                               ; переход, если объект не виден

.CheckRefresh   ; проверка флага обновления объекта
                BIT OBJECT_DIRTY_BIT, (IY + FObject.FastFlags)
                JR Z, .ForcedVisibility                                         ; переход, если флаг не установлен,
                                                                                ; но необходимо проверить обновление screen block'а или принудительное обновление
                RES OBJECT_DIRTY_BIT, (IY + FObject.FastFlags)                  ; сброс флага

.NeedRefresh    PUSH DE
                ; расчёт положения объекта относительно верхнего левого видимого края
                BIT OBJECT_SELF_CALCULATED_POSITION_BIT, (IY + FObject.FastFlags)
                CALL Z, Utilities.TransformToScr.Store

                ; сброс временного bound перед отображением объекта
                XOR A
                LD (IY + FObject.Bound.Size.Width), A
                LD (GameState.SpriteBound + FSpriteBound.Size.Width), A

                ; определение способа отображения объекта
                LD A, (IY + FObjectDefaultSettings.Class)
                AND OBJECT_CLASS_MASK

                ; ловушка
                ifdef _DEBUG
                CP OBJECT_CLASS_MAX
                DEBUG_BREAK_POINT_NC                                            ; ошибка, нет такого объекта
                endif

                PUSH IY                                                         ; сохранение адреса обрабатываемого объекта
                LD HL, .JumpTable
                LD IX, Draw.SpriteClipping
                CALL Func.JumpTable
                POP IY                                                          ; восстановление адреса обрабатываемого объекта
                JR NC, .Clipped                                                 ; переход, если спрайт отсечён
                
                SET_PAGE_OBJECT                                                 ; включить страницу работы с объектами

                ; bound самостоятельно рассчитываемого объекта обновляется внутри его Draw
                BIT OBJECT_SELF_CALCULATED_POSITION_BIT, (IY + FObject.FastFlags)
                CALL Z, .StoreBound

                ; отметка screen block'ов фактически отображённого объекта
                CALL BoundScreenBlock.Mark

.Clipped        ; восстановление адреса обхода SortBuffer
                POP DE
.NextObject     POP BC
                DJNZ .Loop
.RET            RET

.FromUI         ; проверка наличия объектов интерфейса
                LD A, (.NumUI)
                OR A
                RET Z                                                           ; выход, если объекты интерфейса отсутствуют

                ; начало обхода с первого объекта интерфейса
                LD B, A
                LD A, (AddObjects.OffsetUI)                                     ; смещение начала области UI
                JR .Start

.ForcedVisibility; проверка флага принудительного обновления кадра
                CHECK_VIEW_FLAG FORCED_FRAME_UPDATE_BIT
                JR NZ, .NeedRefresh                                             ; переход, если требуется принудительное обновление

                ; проверка обновления screen block'а
                PUSH DE
                CALL BoundScreenBlock.Intersects
                POP DE
                JR C, .NeedRefresh                                              ; переход, если screen block обновляется, необходимо обновить и объект
                JR .NextObject                                                  ; переход, если screen block не обновляется
; -----------------------------------------
; сохранение рассчитанного bound спрайта в объекте
; In:
;   IY - адрес структуры объекта (FObject)
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу работы с объектами (страница 0)
; -----------------------------------------
.StoreBound     SET_REGISTER DE, IY
                LD HL, FObject.Bound
                ADD HL, DE
                EX DE, HL                                                       ; DE - адрес FObject.Bound
                LD HL, GameState.SpriteBound                                    ; HL - адрес временного bound
                LDI
                LDI
                LDI
                LDI
                RET

.JumpTable      DW Character.Draw                                               ; OBJECT_CLASS_CHARACTER
                DW Character.Draw                                               ; OBJECT_CLASS_CHARACTER_AI
                DW Simple.Draw                                                  ; OBJECT_CLASS_CONSTRUCTION
                DW .RET                                                         ; OBJECT_CLASS_PROPS
                DW .RET                                                         ; OBJECT_CLASS_INTERACTION
                DW .RET                                                         ; OBJECT_CLASS_PARTICLE
                DW Decal.Draw                                                   ; OBJECT_CLASS_DECAL
                DW UI.Draw                                                      ; OBJECT_CLASS_UI

                endif ; ~_WORLD_RENDER_OBJECT_DRAW_


                ifndef _MODULE_COMBAT_UTILITIES_GET_POS_BY_MOUSE_
                define _MODULE_COMBAT_UTILITIES_GET_POS_BY_MOUSE_
; -----------------------------------------
; определение экранного положения гексагона "поля боя" под курсором
; In:
; Out:
;   BC - координаты гексагона под курсором (B - y, C - x)
;   флаг переполнения установлен, если курсор попал в гексагон
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   при нулевых смещениях координаты указывают на левый верхний угол гексагона
;   при попадании в два гексагона выбирается гексагон нижнего ряда
; -----------------------------------------
GetPosByMouse:  ; чтение экранных координат мыши
                LD DE, (Mouse.Position)

                ; проверка вертикальных границ поля
                LD A, D
                SUB .FirstY
                CCF                                                             ; предсброс флага переполнения
                RET NC                                                          ; выход, если курсор выше поля
                CP .FieldHeight
                RET NC                                                          ; выход, если курсор ниже поля

                ; расчёт номера ряда и вертикального смещения внутри него
                LD C, A
                AND COMBAT_HEXTILE_STEP_Y - 1
                LD B, A
                LD A, C
                RRCA
                RRCA
                RRCA
                RRCA
                AND #0F
                LD C, A

                ; проверка попадания в рассчитанный ряд
                CP MAX_COMBAT_HEX_Y
                JR NC, .Previous                                                ; переход, если остался только нижний скос последнего ряда
                PUSH BC
                CALL .CheckRow
                POP HL
                RET C                                                           ; выход, если курсор попал в гексагон рассчитанного ряда

                ; восстановление номера ряда и вертикального смещения
                LD B, H
                LD C, L

.Previous       ; проверка наложения на предыдущий ряд
                LD A, B
                CP COMBAT_HEXTILE_BASE_SIZE_Y - COMBAT_HEXTILE_STEP_Y
                RET NC                                                          ; выход, если предыдущий ряд не доходит до курсора
                LD A, C
                OR A
                RET Z                                                           ; выход, если предыдущего ряда нет

                ; расчёт номера и вертикального смещения для предыдущего ряда
                DEC C
                LD A, B
                ADD A, COMBAT_HEXTILE_STEP_Y
                LD B, A

.CheckRow       ; выбор начала и ширины ряда по его чётности
                LD H, .FirstX
                LD L, COMBAT_HEXTILE_SIZE_X * MAX_COMBAT_HEX_X
                BIT 0, C
                JR Z, .CheckX                                                   ; переход, если ряд чётный
                LD H, .FirstX + COMBAT_HEXTILE_STEP_X
                LD L, COMBAT_HEXTILE_SIZE_X * MAX_COMBAT_HEX_X - COMBAT_HEXTILE_SIZE_X

.CheckX         ; проверка горизонтальных границ ряда
                LD A, E
                SUB H
                CCF                                                             ; предсброс флага переполнения
                RET NC                                                          ; выход, если курсор левее ряда
                CP L
                RET NC                                                          ; выход, если курсор правее ряда

                ; расчёт горизонтального смещения внутри гексагона
.Column         CP COMBAT_HEXTILE_SIZE_X
                JR C, .CheckEdge                                                ; переход, если найдено смещение внутри гексагона
                SUB COMBAT_HEXTILE_SIZE_X
                JR .Column

.CheckEdge      ; расчёт расстояния до ближайшей верхней или нижней грани
                LD L, A
                LD A, B
                CP COMBAT_HEXTILE_BASE_SIZE_Y >> 1
                JR C, .CheckSlope                                               ; переход, если курсор в верхней половине гексагона
                LD A, COMBAT_HEXTILE_BASE_SIZE_Y - 1
                SUB B

.CheckSlope     ; проверка попадания в область скоса
                CP .SlopeRows
                JR NC, .Hit                                                     ; переход, если курсор между верхним и нижним скосами

                ; расчёт отступа от боковых краёв внутри скоса
                LD H, A
                LD A, .SlopeRows
                SUB H
                ADD A, A    ; x2
                LD H, A

                ; проверка попадания между наклонными краями
                LD A, L
                CP H
                CCF
                RET NC                                                          ; высход, если курсор левее скоса
                LD A, COMBAT_HEXTILE_SIZE_X - 1
                SUB L
                CP H
                CCF                                                             ; предсброс флага переполнения
                RET NC                                                          ; выход,если курсор правее скоса

.Hit            ; расчёт экранных координат точки привязки курсора
                LD A, D
                SUB B
                ADD A, .OffsetY
                LD B, A
                LD A, E
                SUB L
                ADD A, .OffsetX
                LD C, A
                SCF                                                             ; флаг, курсор попал в гексагон
                RET

.FirstX         EQU COMBAT_HEX_START_X - 8                                      ; координата левого края первого гексагона в пикселях
.FirstY         EQU COMBAT_HEX_START_Y - 1                                      ; координата верхнего края первого гексагона в пикселях
.FieldHeight    EQU (MAX_COMBAT_HEX_Y - 1) * COMBAT_HEXTILE_STEP_Y + \
                    COMBAT_HEXTILE_BASE_SIZE_Y                                  ; высота поля в пикселях с учётом полного последнего ряда
.SlopeRows      EQU 5                                                           ; высота каждого из верхнего и нижнего скосов гексагона в пикселях
.OffsetX        EQU #00                                                         ; смещение точки привязки курсора вправо в пикселях
.OffsetY        EQU #00                                                         ; смещение точки привязки курсора вниз в пикселях

                endif ; ~_MODULE_COMBAT_UTILITIES_GET_POS_BY_MOUSE_


                ifndef _MODULE_COMBAT_UTILITIES_BOUND_SCREEN_BLOCK_
                define _MODULE_COMBAT_UTILITIES_BOUND_SCREEN_BLOCK_

                module BoundScrBlock
; -----------------------------------------
; рассчитать экранные блоки, пересекаемые bound объекта
; In:
;   IY - адрес FObject, доступного при включённой странице модуля "сражения"
; Out:
;   HL - адрес первого байта начального ряда в Combat.Adr.ScreenBlock
;   DE - маска столбцов (D - столбцы 8–15, E - столбцы 0–7)
;   B  - количество рядов
;   флаг, перенос установлен, если ширина и высота bound объекта отличны от нуля
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
;   FObject.Bound содержит видимую часть спрайта в пикселях
;   экран разбит на 16x12 блоков размером 2x2 знакоместа
;   Combat.Adr.ScreenBlock хранит по два байта на ряд:
;       первый байт  - столбцы 0–7
;       второй байт  - столбцы 8–15
;   младший бит каждого байта соответствует крайнему левому блоку из восьми
;   таблица масок столбцов содержит 256 масок по два байта
; -----------------------------------------
Calculate:      ; проверка ширины bound объекта
                LD A, (IY + FObject.Bound + FSpriteBound.Size.Width)
                OR A
                RET Z                                                           ; выход, если ширина bound равна нулю

                ; расчёт номера правого столбца по последнему пикселю bound объекта
                DEC A
                LD C, A
                LD A, (IY + FObject.Bound + FSpriteBound.Location.X)
                LD E, A
                ADD A, C
                RRCA
                RRCA
                RRCA
                RRCA
                AND #0F
                LD C, A                                                         ; номер правого столбца

                ; расчёт индекса маски столбцов
                ; index = left * 16 + right
                LD A, E
                AND #F0
                OR C
                LD C, A

                ; проверка высоты bound объекта
                LD A, (IY + FObject.Bound + FSpriteBound.Size.Height)
                OR A
                RET Z                                                           ; выход, если высота bound равна нулю

                ; расчёт номера последнего ряда
                DEC A
                LD E, A
                LD A, (IY + FObject.Bound + FSpriteBound.Location.Y)
                LD D, A
                ADD A, E
                RRCA
                RRCA
                RRCA
                RRCA
                AND #0F
                LD B, A                                                         ; номер последнего ряда

                ; расчёт номера начального ряда
                LD A, D
                RRCA
                RRCA
                RRCA
                RRCA
                AND #0F
                LD E, A                                                         ; номер начального ряда

                ; расчёт количества рядов, пересекаемых bound объекта
                LD A, B
                SUB E
                INC A
                LD B, A

.Blocks         EQU $                                                           ; дополнительная точка входа, E - номер начального ряда, B - количество рядов, C - индекс маски столбцов
                ; расчёт адреса начального ряда в Combat.Adr.ScreenBlock
                LD A, E
                ADD A, A    ; x2
                LD E, A
                LD D, #00
                LD HL, Combat.Adr.ScreenBlock
                ADD HL, DE

                ; расчёт адреса маски столбцов
                PUSH HL                                                         ; сохранение адреса начального ряда
                LD L, C
                LD H, #00
                ADD HL, HL  ; x2
.ColumnMasks    EQU $+1
                LD DE, #0000                                                    ; адрес таблицы масок столбцов
                ADD HL, DE

                ; чтение маски столбцов для всех рядов bound объекта
                LD E, (HL)
                INC HL
                LD D, (HL)
                POP HL                                                          ; восстановление адреса начального ряда
                SCF                                                             ; флаг, bound объекта определён
                RET
; -----------------------------------------
; проверить пересечение bound объекта с отмеченными экранными блоками
; In:
;   IY - адрес FObject, доступного при включённой странице модуля "сражения"
; Out:
;   флаг, перенос установлен, если под объектом есть хотя бы один отмеченный блок
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
; -----------------------------------------
Intersects:     ; расчёт маски столбцов и диапазона рядов под объектом
                CALL Calculate
                RET NC                                                          ; выход, если bound объекта не определён

.Blocks         EQU $                                                           ; точка входа для проверки пересечения с заранее рассчитанной маской столбцов
.RowLoop        ; проверка отмеченных блоков в столбцах 0–7
                LD A, E
                AND (HL)
                JR NZ, .Found                                                   ; переход, если в левой половине ряда найден отмеченный блок под объектом
                INC HL

                ; проверка отмеченных блоков в столбцах 8–15
                LD A, D
                AND (HL)
                JR NZ, .Found                                                   ; переход, если в правой половине ряда найден отмеченный блок под объектом
                INC HL
                DJNZ .RowLoop
                RET

.Found          SCF                                                             ; флаг, bound объекта пересекает отмеченный блок
                RET
; -----------------------------------------
; отметить экранные блоки, пересекаемые bound объекта
; In:
;   IY - адрес FObject, доступного при включённой странице модуля "сражения"
; Out:
;   в Combat.Adr.ScreenBlock отмечены все блоки под объектом
;   при отметке блоков устанавливается флаг обновления "поля боя" (ML_UPDATE)
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ необходимо включить страницу модуля "сражения"
; -----------------------------------------
Mark:           ; расчёт маски столбцов и диапазона рядов под объектом
                CALL Calculate
                RET NC                                                          ; выход, если bound объекта не определён

.Blocks         EQU $                                                           ; точка входа для отметки блоков с заранее рассчитанной маской столбцов
.RowLoop        ; добавление отметок объекта в столбцы 0–7
                LD A, E
                OR (HL)
                LD (HL), A
                INC HL

                ; добавление отметок объекта в столбцы 8–15
                LD A, D
                OR (HL)
                LD (HL), A
                INC HL
                DJNZ .RowLoop

                ; запрос перерисовки отмеченных блоков "поля боя"
                SET_MAIN_FLAG ML_UPDATE_BIT
                RET

                display " - Object bound screen block:\t\t\t\t\t\t= busy [ ", /D, $-Calculate, " byte(s) ]"
                endmodule

                endif ; ~_MODULE_COMBAT_UTILITIES_BOUND_SCREEN_BLOCK_

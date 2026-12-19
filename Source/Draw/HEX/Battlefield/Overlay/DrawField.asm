                ifndef _DRAW_HEX_BATTLEFIELD_FIELD_OVERLAY_
                define _DRAW_HEX_BATTLEFIELD_FIELD_OVERLAY_
; -----------------------------------------
; наложение гексагонов "поля боя" из RenderBuffer
; In:
;   DE - адрес таблицы экранных адресов, выровненный на 256 байт
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', IX, IY
; Note:
; -----------------------------------------
DrawField:      ; проверка наличия записей в списке
                LD HL, Adr.RenderBuffer
                LD A, (HL)
                OR A
                RET Z                                                           ; выход, если список пуст

                ; подготовка счётчика, таблицы и функций вывода
                LD B, A
                LD A, D
                LD (.TableAdrH), A
                LD IX, Hex
                LD IY, HexShift
                INC L                                                           ; переход к первой записи

.DrawLoop       ; чтение номера позиции
                LD A, (HL)
                INC L                                                           ; переход к ID спрайта
                EXX

                ; чтение экранного адреса по номеру позиции
                ADD A, A    ; x2
                LD L, A
.TableAdrH      EQU $+1
                LD H, #00
                LD E, (HL)
                INC L
                LD D, (HL)

                ; чтение ID спрайта
                EXX
                LD A, (HL)
                INC L                                                           ; переход к следующей записи
                EXX

                ; наложение гексагона
                CALL .DrawHex
                EXX
                DJNZ .DrawLoop

                RET

.DrawHex        ; -----------------------------------------
                ; расчёт адреса пары спрайтов, адрес массива + ID × 130
                ; порядок данных в паре:
                ;   - обычный спрайт,   58 байт пикселей
                ;   - смещённый спрайт, 72 байта пикселей
                ; -----------------------------------------
                
                ; расчёт смещения до пары спрайтов для ID 0–63
                LD B, A
                ADD A, A    ; x2
                ADD A, A    ; x4
                SRL B       ; флаг, установлен при нечётном ID
                RRA         ; младший байт ID × 130
                LD C, A     ; BC = ID × 130

                ; проверка чётности ряда по экранному адресу
                BIT 6, E
                JR NZ, .Shift                                                   ; переход, если ряд нечётный

                ; расчёт адреса обычного спрайта
.HextileSprAdr  EQU $+1                                                         ; адрес первого обычного спрайта
                LD HL, #0000
                ADD HL, BC
                JP (IX)

.Shift          ; расчёт адреса смещённого спрайта
.ShiftSprAdr    EQU $+1                                                         ; адрес первого смещённого спрайта
                LD HL, #0000
                ADD HL, BC
                JP (IY)

                endif ; ~ _DRAW_HEX_BATTLEFIELD_FIELD_OVERLAY_

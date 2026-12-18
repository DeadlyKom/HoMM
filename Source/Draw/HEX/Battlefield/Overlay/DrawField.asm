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
                
                ; расчёт адреса массива + ID × 128
                LD H, #00
                LD L, A

.HextileSprAdrH EQU $+1                                                         ; старший байт адреса массива спрайтов со сдвигом влево на 1
                ADD A, #00
                CCF
                RRA
                LD B, A

                ; проверка чётности ряда с сохранением переноса для RR C
                BIT 6, E
                JR NZ, .Shift                                                   ; переход, если ряд нечётный

                ; расчёт адреса обычного спрайта
                LD C, #00
                RR C        ; адрес массива + ID × 128
                ADD HL, HL  ; ID × 2
                ADD HL, BC  ; адрес массива + ID × 130
                JP (IX)

.Shift          ; расчёт адреса смещённого спрайта
                LD C, #74
                RR C        ; адрес массива + ID × 128 + 58
                ADD HL, HL  ; ID × 2
                ADD HL, BC  ; адрес массива + ID × 130 + 58
                JP (IY)

                endif ; ~ _DRAW_HEX_BATTLEFIELD_FIELD_OVERLAY_

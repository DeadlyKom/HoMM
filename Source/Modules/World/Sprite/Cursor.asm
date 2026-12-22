
                ifndef _MODULE_WORLD_SPRITE_CURSOR_
                define _MODULE_WORLD_SPRITE_CURSOR_

                module Cursor
; -----------------------------------------
; загрузка и инициализация спрайтов курсора
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
Load:           LD A, ASSETS_ID_CURSOR_PACK
                LD HL, Cursor.Indexes
                LD DE, .HashSequence
                CALL World.Sprite.Load

                ; сохранение идентификаторов спрайтов в таблице состояний курсора
                LD A, (Cursor.Indexes.Idle)
                LD (Cursor.Idle.SpriteID), A

                LD A, (Cursor.Indexes.Click)
                LD (Cursor.Click.SpriteID), A
                JP Cursor.Initialize                                            ; инициализация состояния курсора

; ⚠️ ВАЖНО ⚠️
;   количество хешей и размер массива Cursor.Indexes должны точно
;   соответствовать количеству FGraphicHeader в пакете ASSETS_ID_CURSOR_PACK
.HashSequence
                lua allpass
                Hash16("Idle")
                Hash16("Click")
                endlua

Cursor.Indexes  ; индексы спрайтов в буфере спрайтов (Adr.SpriteInfoBuffer)
.Idle           DB #00                                                          ; "Idle"
.Click          DB #00                                                          ; "Click"

                display " - Sprite initialize cursor:\t\t\t\t", /A, Load, "\t= busy [ ", /D, $-Load, " byte(s)  ]"
                endmodule

                endif ; ~ _MODULE_WORLD_SPRITE_CURSOR_

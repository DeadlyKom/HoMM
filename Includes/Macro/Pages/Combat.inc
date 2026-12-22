                ifndef _MACRO_PAGE_COMBAT_
                define _MACRO_PAGE_COMBAT_
; -----------------------------------------
; включить страницу буфера экрана "поля боя"
; In:
; Out:
; Corrupt:
;   BC, AF
; -----------------------------------------
SET_BUFFER_PAGE_SCREEN_BATTLEFIELD macro
                LD A, (Combat.States.Battlefield.ScreenBuffer.Page)
                SET_PAGE_A
                endm

                endif ; ~_MACRO_PAGE_COMBAT_

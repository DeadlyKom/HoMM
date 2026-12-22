                ifndef _MACRO_PAGE_SESSION_
                define _MACRO_PAGE_SESSION_
; -----------------------------------------
; включить страницу загруженной карты
; In:
; Out:
; Corrupt:
;   BC, AF
; -----------------------------------------
SET_PAGE_LOADED_MAP macro
                CALL Session.SharedCode.SetPageLoadedMap
                endm
; -----------------------------------------
; включить страницу загруженной карты с выходом из процедуры
; In:
; Out:
; Corrupt:
;   BC, AF
; -----------------------------------------
JP_SET_PAGE_LOADED_MAP macro
                JP Session.SharedCode.SetPageLoadedMap
                endm
; -----------------------------------------
; получить номер страницы загруженной карты
; In:
; Out:
;   A - номер страницы загруженной карты
; Corrupt:
; -----------------------------------------
GET_PAGE_LOADED_MAP macro
                LD A, (Session.SharedCode.SetPageLoadedMap.LoadedMapPage)
                endm

                endif ; ~_MACRO_PAGE_SESSION_

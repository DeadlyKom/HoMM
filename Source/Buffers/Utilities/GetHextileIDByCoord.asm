
                ifndef _BUFFERS_GET_HEXTILE_ID_
                define _BUFFERS_GET_HEXTILE_ID_
; -----------------------------------------
; определение индекса Render-буфера по координатам гексагона (обёртка)
; In:
;   DE' - координаты гексагона под курсором (D - y, E - x)
; Out:
;   A'  - идентификатор гексагона в координатах
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
GetHextileID.ByCoord.Wrap
                EXX
                CALL GetHextileID.ByCoord
                EX AF, AF'
                RET
; -----------------------------------------
; получение идентификатора гексагона по координатам
; In:
;   DE - координаты гексагона под курсором (D - y, E - x)
; Out:
;   A  - идентификатор гексагона в координатах
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
GetHextileID.ByCoord
                CALL GetMapArrayAdr                                             ; определение адреса карты по координатам
                LD A, (HL)
                RET
                display " - Get hextile ID:\t\t\t\t\t", /A, GetHextileID.ByCoord.Wrap, "\t= busy [ ", /D, $-GetHextileID.ByCoord.Wrap, " byte(s)  ]"

                endif ; ~_BUFFERS_GET_HEXTILE_ID_

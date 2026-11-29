
                ifndef _BUFFERS_GET_SURFACE_
                define _BUFFERS_GET_SURFACE_
GetSurface:
; -----------------------------------------
; получение данных поверхности по координатам гексагона
; In:
;   DE - координаты гексагона (D - y, E - x)
; Out:
;   D  - свойство поверхности (FMapSurface.Property)
;   E  - проходимость поверхности (FMapSurface.Passability)
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
.ByCoord        ; расчёт адреса таблицы
                CALL GetHextileID.ByCoord                                       ; получение идентификатора гексагона
                LD H, HIGH Adr.SurfPassability
                LD L, A
                
                ; чтение данных поверхности
                LD E, (HL)                                                      ; FMapSurface.Passability
                INC H
                LD D, (HL)                                                      ; FMapSurface.Property
                RET
; -----------------------------------------
; получение стоимости перемещения по координатам гексагона (обёртка)
; In:
;   DE - координаты гексагона под объектом (D - y, E - x)
; Out:
;   A' - базовая стоимость DDA-шага для поверхности
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
.StepCost.ByCoord.Wrap
                CALL GetSurface.StepCost.ByCoord
                EX AF, AF'
                RET
; -----------------------------------------
; получение стоимости перемещения по координатам гексагона
; In:
;   DE - координаты гексагона под объектом (D - y, E - x)
; Out:
;   A  - базовая стоимость DDA-шага для поверхности
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
.StepCost.ByCoord ; получение идентификатора гексагона для выбора свойства
                CALL GetHextileID.ByCoord
                LD L, A
                LD H, HIGH Adr.SurfPassability
                LD A, (HL)
                AND SURFACE_STEP_COST_MASK
                RET
; -----------------------------------------
; получение свойства поверхности по координатам гексагона (обёртка)
; In:
;   DE' - координаты гексагона (D - y, E - x)
; Out:
;   A'  - полный байт FMapSurface.Property
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
.Property.Wrap  ; передача координат в основной набор регистров
                EXX
                CALL GetSurface.Property
                EX AF, AF'
                RET
; -----------------------------------------
; получение свойства поверхности по координатам гексагона
; In:
;   DE - координаты гексагона (D - y, E - x)
; Out:
;   A  - полный байт FMapSurface.Property
; Corrupt:
;   HL, AF
; Note:
;   ℹ️ код расположен в странице 1
; -----------------------------------------
.Property       ; получение идентификатора гексагона для выбора свойства
                CALL GetHextileID.ByCoord

                ; получение полного свойства по идентификатору гексагона
                LD L, A
                LD H, HIGH Adr.SurfProperty
                LD A, (HL)
                RET
                display " - Get surface:\t\t\t\t\t", /A, GetSurface, "\t= busy [ ", /D, $-GetSurface, " byte(s)  ]"

                endif ; ~_BUFFERS_GET_SURFACE_

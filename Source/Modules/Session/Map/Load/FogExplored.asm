
                ifndef _MODULE_SESSION_MAP_LOAD_FOG_EXPLORED_
                define _MODULE_SESSION_MAP_LOAD_FOG_EXPLORED_
; -----------------------------------------
; загрузка графики границы тумана и рассеивания
; In:
; Out:
;   включена страница загруженного ресурса
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   нулевое смещение означает отсутствие графики столбца
; -----------------------------------------
FogExplored:    SET_PAGE_ASSETS                                                 ; включить страницу расположения менеджера ресурсов
                LOAD_ASSETS ASSETS_ID_HEX_FOG_EXPLORED

                ; сохранение страницы и адреса графики тумана
                SAVE_ASSETS_PAGE Kernel.Hex.FogByDL.Page                        ; сохранение страницы загруженного ресурса
                SAVE_ASSETS_ADDRESS Kernel.Hex.FogByDL.Address                  ; сохранение адреса загруженного ресурса

                ; подготовка к корректировке смещений столбцов Idle и Recon
                PUSH HL
                POP IX                                                          ; адрес первого смещения
                EX DE, HL                                                       ; адрес загруженного ресурса
                LD BC, (Graphics.Hexagon.World.Fog.Explored.Columns - Graphics.Hexagon.World.Fog.Explored.Idle) / FOG_OFFSET_SIZE

.FogColumn      ; проверка наличия графики столбца
                LD HL, (IX + 0)
                LD A, L
                OR H
                JR Z, .NextFogColumn                                            ; переход, если столбец отсутствует

                ; преобразование смещения столбца в абсолютный адрес
                ADD HL, DE
                RET C                                                           ; выход, если таблицы уже содержат абсолютные адреса
                LD (IX + 0), HL

.NextFogColumn  ; переход к следующему смещению столбца
                INC IX
                INC IX
                DEC BC

                ; проверка окончания таблиц границы тумана и рассеивания
                LD A, B
                OR C
                JR NZ, .FogColumn                                               ; переход, если остались смещения столбцов
                RET
                display " - Load explored fog:\t\t\t\t\t", /A, FogExplored, "\t= busy [ ", /D, $-FogExplored, " byte(s)  ]"

                endif ; ~_MODULE_SESSION_MAP_LOAD_FOG_EXPLORED_

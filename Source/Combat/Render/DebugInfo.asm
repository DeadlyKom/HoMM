
                ifndef _COMBAT_RENDER_DEBUG_INFO_
                define _COMBAT_RENDER_DEBUG_INFO_
; -----------------------------------------
; отладочное отображение информации о "сражении"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
DebugInfo:      ifdef DEBUG_INFO_COMBAT_COORDINATES
                CALL .Coordinates
                endif
                RET
; -----------------------------------------
; отображение координат гексагона под курсором
; -----------------------------------------
                ifdef DEBUG_INFO_COMBAT_COORDINATES
.Coordinates    ; определение позиции гексагона под курсором
                SET_MODULE_PAGE_Combat                                          ; включение страницы модуля "сражения"
                CALL Combat.Utilities.GetPosByMouse
                JR C, .Screen                                                   ; переход, если курсор попал в гексагон

                LD BC, #FFFF                                                    ; значение для курсора за пределами поля

.Screen         ; восстановление страницы теневого экрана с сохранением координат
                PUSH BC
                SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                POP BC

                ; проверка изменения отображаемых координат
.LastPosition   EQU $+1                                                         ; последние выведенные координаты
                LD HL, #FFFF
                OR A
                SBC HL, BC
                RET Z                                                           ; выход, если отображаемые координаты не изменились
                LD (.LastPosition), BC                                          ; сохранение координат перед выводом

                ; настройка цвета и позиции вывода
                SET_REG_ATTR_IPB A, WHITE, BLACK, 0
                CALL Console.SetAttribute
                SCREEN_ADR_REG HL, SCR_ADR_BASE, 0, 184
                CALL Console.SetScreenAdr

                ; гексагон под курсором
                LD A, (.LastPosition)
                CALL Console.DrawByte
                LD A, (.LastPosition + 1)
                JP Console.DrawByte
                endif

                endif ; ~_COMBAT_RENDER_DEBUG_INFO_

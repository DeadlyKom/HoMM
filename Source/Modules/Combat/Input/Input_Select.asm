
                ifndef _MODULE_COMBAT_INPUT_SELECT_
                define _MODULE_COMBAT_INPUT_SELECT_
; -----------------------------------------
; событие ввода - "выбор"
; In:
; Out:
;   в GameState.Input.Value установлен SELECT_KEY_BIT
; Corrupt:
;   HL
; Note:
;   ℹ️ код расположен в модуле "сражения"
;   боевые действия пока отсутствуют
; -----------------------------------------
Input.Select    ; установка флага, нажатие "выбор"
                LD HL, GameState.Input.Value
                SET SELECT_KEY_BIT, (HL)
                RET

                endif ; ~_MODULE_COMBAT_INPUT_SELECT_

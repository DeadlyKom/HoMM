
                ifndef _CONST_INPUT_MOVEMENT_
                define _CONST_INPUT_MOVEMENT_
; -----------------------------------------
;   флаги клавиш и направлений движения
; -----------------------------------------
MENU_KEY_BIT            EQU 0x07                                                ; флаг, нажатия клавиши "меню/пауза"
ESC_KEY_BIT             EQU 0x06                                                ; флаг, нажатия клавиши "выход"
SELECT_KEY_BIT          EQU 0x05                                                ; флаг, нажатия клавиши "выбор"
ACCELERATE_CURSOR_BIT   EQU 0x04                                                ; флаг, нажата клавиша ускорения курсора
MOVEMENT_LEFT_BIT       EQU 0x03                                                ; флаг, нажатия клавиши влево
MOVEMENT_RIGHT_BIT      EQU 0x02                                                ; флаг, нажатия клавиши вправо
MOVEMENT_UP_BIT         EQU 0x01                                                ; флаг, нажатия клавиши вверх
MOVEMENT_DOWN_BIT       EQU 0x00                                                ; флаг, нажатия клавиши вниз

MENU_KEY                EQU 1 << MENU_KEY_BIT
ESC_KEY                 EQU 1 << ESC_KEY_BIT
SELECT_KEY              EQU 1 << SELECT_KEY_BIT
ACCELERATE_CURSOR       EQU 1 << ACCELERATE_CURSOR_BIT
KEY_MASK                EQU 1 << MENU_KEY_BIT      | 1 << ESC_KEY_BIT | \
                            1 << SELECT_KEY_BIT    | 1 << ACCELERATE_CURSOR_BIT
MOVEMENT_MASK           EQU 1 << MOVEMENT_LEFT_BIT | 1 << MOVEMENT_RIGHT_BIT | \
                            1 << MOVEMENT_UP_BIT   | 1 << MOVEMENT_DOWN_BIT

; -----------------------------------------
;   флаги горячих клавиш
; -----------------------------------------
NEXT_HOTKEY_BIT         EQU 0x03                                                ; флаг, клавиша перехода к следующему
PREVIOUS_HOTKEY_BIT     EQU 0x02                                                ; флаг, клавиша перехода к предыдущему
SUSPEND_HOTKEY_BIT      EQU 0x01                                                ; флаг, клавиша режима "остановки времени"
SPELLBOOK_HOTKEY_BIT    EQU 0x00                                                ; флаг, клавиша "книга заклинаний"

NEXT_HOTKEY             EQU 1 << NEXT_HOTKEY_BIT
PREVIOUS_HOTKEY         EQU 1 << PREVIOUS_HOTKEY_BIT
SUSPEND_HOTKEY          EQU 1 << SUSPEND_HOTKEY_BIT
SPELLBOOK_HOTKEY        EQU 1 << SPELLBOOK_HOTKEY_BIT

                endif ; ~_CONST_INPUT_MOVEMENT_

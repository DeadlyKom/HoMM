                ifndef _MACRO_GAME_CONFIG_OPTIONS_
                define _MACRO_GAME_CONFIG_OPTIONS_
; -----------------------------------------
; адрес флагов раздела игровых настроек в HL
; In:
;   Section? - раздел игровых настроек
; Out:
; Corrupt:
; -----------------------------------------
CONFIG_FLAGS    macro Section?
                LD HL, GameConfig.Options. _ Section? _ .Flags
                endm
; -----------------------------------------
; чтение флагов раздела игровых настроек в аккумулятор
; In:
;   Section? - раздел игровых настроек
; Out:
; Corrupt:
; -----------------------------------------
CONFIG_FLAGS_A  macro Section?
                LD A, (GameConfig.Options. _ Section? _ .Flags)
                endm
; -----------------------------------------
; проверка флага раздела игровых настроек
; In:
;   Section? - раздел игровых настроек
;   FlagBit? - номер бита в разделе
; Out:
; Corrupt:
; -----------------------------------------
CHECK_CONFIG_FLAG macro Section?, FlagBit?
                CONFIG_FLAGS Section?
                CHECK_FLAG (FlagBit?)
                endm
; -----------------------------------------
; проверка флага раздела игровых настроек через аккумулятор
; In:
;   Section? - раздел игровых настроек
;   FlagBit? - номер бита в разделе
; Out:
; Corrupt:
; -----------------------------------------
CHECK_CONFIG_FLAG_A macro Section?, FlagBit?
                CONFIG_FLAGS_A Section?
                CHECK_FLAG_A (FlagBit?)
                endm
; -----------------------------------------
; установка флага раздела игровых настроек
; In:
;   Section? - раздел игровых настроек
;   FlagBit? - номер бита в разделе
; Out:
; Corrupt:
; -----------------------------------------
SET_CONFIG_FLAG macro Section?, FlagBit?
                CONFIG_FLAGS Section?
                SET_FLAG (FlagBit?)
                endm
; -----------------------------------------
; сброс флага раздела игровых настроек
; In:
;   Section? - раздел игровых настроек
;   FlagBit? - номер бита в разделе
; Out:
; Corrupt:
; -----------------------------------------
RES_CONFIG_FLAG macro Section?, FlagBit?
                CONFIG_FLAGS Section?
                RES_FLAG (FlagBit?)
                endm
; -----------------------------------------
; переключение флага раздела игровых настроек
; In:
;   Section? - раздел игровых настроек
;   FlagBit? - номер бита в разделе
; Out:
; Corrupt:
; -----------------------------------------
SWAP_CONFIG_FLAG macro Section?, FlagBit?
                CONFIG_FLAGS Section?
                SWAP_FLAG (FlagBit?)
                endm

                endif ; ~_MACRO_GAME_CONFIG_OPTIONS_

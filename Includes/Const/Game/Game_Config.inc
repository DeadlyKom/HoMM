
                ifndef _CONST_GAME_CONFIG_FLAGS_
                define _CONST_GAME_CONFIG_FLAGS_
; -----------------------------------------
;   флаги работы с игровым процессом
; -----------------------------------------
GAMEPLAY_AUTOSAVE_BIT           EQU 0x00                                        ; флаг, автосохранение

GAMEPLAY_AUTOSAVE_OFF           EQU 0 << GAMEPLAY_AUTOSAVE_BIT
GAMEPLAY_AUTOSAVE_ON            EQU 1 << GAMEPLAY_AUTOSAVE_BIT

; -----------------------------------------
;   флаги работы с графикой
; -----------------------------------------
GRAPHICS_FOG_ANIMATION_BIT      EQU 0x00                                        ; флаг, анимация тумана войны
GRAPHICS_HEX_GRID_BIT           EQU 0x01                                        ; флаг, сетка поля боя

GRAPHICS_FOG_ANIMATION_OFF      EQU 0 << GRAPHICS_FOG_ANIMATION_BIT
GRAPHICS_FOG_ANIMATION_ON       EQU 1 << GRAPHICS_FOG_ANIMATION_BIT
GRAPHICS_HEX_GRID_OFF           EQU 0 << GRAPHICS_HEX_GRID_BIT
GRAPHICS_HEX_GRID_ON            EQU 1 << GRAPHICS_HEX_GRID_BIT

; -----------------------------------------
;   флаги работы со звуком
; -----------------------------------------
AUDIO_MUSIC_BIT                 EQU 0x00                                        ; флаг, музыка

AUDIO_MUSIC_OFF                 EQU 0 << AUDIO_MUSIC_BIT
AUDIO_MUSIC_ON                  EQU 1 << AUDIO_MUSIC_BIT

; -----------------------------------------
;   флаги работы с интерфейсом
; -----------------------------------------
INTERFACE_LANGUAGE_BIT          EQU 0x00                                        ; флаг, язык
INTERFACE_DESC_OPAQUE_BIT       EQU 0x01                                        ; флаг, непрозрачная подложка описания предмета
INTERFACE_CAMERA_INSTANT_BIT    EQU 0x02                                        ; флаг, мгновенное центрирование камеры

INTERFACE_LANGUAGE_ENGLISH      EQU 0 << INTERFACE_LANGUAGE_BIT
INTERFACE_LANGUAGE_LOCAL        EQU 1 << INTERFACE_LANGUAGE_BIT
INTERFACE_DESC_TRANSPARENT      EQU 0 << INTERFACE_DESC_OPAQUE_BIT
INTERFACE_DESC_OPAQUE           EQU 1 << INTERFACE_DESC_OPAQUE_BIT
INTERFACE_CAMERA_SMOOTH         EQU 0 << INTERFACE_CAMERA_INSTANT_BIT
INTERFACE_CAMERA_INSTANT        EQU 1 << INTERFACE_CAMERA_INSTANT_BIT

; -----------------------------------------
;   флаги работы с устройствами ввода
; -----------------------------------------
INPUT_DEVICE_KEYBOARD           EQU 0x00                                        ; клавиатура
INPUT_DEVICE_REDEFINE_KEYS      EQU 0x01                                        ; переназначенные клавиши
INPUT_DEVICE_KEMPSTON_5         EQU 0x02                                        ; кемпстон, 5 кнопок
INPUT_DEVICE_KEMPSTON_8         EQU 0x03                                        ; кемпстон, 8 кнопок
INPUT_DEVICE_MASK               EQU %00000011
INPUT_DEVICE_MASK_INV           EQU (~INPUT_DEVICE_MASK) & 0xFF

; минимальные значения WORLD_TICKS_PER_HOUR в зависимости от PlaybackSpeed,
; при которых шаг фазы суток не превышает один пиксель
;   +---------------+----------------------+
;   | PlaybackSpeed | WORLD_TICKS_PER_HOUR |
;   +---------------+----------------------+
;   |       1       |          22          |
;   |       2       |          43          |
;   |       3       |          64          |
;   |       4       |          86          |
;   +---------------+----------------------+
PLAYBACK_SPEED_DEFAULT  EQU 0x02                                                ; масштаб проигрывания мирового времени по умолчанию

                endif ; ~_CONST_GAME_CONFIG_FLAGS_

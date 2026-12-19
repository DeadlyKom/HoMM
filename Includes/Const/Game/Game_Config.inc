
                ifndef _CONST_GAME_CONFIG_FLAGS_
                define _CONST_GAME_CONFIG_FLAGS_
INPUT_KEYBOARD          EQU 0x00                                                ; тип ввода - клавиатура
INPUT_REDEFINE_KEYS     EQU 0x01                                                ; тип ввода - переопределение клавиш
INPUT_KEMPSTON_5        EQU 0x02                                                ; тип ввода - кемпстон джойстик 5 кнопок
INPUT_KEMPSTON_8        EQU 0x03                                                ; тип ввода - кемпстон джойстик 8 кнопок
INPUT_MASK              EQU %00000011
INPUT_MASK_INV          EQU (~INPUT_MASK) & 0xFF

CONFIG_LANGUAGE_MASK    EQU %00000100                                           ; тип языка

; -----------------------------------------
;   флаги игровых настроек
; -----------------------------------------
O_AUTOSAVE_BIT          EQU 0x03                                                ; бит вкл/выкл автосейва
O_DESC_UNDERLAY_BIT     EQU 0x04                                                ; флаг, типа подложки описания предмета
                                                                                ; 0 - прозрачная подложка
                                                                                ; 1 - непрозрачная подложка
O_HEX_GRID_BIT          EQU 0x05                                                ; флаг, постоянное отображение сетки "поля боя"
                                                                                ; 0 - сетка выключена
                                                                                ; 1 - сетка включена
O_CENTER_INSTANT_BIT    EQU 0x07                                                ; флаг, мгновенное центрирование камеры
                                                                                ; 0 - плавно
                                                                                ; 1 - мгновенно
O_AUTOSAVE              EQU 1 << O_AUTOSAVE_BIT
O_DESC_TRANSPARENT      EQU 0 << O_DESC_UNDERLAY_BIT
O_DESC_OPAQUE           EQU 1 << O_DESC_UNDERLAY_BIT
O_HIDE_HEX_GRID         EQU 0 << O_HEX_GRID_BIT
O_SHOW_HEX_GRID         EQU 1 << O_HEX_GRID_BIT
O_CENTER_SMOOTH         EQU 0 << O_CENTER_INSTANT_BIT
O_CENTER_INSTANT        EQU 1 << O_CENTER_INSTANT_BIT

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

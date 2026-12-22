
                ifndef _MODULE_COMBAT_BATTLEFIELD_STAGE_SAVE_BACKGROUND_
                define _MODULE_COMBAT_BATTLEFIELD_STAGE_SAVE_BACKGROUND_
; -----------------------------------------
; сохранение статического фона "поля боя"
; In:
;   IY - адрес структуры FBattlefieldPreset
; Out:
;   Combat.States.Battlefield.ScreenBuffer - расположение буфера, High равен нулю при нехватке памяти
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
;   необходимо включить страницу модуля "сражения"
; -----------------------------------------
SaveBackground: ; выделение непрерывной области под снимок экрана и код восстановления
                LD D, #80
                LD E, Combat.Size.Background.Blocks

                ; -----------------------------------------
                ; выделение участка памяти (обёртка)
                ; In:
                ;   D  - номер страницы и режим выделения
                ;   E  - количество блоков по 256 байт
                ;   IX - адрес первого блока
                ; Out:
                ;   D  - номер страницы (0-31)
                ;   E  - количество блоков по 256 байт
                ;   F' - флаг переполнения установлен, если выделение памяти не удалось
                ;   IX - адрес первого блока (#C000-#FF00)
                ; Corrupt:
                ;   HL, BC, AF, AF'
                ; -----------------------------------------
                CALL_IN_PAGE Page.AssetManager, AssetsManager.MemAllocation.Wrap
                EX AF, AF'                                                      ; восстановление результата выделения памяти

                ; проверка наличия непрерывной области памяти
                JR C, .Failed                                                   ; переход, если не удалось выделить буфер статического фона

                ; сохранение расположения буфера в состоянии "поля боя"
                LD A, D
                LD L, A
                EX AF, AF'                                                      ; номер страницы назначения для Memcpy.BetweenPages
                LD A, IXH
                LD H, A
                LD (Combat.States.Battlefield.ScreenBuffer), HL

                ; сохранение расположения буфера для последующего освобождения
                LD (Combat.SharedCode.Release.Buffer), HL

                ; расчёт смещения старшего байта адресов пикселей и атрибутов относительно основного экрана
                SUB HIGH SCR_ADR_BASE
                LD (Combat.Background.Block.Pixels), A
                LD (Combat.Background.Block.Attrs), A

                ; расчёт адреса кода восстановления сразу за снимком экрана
                LD A, IXH
                ADD A, HIGH ScreenSize
                LD D, A
                LD E, #00

                ; настройка вызова восстановления статического фона в образе модуля "сражения"
                LD (Combat.SharedCode.Render.Pipeline.Restore), DE

                ; расчёт адреса копировщика блока в буфере статического фона
                LD HL, Combat.Background.Block - Combat.Adr.Background
                ADD HL, DE
                LD (Combat.Background.Restore.Copy), HL

                ; копирование кода восстановления из страницы модуля в страницу буфера
                LD A, (Kernel.Modules.Combat.Page)
                LD HL, Combat.Adr.Background
                LD BC, Combat.Size.Background
                CALL Memcpy.BetweenPages

                ; сохранение пикселей и атрибутов основного экрана
                LD HL, SCR_ADR_BASE
                SET_REGISTER DE, IX
                LD BC, ScreenSize
                CALL Memcpy.FastLDIR
                JP_SET_MODULE_PAGE_Combat                                       ; установка страницы модуля "сражения"

.Failed         ; сброс расположения буфера при нехватке памяти
                LD HL, #0000
                LD (Combat.States.Battlefield.ScreenBuffer), HL

                ; сброс настроек буфера в образе модуля "сражения"
                LD (Combat.SharedCode.Release.Buffer), HL
                LD (Combat.SharedCode.Render.Pipeline.Restore), HL

                ; ToDo: вывести сообщение об ошибке, если не удалось выделить буфер статического фона
                DEBUG_BREAK_POINT_C                                             ; ошибка, не удалось выделить буфер статического фона
                RET

                endif ; ~_MODULE_COMBAT_BATTLEFIELD_STAGE_SAVE_BACKGROUND_

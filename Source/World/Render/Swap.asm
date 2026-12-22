
                ifndef _WORLD_RENDER_SWAP_
                define _WORLD_RENDER_SWAP_
; -----------------------------------------
; перенос отмеченных блоков "мира" в теневой экран
; In:
;   включена страница теневого экрана
; Out:
;   сброшены флаги ожидания переключения экранов
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX, IY
; Note:
;   ℹ️ код расположен в "общей памяти"
;   основной экран отображается до завершения переноса
; -----------------------------------------
MemcpyScreen:   ; перенос отмеченных блоков из основного экрана в теневой
                ; ToDo: см Interrupt.Memcpy описание ошибки
                ; RESTORE_SCR World.SharedCode.Interrupt.Memcpy

                ; ToDo: мб такая ситуация, когда за время копирование, данные в буфере фона курсора устарели
                ;       придётся их копировать в другой и восстанавливать из него

                SET_FLAG_MODIFY CursorMemcpyGate.Flag                           ; блокировка работы с буфером курсора

                ; копирование блоков, если курсор находится в игровой зоне, он скопируется тоже
                CALL World.ScreenBlock.Memcpy                                   ; копирование screen block'и в теневой экран

                ifdef _DEBUG
                ; перенос шести знакомест отладочной подписи вместе с атрибутами
                LD HL, SCR_ADR_BASE + 24
                LD IXL, #01
                CALL World.SharedScreen.ScreenRefresh.Memcpy.Screen_6
                endif

                ; проверка необходимости переноса обновлённого ромба
.DiamondFlag    FLAG_MODIFY 0                                                   ; флаг, запрос переноса ромба в теневой экран
                CALL C, .CopyDiamond                                            ; вызов, если ромб обновлён на основном экране

                ; проверка необходимости переноса индикатора или восстановленной рамки
.SuspendFlag    FLAG_MODIFY 0                                                   ; флаг, запрос переноса области индикатора паузы
                CALL C, .CopySuspend                                            ; вызов, если область индикатора обновлена на основном экране

                ; принудительно меняем адрес на теневой буфер,
                ; затераем возможное копирование курсора
                LD HL, (Kernel.Sprite.Restore.BufferAdr)
                LD A, (HL)
                OR A
                JR Z, .SkipCurRestore                                           ; переход, если адрес буфера неуказан (затёрт)
                INC L
                LD E, (HL)
                INC L
                LD D, (HL)
                SET 7, D
                CALL Draw.RestoreByScrAdr                                       ; восстановление фона под курсором в указанном адресе экрана (только для OR_XOR_SAVE)

                ; ToDo: см Interrupt.Memcpy описание ошибки
                ; RESTORE_SCR_

.SkipCurRestore ; подготовка обработки UI после копирования экранных блоков
                SET_MODULE_PAGE_World                                           ; включить страницу модуля "мира"

                ; проверка возможности начать обработку запроса смены UI режима
                CALL UI.Runtime.Process
                JP C, .StartUI                                                  ; переход, если начат переход UI режима

                ; разрешение работы с курсором перед показом теневого экрана
                RES_FLAG_MODIFY CursorMemcpyGate.Flag                           ; разрешение работы с буфером курсора

                ; завершение переноса кадра при разрешённой работе с курсором
                RES_RENDER_FLAGS SWAPPED_PENDING | SWAP_PENDING                 ; сброс флагов ожидания переключения экранов
                RET

.StartUI        ; передача управления переходу UI при заблокированном курсоре
                RES_RENDER_FLAGS SWAPPED_PENDING | SWAP_PENDING                 ; сброс флагов ожидания переключения экранов
                JP UI.Runtime.StartTransition
; -----------------------------------------
; перенос области трафарета с основного экрана на теневой
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, IX
; Note:
;   ℹ️ необходимо включить страницу теневого экрана
;   работа с буфером курсора должна быть заблокирована
; -----------------------------------------
.CopyDiamond    ; расчёт адреса левого верхнего знакоместа трафарета
                SCREEN_ADR_REG HL, \
                    SCR_ADR_BASE, \
                    World.Stencil.Const.StencilPosX << 3, \
                    World.Stencil.Const.StencilPosY << 3

                ; перенос семи строк знакомест шириной шесть знакомест
                LD IXL, World.Stencil.Const.StencilHeight
                CALL World.SharedScreen.ScreenRefresh.Memcpy.Screen_6

                ; сброс запроса после завершения переноса области
                RES_FLAG_MODIFY MemcpyScreen.DiamondFlag
                RET
; -----------------------------------------
; перенос области индикатора паузы с основного экрана на теневой
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, IX
; Note:
;   необходимо включить страницу теневого экрана
;   работа с буфером курсора должна быть заблокирована
;   область переносится вместе с атрибутами
; -----------------------------------------
.CopySuspend    ; расчёт начала блока из четырёх знакомест у правого края рамки
                SCREEN_ADR_REG HL, SCR_ADR_BASE, \
                    (World.Display.Const.Suspend.PausePosX - 2) << 3, \
                    World.Display.Const.Suspend.PausePosY << 3

                ; перенос четырёх строк знакомест шириной четыре знакоместа
                LD IXL, #04
                CALL World.SharedScreen.ScreenRefresh.Memcpy.Screen_4

                ; сброс запроса после завершения переноса области
                RES_FLAG_MODIFY MemcpyScreen.SuspendFlag
                RET

; -----------------------------------------
; показ подготовленного основного экрана "мира" в прерывании
; In:
; Out:
; Corrupt:
;   HL, BC, AF
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
.Swap           ; подтверждение показа кадра для переноса в главном цикле
                SET_RENDER_FLAG SWAPPED_PENDING_BIT
                JP_SHOW_BASE_SCREEN                                             ; отображение основного экрана

; -----------------------------------------
; проверка разрешения работы с буфером курсора
; In:
; Out:
;   флаг переполнения установлен, если буфер курсора занят переносом кадра или переходом UI
; Corrupt:
;   AF
; -----------------------------------------
CursorMemcpyGate; проверка блокировки буфера курсора
.Flag           EQU $
                NOP                                                             ; OR A/SCF #B7/#37
                RET

                display " - Swap screens:\t\t\t\t\t\t", /A, MemcpyScreen, "\t= busy [ ", /D, $-MemcpyScreen, " byte(s)  ]"

                endif ; ~_WORLD_RENDER_SWAP_

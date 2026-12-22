
                ifndef _COMBAT_MAIN_INTERRUPT_
                define _COMBAT_MAIN_INTERRUPT_
; -----------------------------------------
; обработчик прерывания "сражения"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, HL', DE', BC', AF', IX, IY
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
Interrupt:      SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                CALL Render.CursorMemcpyGate                                    ; проверка разрешения работы с буфером курсора
                CALL NC, Draw.Restore                                           ; вызов, если разрешено восстановление фона под курсором (только для OR_XOR_SAVE)

                ; проверка готовности кадра
                CHECK_RENDER_FLAG FRAME_READY_BIT
                JR Z, .RenderProcess                                            ; переход, если кадр не готов

.SwapScreens    ; ************ Swap Screens ************
                CALL Render.Swap

                ; проверка завершения переключения экранов
                ; перенос в теневой экран может занять несколько кадров
                CHECK_RENDER_FLAG SWAP_PENDING_BIT
                JR NZ, .RenderProcess                                           ; переход, если переключение экранов ещё не завершено

                ; -----------------------------------------
                ; ToDo: после завершения переноса кадра сменить кадры анимации "поля боя"
                ;       и заново установить обнулившиеся счётчики периодов
                ; -----------------------------------------

.RenderProcess  ; обработка курсора мыши
                SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                CALL Render.CursorMemcpyGate                                    ; проверка разрешения работы с буфером курсора
                JR C, .Input                                                    ; переход, если буфер курсора занят переносом кадра
                CALL Cursor.Update                                              ; обновление курсора
                CALL NC, Cursor.Draw                                            ; вызов, если отображение курсора разрешено

.Input          ; ************ Scan Input ************
                SET_MODULE_PAGE_Combat                                          ; включить страницу модуля "сражения"
                CHECK_INPUT_FLAG INPUT_SCAN_DISABLE_BIT                         ; проверка разрешения сканирования ввода
                CALL Z, Combat.Input.Scan                                       ; вызов, если сканирование ввода разрешено

.Tick           ; *************** Tick ***************

                ; -----------------------------------------
                ; ToDo: в каждом прерывании уменьшать ненулевые счётчики периодов анимации "поля боя"
                ; -----------------------------------------

                ifdef SHOW_FPS | _DEBUG
.Debug_FPS      ; ************** Draw FPS **************
                CALL FPS_Counter.Tick
                endif

                RET
                display " - Main 'Combat' interrupt:\t\t\t\t", /A, Interrupt, "\t= busy [ ", /D, $-Interrupt, " byte(s)  ]"

                endif ; ~_COMBAT_MAIN_INTERRUPT_

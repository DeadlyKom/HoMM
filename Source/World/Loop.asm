
                ifndef _WORLD_MAIN_LOOP_
                define _WORLD_MAIN_LOOP_
; -----------------------------------------
; главный цикл "мира"
; In:
; Out:
; Corrupt:
; Note:
; -----------------------------------------
Loop:           
.Render         ; ************ RENDER ************
                ; после успешного показа готового кадра завершить обработку экранов
                CHECK_RENDER_FLAG SWAPPED_PENDING_BIT
                JP NZ, .MemcpyScreen                                            ; переход, если смена экранов уже произведена

                ; проверка завершения предыдущего кадра в прерывании
                CHECK_RENDER_FLAG FRAME_READY_BIT
                RET NZ                                                          ; выход, если предыдущий кадр ещё не завершён

                ; проверка завершения работы текущего цикла
                CHECK_MAIN_FLAG ML_EXIT_BIT
                JR NZ, .Exit                                                    ; переход, если запрошено завершение текущего цикла

                ; -----------------------------------------
                ; подготовка нового кадра
.FuncDraw       EQU $+1
                CALL $                                                          ; вызов установленного обработчика отрисовки

                ; проверка необходимости переноса кадра в теневой экран
                CHECK_RENDER_FLAG SWAP_PENDING_BIT
                RET NZ                                                          ; выход, если требуется перенос кадра в теневой экран

                ; если экран не изменился, сразу передаём оставшееся время планировщику
.TickScheduler  ; проверка флага паузы игры
                CHECK_TICK_CONTROL_FLAG GAME_PAUSE_BIT
                RET NZ                                                          ; выход, если пауза игры включена

                ; кадровый барьер проверяется до переключения страницы,
                ; чтобы не запускать планировщик и не переключать память повторно в одном аппаратном кадре
                LD A, (TickCounterRef)
.LastTick       EQU $+1
                CP #00
                RET Z                                                           ; выход, если в текущем кадре запуск уже выполнялся
                LD (.LastTick), A

                ; переход на страницу объектов с возвратом через SetPageInStack
                PUSH_PAGE                                                       ; сохранение номера текущей страницы в стеке
                LD HL, SetPageInStack
                PUSH HL
                SET_PAGE_OBJECT                                                 ; включение страницы работы с объектами
                JP Page0.Object.TickScheduler.Executor     

.MemcpyScreen   ; перенос отмеченных блоков основного экрана в теневой
                CALL World.SharedCode.Render.MemcpyScreen
                JP .TickScheduler                                               ; передача оставшегося времени планировщику после переноса кадра

.Exit           ; завершение работы текущего цикла
                RES_MAIN_FLAG ML_EXIT_BIT                                       ; завершение работы текущего цикла

                ; сохранение состояния общей и страничной памяти мира
                SET_MODULE_PAGE_World                                           ; включение страницы модуля "мира"
                CALL World.SaveState                                            ; сохранение состояния "мира"

                ; подготовка флагов для перехода между циклами
                SET_MAIN_FLAGS ML_TRANSITION | ML_ENTER | ML_UPDATE
                
                ; выбор запускаемого модуля по запрошенному UI режиму
                LD A, (GameState.UIRuntime + FUIRuntime.RequestedMode)
                LD HL, .JumpTable
                JP Func.JumpTable

.JumpTable      DW .NoMode                                                      ; UI_MODE_NONE
                DW ExecuteModule.Characteristics                                ; UI_MODE_CHARACTERISTICS
                DW ExecuteModule.Inventory                                      ; UI_MODE_INVENTORY
                DW .NoMode                                                      ; UI_MODE_SPELLBOOK
                DW .NoMode                                                      ; UI_MODE_MAP
                DW .NoMode                                                      ; UI_MODE_QUEST_LOG
                DW .NoMode                                                      ; UI_MODE_GAME_MENU
                DW ExecuteModule.Options                                        ; UI_MODE_OPTIONS
                DW .NoMode                                                      ; UI_MODE_SAVE
                DW .NoMode                                                      ; UI_MODE_WORLD
                DW ExecuteModule.Combat                                         ; UI_MODE_COMBAT
.NoMode         RET                                                             ; выход без запуска другого модуля

                display " - Main loop:\t\t\t\t\t\t", /A, Loop, "\t= busy [ ", /D, $-Loop, " byte(s)  ]"

                endif ; ~_WORLD_MAIN_LOOP_

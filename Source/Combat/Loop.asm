
                ifndef _COMBAT_MAIN_LOOP_
                define _COMBAT_MAIN_LOOP_
; -----------------------------------------
; главный цикл "сражения"
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
Loop:           ; главный цикл "сражения"
.Render         ; ************ RENDER ************
                ; после успешного показа готового кадра завершить обработку экранов
                CHECK_RENDER_FLAG SWAPPED_PENDING_BIT
                JP NZ, .MemcpyScreen                                            ; переход, если смена экранов уже произведена

                ; готовый кадр ещё ожидает показа в прерывании
                ; до смены экранов не начинать новую отрисовку и не запускать планировщик
                CHECK_RENDER_FLAG FRAME_READY_BIT
                RET NZ                                                          ; выход, если кадр готов, но смена экранов ещё не произведена
                                                                                ; не передавать управление планировщику до показа готового кадра,
                                                                                ; чтобы обновление объектов начиналось только после завершения смены экранов
                ; проверка завершения работы текущего цикла
                CHECK_MAIN_FLAG ML_EXIT_BIT
.FuncDraw       EQU $+1
                JP Z, $                                                         ; переход, если завершение цикла не запрошено

.Exit           ; завершение работы текущего цикла
                RES_MAIN_FLAG ML_EXIT_BIT                                       ; завершение работы текущего цикла

                ; подготовка флагов для перехода между циклами
                SET_MAIN_FLAGS ML_TRANSITION | ML_ENTER | ML_UPDATE

                ; выбор запускаемого модуля по запрошенному UI режиму
                LD A, (GameState.UIRuntime + FUIRuntime.RequestedMode)
                LD HL, .JumpTable
                JP Func.JumpTable

.JumpTable      DW .NoMode                                                      ; UI_MODE_NONE
                DW .NoMode                                                      ; UI_MODE_CHARACTERISTICS
                DW .NoMode                                                      ; UI_MODE_INVENTORY
                DW .NoMode                                                      ; UI_MODE_SPELLBOOK
                DW .NoMode                                                      ; UI_MODE_MAP
                DW .NoMode                                                      ; UI_MODE_QUEST_LOG
                DW .NoMode                                                      ; UI_MODE_GAME_MENU
                DW .NoMode                                                      ; UI_MODE_OPTIONS
                DW .NoMode                                                      ; UI_MODE_SAVE
                DW .Restore                                                     ; UI_MODE_WORLD
                DW .NoMode                                                      ; UI_MODE_COMBAT
.NoMode         RET                                                             ; выход без запуска другого модуля

                ; завершение обработки уже показанного кадра и подготовка экранов к следующей отрисовке
.MemcpyScreen   EQU Combat.SharedCode.Render.MemcpyScreen

.Restore        ; возврат в "мир" после завершения "сражения"
                ; сюда же переходим из Launch.Common, если не удалось выделить буфер статического фона
                RES_USER_HANDLER                                                ; отключение обработчика прерывания перед выгрузкой модуля
                CALL Release                                                    ; освобождение ресурсов и модуля "сражения"

                ; восстановление кода "мира" в общей памяти и на странице теневого экрана
                SET_PAGE_ASSETS                                                 ; включение страницы менеджера ресурсов
                PRE_LAUNCH_CHECK ASSETS_ID_WORLD                                ; проверка перед запуском ресурса
                JP_EXE_ASSETS_NOT_PARAM ASSETS_ID_WORLD, World.Restore

                display " - Main loop:\t\t\t\t\t\t", /A, Loop, "\t= busy [ ", /D, $-Loop, " byte(s)  ]"

                endif ; ~_COMBAT_MAIN_LOOP_

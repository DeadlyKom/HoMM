
                ifndef _WORLD_RENDER_DRAW_
                define _WORLD_RENDER_DRAW_
; -----------------------------------------
; отображение "мира"
; In:
; Out:
; Corrupt:
; Note:
; -----------------------------------------
Draw:           ; -----------------------------------------
                ; точка входа отображения
                ; -----------------------------------------

.Transiton      ; -----------------------------------------
                ; переход между меню
                ; -----------------------------------------
                CHECK_MAIN_FLAG ML_TRANSITION_BIT
                JR Z, .Enter

.Enter          ; -----------------------------------------
                ; первичная инициализация
                ; -----------------------------------------
                CHECK_MAIN_FLAG ML_ENTER_BIT
                JR Z, .Update

                ; сброс возможности восстановления фона курсора
                SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                LD HL, Adr.CursorStorageA
                LD (HL), #00                                                    ; 0 байт хранит данные о размере заполнения
                INC H
                LD (HL), #00                                                    ; 0 байт хранит данные о размере заполнения
                RES_FLAG_MODIFY CursorMemcpyGate.Flag                           ; разрешение работы с буфером курсора
                CALL World.ScreenBlock.Clear                                    ; очистка screen block'ов
                CALL Event.Initialize                                           ; инициализация работы с событиями

                ; проверка настройки первичного рассеивания тумана
                CHECK_CONFIG_FLAG_A Graphics, GRAPHICS_FOG_ANIMATION_BIT
                CALL NZ, .FirstSight                                            ; вызов, если разрешена анимация тумана

                ; обновление миникарты с учётом разведки и положения камеры
                CALL World.SharedCode.Render.Update.Minimap

                ; принудительное обновление Tilemap- и Render-буферов
                SET_PAGE_MAP                                                    ; включить страницу работы с картой
                CALL World.SharedCode.Tilemap.Update.RenderBuffer
                CALL World.SharedCode.Tilemap.Update.TileBuffer
                CALL Draw.HexDLGeneration

.Update         ; -----------------------------------------
                ; обновление
                ; -----------------------------------------
                CHECK_MAIN_FLAG ML_UPDATE_BIT
                JR Z, .Tick

.Tick           ; -----------------------------------------
                ; тик
                ; -----------------------------------------
                CALL Event.Handler.Before                                       ; обработчик событий (BEFORE_RENDER)
                ; -----------------------------------------
                ; проверка пересечения курсором UI элементов
                SET_MODULE_PAGE_World                                           ; включить страницу модуля "мира"
                CALL UI.Update
                ; -----------------------------------------Ц
                ; обновление позиции карты
                CHECK_INPUT_TIMER_FLAG SCROLL_MAP_BIT
                CALL NZ, World.Tilemap.UpdateMovement
                ; -----------------------------------------
                ; обновление Tilemap- и Render-буферов
                SET_PAGE_MAP                                                    ; включить страницу работы с картой
                CHECK_VIEW_FLAG UPDATE_RENDER_BUF_BIT
                CALL NZ, World.SharedCode.Tilemap.Update.RenderBuffer
                CHECK_VIEW_FLAG UPDATE_TILEMAP_BUF_BIT
                CALL NZ, World.SharedCode.Tilemap.Update.TileBuffer
                ; -----------------------------------------
                ; обновление анимации невидимых гексагонов
                CALL Buffer.Fog.Make
                CALL Buffer.Fog.Tick
                ; -----------------------------------------
                CALL PipelineHexagons
                ; -----------------------------------------
                CALL Event.Handler.After                                        ; обработчик событий (AFTER_RENDER)
                ; -----------------------------------------
                
                ifdef _DEBUG
                SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                SET_RENDER_TO_BASE_SCREEN                                       ; установка работы с основным экраном
                CALL DebugInfo                                                  ; отображение отладочной информации о мире
                endif

                RES_ALL_MAIN_FLAGS                                              ; сброс всех флагов
                RET
                ; -----------------------------------------
                ; первичная разведка из гексагона выбранного героя
                ; -----------------------------------------
.FirstSight     ; проверка наличия героев на карте
                LD A, (GameSession.WorldInfo + FWorldInfo.HeroNum)
                OR A
                RET Z                                                           ; выход, если на карте нет героев

                ; получение центра и радиуса обзора героя
                SET_PAGE_OBJECT                                                 ; включить страницу работы с объектами
                LD A, (GameState.PlayerActions + FPlayerActions.SelectedHeroID)
                CALL Character.Utilities.GetPosHexagon
                CALL Character.Utilities.GetViewRadius
                LD (Adr.EventBuffer + FEventReconnaissance.Position), DE
                LD (Adr.EventBuffer + FEventReconnaissance.Radius), A

                ; получение группы владельца героя
                LD A, (IX + FCharacter.ParticipantID)
                CALL Participant.Utilities.GetAdr.HL
                LD A, (HL)
                AND PLAYER_GROUP_MASK
                LD (Adr.EventBuffer + FEventReconnaissance.Group), A
                SET_PAGE_MAP                                                    ; включить страницу работы с картой
                JP BufferUtilities.Reconnaissance.Initial
                ; -----------------------------------------
                display " - Main draw:\t\t\t\t\t\t", /A, Draw, "\t= busy [ ", /D, $-Draw, " byte(s)  ]"

                endif ; ~_WORLD_RENDER_DRAW_


                ifndef _MODULE_SESSION_LOAD_
                define _MODULE_SESSION_LOAD_
; -----------------------------------------
; загрузка "сессии"
; In:
; Out:
; Corrupt:
; Note:
;    ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Load_Session:   ; копирование блока
                MEMCPY Adr.Deploy, Adr.Session, Size.Deploy

                ; -----------------------------------------
                ; настройка буфера базовых графических пакетов

                ; расчёт адреса последнего блока ресурса, зарезервированного в странице модуля "сессии"
                LD IX, GameState.Assets
                CALL_IN_PAGE Page.AssetManager, AssetsManager.CalcNextBlock
                DEC H

                ; подстановка старшего байта адреса буфера при загрузке 
                ; и инициализации базовых графических пакетов
                LD A, H
                LD (SharedCode.Load.BaseGraphics.Buffer), A
                LD (SharedCode.Initialize.BaseGraphics.Buffer), A
                ; -----------------------------------------

                CALL SharedCode.Core.Init_TR_DOS                                ; инициализация TR-DOS
                CALL SharedCode.SaveSlot.Load_Info                              ; загрузка информации о слоте сохранения
                ; ToDo: в будущем предоставить пользователю сообщение об ошибке
                DEBUG_BREAK_POINT_NC                                            ; ошибка, слот сохранения не является корректным

                CALL SharedCode.SaveSlot.Validation                             ; валидация информации о слоте сохранения
                ; ToDo: в будущем предоставить пользователю сообщение об ошибке
                DEBUG_BREAK_POINT_NC                                            ; ошибка, слот сохранения не прошёл валидацию

                ; первичная инициализация
                LD B, #00   ; идентификатор картинки (временно)
                LAUNCH_ASSET_FUNCTION Progress.Initialize, ExecuteModule.Progress
                PUSH_USER_HANDLER                                               ; сохранить обработчик прерываний
                CALL_IN_PAGE Page.AssetManager, Kernel.Submodules.Sprite        ; развёртывание кода регистрации спрайтов карты
                SET_USER_HANDLER SharedCode.Interrupt                           ; установить обработчик на время загрузки

                ; копирование календарного времени из слота в состояние "сессии"
                ; ToDo: необходимо пересмотреть инициализацию
                LD HL, GameSession.SaveSlot + FSaveSlot.WorldTime
                LD DE, GameSession.WorldTime
                LD BC, FWorldTime
                CALL Memcpy.FastLDIR

                ; подготовка области предметов
                CALL SharedCode.Core.Init_Inventory

                ; загрузка карты
                LD A, (GameSession.SaveSlot + FSaveSlot.MapID)
                CALL SharedCode.Load.Map
                EXE_ASSETS_NOT_PARAM ASSETS_ID_SUBMODULE_SPRITE, Sprite.Release ; освобождение сабмодуля перед формированием карты расстояний
                CALL SharedCode.PostLoad.Launch                                 ; подготовка карты к использованию

                ; установка порога завершения подготовки сессии
                PROGRESS_PERCENT_FIXED 82.0
                LAUNCH_ASSET_FUNCTION Progress.ToPercent, ExecuteModule.Progress

                LAUNCH_ASSET_FUNCTION Progress.WaitAnimationCycle, ExecuteModule.Progress
                POP_USER_HANDLER                                                ; восстановить обработчик прерываний
                JP SharedCode.Core.ReleaseAsset                                 ; освобождение текущего ресурса ("сессии")

                display " - Load 'Session':\t\t\t\t\t\t     \t= busy [ ", /D, $-Load_Session, " byte(s) ]"

                endif ; ~_MODULE_SESSION_LOAD_

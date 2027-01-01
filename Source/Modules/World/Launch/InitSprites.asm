
                ifndef _MODULE_WORLD_LAUNCH_INIT_SPRITES_
                define _MODULE_WORLD_LAUNCH_INIT_SPRITES_
; -----------------------------------------
; загрузка и инициализация спрайтов
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ необходимо включить страницу модуля "мира"
; -----------------------------------------
InitSprites:    ; инициализация спрайтов
                CALL_IN_PAGE Page.AssetManager, Kernel.Submodules.Sprite        ; запуск сабмодуля регистрации спрайтов

                ; копирование загрузчика спрайтов мира
                MEMCPY World.Adr.Deploy.Sprite, World.Sprite.Loader, \
                        World.Size.Deploy.Sprite                                ; размер загрузчика

                CALL World.Sprite.Character.Load                                ; загрузка и инициализация спрайтов персонажа
                CALL World.Sprite.Cursor.Load                                   ; загрузка и инициализация спрайтов курсора
                CALL World.Sprite.UI.Load                                       ; загрузка и инициализация спрайтов UI

                EXE_ASSETS_NOT_PARAM ASSETS_ID_SUBMODULE_SPRITE, Sprite.Release ; освобождение сабмодуля регистрации спрайтов

                ; установка порога завершения инициализации спрайтов
                PROGRESS_PERCENT_FIXED WORLD_PROGRESS_SPRITES_END
                JP_LAUNCH_ASSET_FUNCTION Progress.ToPercent, ExecuteModule.Progress

                endif ; ~_MODULE_WORLD_LAUNCH_INIT_SPRITES_

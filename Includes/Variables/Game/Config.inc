
                ifndef _VARIABLES_GAME_CONFIG_
                define _VARIABLES_GAME_CONFIG_
GameConfig                      EQU Adr.GameConfig                              ; адрес структуры конфигурации игры
.Keys                           EQU GameConfig + FGameConfig.Keys               ; массив клавиш
.KeyUp                          EQU GameConfig + FGameConfig.Keys.Up            ; клавиша по умолчанию "Вверх"
.KeyDown                        EQU GameConfig + FGameConfig.Keys.Down          ; клавиша по умолчанию "Вниз"
.KeyLeft                        EQU GameConfig + FGameConfig.Keys.Left          ; клавиша по умолчанию "Влево"
.KeyRight                       EQU GameConfig + FGameConfig.Keys.Right         ; клавиша по умолчанию "Вправо"
.KeySelect                      EQU GameConfig + FGameConfig.Keys.Select        ; клавиша по умолчанию "выбор"
.KeyESC                         EQU GameConfig + FGameConfig.Keys.ESC           ; клавиша по умолчанию "выход"
.KeyAccel                       EQU GameConfig + FGameConfig.Keys.Acceleration  ; клавиша по умолчанию "ускорить"
.KeyMenu                        EQU GameConfig + FGameConfig.Keys.Menu          ; клавиша по умолчанию "меню/пауза"
.KeySpellBook                   EQU GameConfig + FGameConfig.HotKeys.SpellBook  ; клавиша по умолчанию "книга заклинаний"
.KeySuspend                     EQU GameConfig + FGameConfig.HotKeys.Suspend    ; клавиша режима "остановки времени"
.KeyPrevious                    EQU GameConfig + FGameConfig.HotKeys.Previous   ; клавиша "переход к предыдущему"
.KeyNext                        EQU GameConfig + FGameConfig.HotKeys.Next       ; клавиша "переход к следующему"
.Options                        EQU GameConfig + FGameConfig.Options            ; игровые настройки
.Options.Gameplay.Flags         EQU .Options + FOptions.Gameplay.Flags          ; флаги, игровой процесс
.Options.Gameplay.PlaybackSpeed EQU .Options + FOptions.Gameplay.PlaybackSpeed  ; масштаб проигрывания мирового времени
.Options.Graphics.Flags         EQU .Options + FOptions.Graphics.Flags          ; флаги, графика
.Options.Audio.Flags            EQU .Options + FOptions.Audio.Flags             ; флаги, звук
.Options.Interface.Flags        EQU .Options + FOptions.Interface.Flags         ; флаги, интерфейс
.Options.Interface.SpeedScroll  EQU .Options + FOptions.Interface.SpeedScroll   ; скорость скролла тайловой карты
.Options.Input.Flags            EQU .Options + FOptions.Input.Flags             ; флаги, управление
.Options.Input.SpeedCursorMin   EQU .Options + FOptions.Input.SpeedCursorMin    ; минимальная скорость курсора
.Options.Input.SpeedCursorMax   EQU .Options + FOptions.Input.SpeedCursorMax    ; максимальная скорость курсора

                endif ; ~_VARIABLES_GAME_CONFIG_

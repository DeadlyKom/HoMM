
                ifndef _VARIABLES_GAME_CONFIG_
                define _VARIABLES_GAME_CONFIG_
GameConfig          EQU Adr.GameConfig                                          ; адрес структуры конфигурации игры
.Keys               EQU GameConfig + FGameConfig.Keys                           ; массив клавиш
.KeyUp              EQU GameConfig + FGameConfig.Keys.Up                        ; клавиша по умолчанию "Вверх"
.KeyDown            EQU GameConfig + FGameConfig.Keys.Down                      ; клавиша по умолчанию "Вниз"
.KeyLeft            EQU GameConfig + FGameConfig.Keys.Left                      ; клавиша по умолчанию "Влево"
.KeyRight           EQU GameConfig + FGameConfig.Keys.Right                     ; клавиша по умолчанию "Вправо"
.KeySelect          EQU GameConfig + FGameConfig.Keys.Select                    ; клавиша по умолчанию "выбор"
.KeyESC             EQU GameConfig + FGameConfig.Keys.ESC                       ; клавиша по умолчанию "выход"
.KeyAccel           EQU GameConfig + FGameConfig.Keys.Acceleration              ; клавиша по умолчанию "ускорить"
.KeyMenu            EQU GameConfig + FGameConfig.Keys.Menu                      ; клавиша по умолчанию "меню/пауза"
.KeySpellBook       EQU GameConfig + FGameConfig.HotKeys.SpellBook              ; клавиша по умолчанию "книга заклинаний"
.KeySuspend         EQU GameConfig + FGameConfig.HotKeys.Suspend                ; клавиша режима "остановки времени"
.KeyPrevious        EQU GameConfig + FGameConfig.HotKeys.Previous               ; клавиша "переход к предыдущему"
.KeyNext            EQU GameConfig + FGameConfig.HotKeys.Next                   ; клавиша "переход к следующему"
.Options            EQU GameConfig + FGameConfig.Options                        ; флаги игровых настроек
.Options.Gameplay   EQU GameConfig + FGameConfig.Options.Gameplay               ; игровой процесс
.Options.Graphics   EQU GameConfig + FGameConfig.Options.Graphics               ; графика
.Options.Audio      EQU GameConfig + FGameConfig.Options.Audio                  ; звук
.Options.Interface  EQU GameConfig + FGameConfig.Options.Interface              ; интерфейс
.Options.Input      EQU GameConfig + FGameConfig.Options.Input                  ; управление
.SpeedCursorMin     EQU GameConfig + FGameConfig.SpeedCursorMin                 ; минимальная скорость курсора
.SpeedCursorMax     EQU GameConfig + FGameConfig.SpeedCursorMax                 ; максимальная скорость курсора
.SpeedScroll        EQU GameConfig + FGameConfig.SpeedScroll                    ; скорость скролла тайловой карты
.PlaybackSpeed      EQU GameConfig + FGameConfig.PlaybackSpeed                  ; масштаб проигрывания мирового времени

                endif ; ~_VARIABLES_GAME_CONFIG_

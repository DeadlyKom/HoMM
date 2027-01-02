
                ifndef _MODULE_CORE_INITIALIZE_CORE_
                define _MODULE_CORE_INITIALIZE_CORE_
; -----------------------------------------
; инициализация "ядра" (холодный запуск)
; In:
; Out:
; Corrupt:
; Note:
; -----------------------------------------
Core:           EI
                BORDER BLACK                                                    ; установка бордюра

                ; -----------------------------------------
                ; первичная очистка экранов
                ; -----------------------------------------
                CLS SCR_ADR_BASE, 0xFF                                          ; очистка основного экрана
                ATTR_IPB SCR_ADR_BASE, BLACK, WHITE, 0                          ; очистка атрибутов основного экрана
                SET_PAGE_SCREEN_SHADOW                                          ; включение страницы теневого экрана
                CLS SCR_ADR_SHADOW, 0xFF                                        ; очистка теневого экрана
                ATTR_IPB SCR_ADR_SHADOW, BLACK, WHITE, 0                        ; очистка атрибутов теневого экрана

                ; -----------------------------------------
                ; отображение версии сборки
                ; -----------------------------------------
                CALL Console.SetDrawToOne
                SET_RENDER_TO_BASE_SCREEN                                       ; установка работы с основным экраном
                SET_REG_ATTR_IPB A, CYAN, BLACK, 0
                CALL Console.SetAttribute
                LD BC, VersionText
                CALL Console.StringLength
                LD A, #20 - 1
                SUB E
                LD E, A
                LD D, #16
                CALL Console.SetCursor
                CALL Console.DrawString
                ; -----------------------------------------
                ; принудительная установка места загрузки ресурса
                ; -----------------------------------------
                SET_PAGE_ASSETS                                                 ; включить страницу расположения менеджера ресурсов
                SET_TR_DOS_FLAG ENABLE_IM2_BIT                                  ; включить прерывание IM2 по завершении работы с ПЗУ TR-DOS

                ; -----------------------------------------
                ; очистка 
                ; -----------------------------------------
                MEMSET_BYTE Adr.GameState, 0, Size.GameState                    ; очистка состояний игры
                MEMSET_BYTE Adr.GameSession, 0, \
                            Size.GameSession + Size.InputRuntime                ; очистка сессии игры и состояний ввода (FInputRuntime)

                ; -----------------------------------------
                ; установка дефолтной конфигурации
                ; -----------------------------------------
                LD HL, .DefaultConfig
                LD DE, Adr.GameConfig
                LD BC, FGameConfig
                CALL Memcpy.FastLDIR

                ; -----------------------------------------
                ; установка слота сохранения по умолчанию
                ; -----------------------------------------
                LD A, SAVE_SLOT_0
                LD (GameSession.SaveSlotID), A

                ; ToDo: SaveSlot не должен находиться в текущей структуре, так как это временная структура,
                ;       которая формируется после загрузки или перед сохранением соответственно.
                ;       При вынесении необходимо пересмотреть инициализацию зависимых полей FGameSession
                ; см. FGameSession.
                LD HL, .DefaultSlot
                LD DE, GameSession.SaveSlot
                LD BC, FSaveSlot
                CALL Memcpy.FastLDIR

                ; -----------------------------------------
                ; инициализация
                ; -----------------------------------------
                CALL Input                                                      ; инициализация управления
                ; CALL Core.Tables.TG_PRNG                                        ; пока отключена - генерация таблицы PRNG
                CALL Core.Tables.TG_ScrAdr                                      ; генерация адресов экрана
                CALL Core.Tables.TG_ShiftTable                                  ; генерация таблицы сдвигов
                CALL Core.Tables.TG_ByteMirror                                  ; генерация таблицы зеркальных байт
                CALL Core.Tables.TG_MulSprTable                                 ; генерация таблицы умножения для спрайтов
                SET_RENDER_TO_SHADOW_SCREEN                                     ; установка работы с теневым экраном
                
                ; инициализация работы с объектами
                SET_PAGE_OBJECT                                                 ; включить страницу работы с объектами
                CALL Object.Initialize
                CALL TickScheduler.Initialize                                   ; инициализация планировщика по умолчанию

                DELAY 1
                ; -----------------------------------------
                ; конечная очистка экрана
                ; -----------------------------------------
                CLS SCR_ADR_BASE, 0xFF                                          ; очистка основного экрана
                ATTR_IPB SCR_ADR_BASE, BLACK, WHITE, 0                          ; очистка атрибутов основного экрана
                RET

.DefaultConfig  FGameConfig {
                    ; основные клавиши
                    VK_ENTER,                                                   ; клавиша по умолчанию "меню/пауза"
                    VK_CAPS_SHIFT,                                              ; клавиша по умолчанию "ускорить"
                    VK_EDIT,                                                    ; клавиша по умолчанию "выход"
                    VK_Z,                                                       ; клавиша по умолчанию "выбор"
                    VK_D,                                                       ; клавиша по умолчанию "вправо"
                    VK_A,                                                       ; клавиша по умолчанию "влево"
                    VK_S,                                                       ; клавиша по умолчанию "вниз"
                    VK_W,                                                       ; клавиша по умолчанию "вверх"
                    ; горячие клавиши
                    VK_R,                                                       ; клавиша по умолчанию "книга заклинаний"
                    VK_SPACE,                                                   ; клавиша по умолчанию режима "остановки времени"
                    VK_Q,                                                       ; клавиша перехода к предыдущему
                    VK_E,                                                       ; клавиша перехода к следующему
                    ; игровые настройки
                    {
                        ; игровой процесс
                        {
                            GAMEPLAY_AUTOSAVE_OFF,                              ; автосохранение
                            PLAYBACK_SPEED_DEFAULT                              ; масштаб проигрывания мирового времени
                        },
                        { GRAPHICS_FOG_ANIMATION_ON | GRAPHICS_HEX_GRID_ON },   ; графика
                        { AUDIO_MUSIC_ON },                                     ; звук
                        ; интерфейс
                        {
                            INTERFACE_LANGUAGE_ENGLISH | \
                            INTERFACE_DESC_TRANSPARENT | \
                            INTERFACE_CAMERA_SMOOTH,                            ; флаги интерфейса
                            2                                                   ; скорость скролла тайловой карты
                        },
                        ; управление
                        {
                            INPUT_DEVICE_KEYBOARD,                              ; устройство ввода
                            CURSOR_MIN_SPEED,                                   ; минимальная скорость курсора
                            CURSOR_MAX_SPEED                                    ; максимальная скорость курсора
                        }
                    }
                }

.DefaultSlot    FSaveSlot {
                    {"Default Slot\0"},                                         ; имя слота сохранения
                    ASSETS_ID_MAP_DEBUG,                                        ; идентификатор карты
                    ; информация игрового времени
                    {
                        ; число "мировых тиков" до наступления следующего часа
                        {
                            LOW WORLD_TICKS_PER_HOUR,
                            HIGH WORLD_TICKS_PER_HOUR
                        },
                        12,                                                     ; часы,         [0..23]     число
                        #01,                                                    ; день месяца,  [#01..#31]  BCD
                        #06,                                                    ; месяц,        [0..11]     число, июль
                        613                                                     ; год,          [0..65535]  число
                    },
                }

                endif ; ~_MODULE_CORE_INITIALIZE_CORE_


                ifndef _MODULE_COMBAT_LAUNCH_
                define _MODULE_COMBAT_LAUNCH_
; -----------------------------------------
; запуск "сражения" (холодный запуск)
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Launch:         SAVE_ASSETS_PAGE Kernel.Modules.Combat.Page                     ; сохранение страницы загруженного ресурса

                CALL Launch.Allocate                                            ; выделение памяти таблицы масок столбцов   (0)
                CALL Launch.Generate                                            ; генерация таблицы масок столбцов          (1)
                CALL Launch.Submodules                                          ; загрузка сабмодулей "сражения"
                CALL Launch.LoadPreset                                          ; загрузка пресета поля "сражения"
                CALL Launch.BuildBattlefield                                    ; формирование карты "поля боя"

.Common         ; общая часть холодного и горячего запуска "сражения"
                CALL Launch.Deploy                                              ; развёртывание общего кода "сражения"

                ; проверка наличия буфера статического фона
                LD A, (Combat.States.Battlefield.ScreenBuffer.High)
                OR A
                JP Z, Combat.SharedCode.Loop.Restore                            ; переход, если буфер статического фона не выделен

                CALL Launch.ClearState                                          ; очистка временных состояний "сражения"
                CALL Launch.Window                                              ; отображение окна "сражения"
                CALL Launch.Initialize                                          ; инициализация "сражения"

                RET
                display " - Launch 'Combat':\t\t\t\t\t\t\t= busy [ ", /D, $-Launch, " byte(s) ]"

                endif ; ~_MODULE_COMBAT_LAUNCH_

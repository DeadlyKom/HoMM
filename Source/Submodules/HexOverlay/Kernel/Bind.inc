
                ifndef _SUBMODULES_HEX_OVERLAY_KERNEL_BIND_
                define _SUBMODULES_HEX_OVERLAY_KERNEL_BIND_
KERNEL_ID_COUNTER defl 0                                                        ; счётчик идентификаторов

; идентификаторы функций
                ; ⚠️ ВАЖНО ⚠️ функция с идентификатором 0 автоматически вызывается после релокации ресурса
                BIND_ID_KERNEL HexOverlay.Initialize, Launch                    ; функция запуска (0)
                BIND_ID_KERNEL HexOverlay.Release, Release                      ; освобождение памяти и ресурса сабмодуля
                BIND_ID_KERNEL HexOverlay.DrawHexGrid, Display.HexGrid          ; вывод сетки гексагонов "поля боя"

                endif ; ~_SUBMODULES_HEX_OVERLAY_KERNEL_BIND_

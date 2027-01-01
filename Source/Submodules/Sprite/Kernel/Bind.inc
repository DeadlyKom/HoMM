
                ifndef _SUBMODULES_SPRITE_KERNEL_BIND_
                define _SUBMODULES_SPRITE_KERNEL_BIND_
KERNEL_ID_COUNTER defl 0                                                        ; счётчик идентификаторов

; идентификаторы функций
                ; ⚠️ ВАЖНО ⚠️ функция с идентификатором 0 автоматически вызывается после релокации ресурса
                BIND_ID_KERNEL Sprite.Deploy, Launch                            ; функция запуска (0)
                BIND_ID_KERNEL Sprite.Release, Release                          ; освобождение ресурса сабмодуля

                endif ; ~_SUBMODULES_SPRITE_KERNEL_BIND_

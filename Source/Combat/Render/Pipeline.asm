
                ifndef _COMBAT_RENDER_PIPELINE_
                define _COMBAT_RENDER_PIPELINE_
; -----------------------------------------
; конвейер отображения "поля боя"
; In:
; Out:
; Corrupt:
; Note:
;   ℹ️ код расположен в "общей памяти"
; -----------------------------------------
Pipeline:       ; основной проход отображения "поля боя"

                SET_MODULE_PAGE_Combat                                          ; включить страницу модуля "сражения"

                CALL Combat.Display.Cursor.UpdateHex                            ; обновление положения курсора гексагона

                SET_BUFFER_PAGE_SCREEN_BATTLEFIELD                              ; включение страницы буфера экрана "поля боя"
.Restore        EQU $$$+1
                CALL #0000                                                      ; восстановление отмеченных блоков статического фона

                SET_MODULE_PAGE_Combat                                          ; включить страницу модуля "сражения"
                ; проверка необходимости отображения курсора гексагона
.HexCursorFlag  FLAG_MODIFY 0                                                   ; флаг, требуется отображение курсора гексагона
                CALL C, Combat.Display.Cursor.DrawHex                           ; вызов, если требуется отображение курсора гексагона

                ; CALL Object.Draw

                ; установка флагов готовности кадра и отложенного переключения экранов
                SET_RENDER_FLAGS FRAME_READY | SWAP_PENDING
                RET

                endif ; ~_COMBAT_RENDER_PIPELINE_

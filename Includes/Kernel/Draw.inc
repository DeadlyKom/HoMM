
                ifndef _KERNEL_DRAW_
                define _KERNEL_DRAW_
Draw:
.HexByDL                    EQU Kernel.Hex.HexByDL                                      ; вывод гексагонов по списку отображения
.FogByDL                    EQU Kernel.Hex.FogByDL                                      ; вывод тумана войны по списку отображения гексагонов
.HexDLGeneration            EQU Kernel.Hex.HexDLGeneration                              ; генерация списка отображения гексагонов
.SpriteClipping             EQU Kernel.Sprite.DrawClipping                              ; отображение спрайта с поддержкой обрезки
.SpriteClipping.HL          EQU Kernel.Sprite.DrawClipping.FSprite                      ; отображение спрайта (HL - адрес структуры FSprite)
.SpriteNotClipping.OR_XOR   EQU Kernel.Sprite.DrawNotClipping.OR_XOR                    ; отображение спрайта без поддержки обрезки (OR_XOR)
.SpriteNotClipping          EQU Kernel.Boundary.DrawNotClipping.Bound                   ; отображение спрайта без поддержки обрезки
.SpriteNotBound             EQU Kernel.Boundary.DrawNotClipping.NotBound                ; отображение спрайта без поддержки обрезки (без ограничений)
.SpriteNotBoundSet          EQU Kernel.Boundary.DrawNotClipping.NotBoundSet             ; отображение спрайта без поддержки обрезки (без ограничений)
.NotBoundSpriteAdr          EQU Kernel.Boundary.DrawNotClipping.NotBoundSet.SpriteAdr   ; адрес спрайта для функции отображение спрайта без поддержки обрезки (без ограничений)
.NotBoundCoord              EQU Kernel.Boundary.DrawNotClipping.NotBoundSet.Coord       ; координаты для функции отображение спрайта без поддержки обрезки (без ограничений)
.Composite                  EQU Kernel.Sprite.DrawComposite                             ; отображение композитного спрайта
.Restore                    EQU Kernel.Sprite.Restore                                   ; восстановление фона под спрайтом (только для OR_XOR_SAVE)
.RestoreByScrAdr            EQU Kernel.Sprite.Restore.ByScrAdr                          ; восстановление фона под спрайтом в указанном адресе экрана (только для OR_XOR_SAVE)
                endif ; ~_KERNEL_DRAW_

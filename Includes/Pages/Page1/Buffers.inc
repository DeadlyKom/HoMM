
                ifndef _PAGE_1_BUFFERS_
                define _PAGE_1_BUFFERS_
Buffer:
.Render                         EQU Page1.Buffer.RenderBuffer                               ; обновление Render-буфера
.Memcpy.Tilemap                 EQU Page1.Buffer.Memcpy.TilemapBuffer                       ; копирование блока тайлов в Tile-буфер
.Fog.Make                       EQU Page1.Buffer.Fog.Make                                   ; запуск анимации невидимого гексагона
.Fog.Tick                       EQU Page1.Buffer.Fog.Tick                                   ; обновление анимаций невидимых гексагонов
.Fog.Reset                      EQU Page1.Buffer.Fog.Reset                                  ; сброс буфера анимаций невидимых гексагонов
.Fog.Idle                       EQU Page1.Buffer.RenderBuffer.FogIdle                       ; формирование масок соседей и выбор начальных кадров Idle

BufferUtilities:
.GetFogBit                      EQU Page1.Buffer.Utilities.GetFogBit                        ; получение номера бита разведки группы
.GetRender                      EQU Page1.Buffer.Utilities.GetRenderBuffer                  ; определение адреса Render-буфера по индексу гексагона
.GetIndexRender                 EQU Page1.Buffer.Utilities.GetIndexRender                   ; определение индекса Render-буфера по координатам гексагона
.GetIndexRender.Wrap            EQU Page1.Buffer.Utilities.GetIndexRender.Wrap              ; определение индекса Render-буфера по координатам гексагона    (обёртка)
.GetMapArrayAdr                 EQU Page1.Buffer.Utilities.GetMapArrayAdr                   ; получение адреса массива карты по координатам
.GetMetaArrayAdr                EQU Page1.Buffer.Utilities.GetMetaArrayAdr                  ; получение адреса массива метаданных карты по координатам
.GetHextileID.ByCoord           EQU Page1.Buffer.Utilities.GetHextileID.ByCoord             ; получение идентификатора гексагона по координатам
.GetHextileID.ByCoord.Wrap      EQU Page1.Buffer.Utilities.GetHextileID.ByCoord.Wrap        ; получение идентификатора гексагона по координатам             (обёртка)
.GetSurfaceStepCostByCoord      EQU Page1.Buffer.Utilities.GetSurface.StepCost.ByCoord      ; получение стоимости поверхности по координатам
.GetSurfaceStepCostByCoord.Wrap EQU Page1.Buffer.Utilities.GetSurface.StepCost.ByCoord.Wrap ; получение стоимости поверхности по координатам                (обёртка)
.GetSurfaceProperty             EQU Page1.Buffer.Utilities.GetSurface.Property              ; получение полного свойства поверхности по координатам
.GetSurfaceProperty.Wrap        EQU Page1.Buffer.Utilities.GetSurface.Property.Wrap         ; получение полного свойства поверхности по координатам         (обёртка)
.GetSurface.ByCoord             EQU Page1.Buffer.Utilities.GetSurface.ByCoord               ; получение данных поверхности по координатам гексагона
.UpdateHextile                  EQU Page1.Buffer.Hextile                                    ; обновление Render-буфера указанного гексогонального тайла
.AdjRenderBufCol                EQU Page1.Buffer.AdjRenderBufCol                            ; корректировка столбцов рендер буфера
.SpriteBound                    EQU Page1.Buffer.SpriteBound                                ; обновление Render-буфера указанного bound спрайта
.SpriteBound.Wrap               EQU Page1.Buffer.SpriteBound.Wrap                           ; обновление Render-буфера указанного bound спрайта              (обёртка)
.Reconnaissance                 EQU Page1.Buffer.Reconnaissance                             ; рекогносцировка
.Reconnaissance.Event           EQU Page1.Buffer.Reconnaissance.Event                       ; рекогносцировка                                               (обёртка)
                endif ; ~_PAGE_1_BUFFERS_

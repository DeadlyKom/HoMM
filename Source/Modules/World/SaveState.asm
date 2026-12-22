
                ifndef _MODULE_WORLD_SAVE_STATE_
                define _MODULE_WORLD_SAVE_STATE_
; -----------------------------------------
; сохранение состояния модуля "мира"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ код расположен в модуле "мира"
; -----------------------------------------
SaveState:      ; сохранение индексов спрайтов персонажа в соответствующее место образа мира
                MEMCPY World.SharedCode.Render.Object.Character.Indexes, \
                    World.Adr.Deploy.World + (World.SharedCode.Render.Object.Character.Indexes - Adr.World), \
                    World.SharedCode.Render.Object.Character.Indexes.Size

                ; сохранение индексов спрайтов UI в соответствующее место образа мира
                JP_MEMCPY World.SharedCode.Render.Object.UI.Indexes, \
                    World.Adr.Deploy.World + (World.SharedCode.Render.Object.UI.Indexes - Adr.World), \
                    World.SharedCode.Render.Object.UI.Indexes.Size

                endif ; ~_MODULE_WORLD_SAVE_STATE_

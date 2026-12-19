
                ifndef _SUBMODULES_HEX_OVERLAY_LAUNCH_RELOCATE_
                define _SUBMODULES_HEX_OVERLAY_LAUNCH_RELOCATE_
; -----------------------------------------
; настройка адресов спрайтов подсветки гексагонов "поля боя"
; In:
; Out:
; Corrupt:
;   DE
; Note:
;   ℹ️ необходимо включить страницу сабмодуля подсветки
; -----------------------------------------
Relocate:       ; настройка адреса первого обычного спрайта
                LD DE, Submodules.HexOverlay.Sprites
                LD (Submodules.HexOverlay.Hex.Overlay.DrawField.HextileSprAdr), DE

                ; настройка адреса первого смещённого спрайта
                LD DE, Submodules.HexOverlay.Sprites + COMBAT_HEX_OVERLAY_SIZE
                LD (Submodules.HexOverlay.Hex.Overlay.DrawField.ShiftSprAdr), DE
                RET

                endif ; ~_SUBMODULES_HEX_OVERLAY_LAUNCH_RELOCATE_

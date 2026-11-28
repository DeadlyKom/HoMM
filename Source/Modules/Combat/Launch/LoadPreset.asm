
                ifndef _MODULE_COMBAT_LAUNCH_LOAD_PRESET_
                define _MODULE_COMBAT_LAUNCH_LOAD_PRESET_
; -----------------------------------------
; подготовка загрузки пресета поля сражения
; In:
; Out:
;   D - свойство поверхности (FMapSurface.Property)
;   E - проходимость поверхности (FMapSurface.Passability)
;   флаг переполнения сброшен, если выбранный герой отсутствует
; Corrupt:
;   HL, DE, BC, AF, HL', BC', AF', IX, IY
; -----------------------------------------
LoadPreset:     ; проверка наличия выбранного героя
                LD A, (GameState.PlayerActions + FPlayerActions.SelectedHeroID) ; получение идентификатора выбранного героя
                CP CHARACTER_ID_NONE
                RET Z                                                           ; выход, если выбранный герой отсутствует
                LD E, A

                ; -----------------------------------------
                ; получить позицию персонажа в гексагонах
                ; In:
                ;   E  - индекс персонажа (CharacterID)
                ; Out:
                ;   DE - координаты персонажа (D - y, E - x) в гексах
                ; Corrupt:
                ;   HL, DE, AF, IX, IY
                ; -----------------------------------------
                CALL_IN_PAGE Page.Object, Character.Utilities.GetPosHexagon.Wrap

                ; -----------------------------------------
                ; получение данных поверхности по координатам гексагона
                ; In:
                ;   DE - координаты гексагона (D - y, E - x)
                ; Out:
                ;   D  - свойство поверхности (FMapSurface.Property)
                ;   E  - проходимость поверхности (FMapSurface.Passability)
                ; Corrupt:
                ;   HL, BC, AF, HL', AF'
                ; -----------------------------------------
                CALL_IN_PAGE Page.Page1, BufferUtilities.GetSurface
                SCF                                                             ; установка флага, удалось определить данные поверхности
                RET

                endif ; ~_MODULE_COMBAT_LAUNCH_LOAD_PRESET_

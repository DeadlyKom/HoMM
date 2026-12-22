
                ifndef _MODULE_COMBAT_LAUNCH_GENERATE_
                define _MODULE_COMBAT_LAUNCH_GENERATE_
; -----------------------------------------
; подготовка таблицы масок столбцов экранных блоков "сражения"
; In:
;   HL - адрес начала таблицы
; Out:
;   HL - адрес первого байта за таблицей
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   ℹ️ адрес исполнения неизвестен
; -----------------------------------------
Generate:       ; настройка адреса таблицы масок столбцов
                LD (Combat.Utilities.BoundScrBlock.Calculate.ColumnMasks), HL
                ; JP Combat.Tables.TG_ColumnMasks                                 ; генерация таблицы масок столбцов
                include "Source/TableGeneration/TG_CombatColumnMasks.asm"

                endif ; ~_MODULE_COMBAT_LAUNCH_GENERATE_

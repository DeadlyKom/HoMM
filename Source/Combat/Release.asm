
                ifndef _COMBAT_RELEASE_
                define _COMBAT_RELEASE_
; -----------------------------------------
; освобождение ресурсов и модуля "сражения"
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF, AF', IX
; Note:
;   ℹ️ код расположен в "общей памяти"
;   перед вызовом необходимо завершить использование модуля
;   возврат должен выполняться в код вне освобождаемого модуля
; -----------------------------------------
Release:        ; освобождение сабмодулей перед освобождением модуля
                LD A, (Kernel.Modules.Combat.Page)
                CALL_IN_PAGE_A Combat.Launch.Submodules.Release

                ; освобождение ресурса модуля "сражения"
                JP_RELEASE_ASSETS_IN_PAGE ASSETS_ID_COMBAT                      ; освобождение ресурса с восстановлением страницы

                endif ; ~_COMBAT_RELEASE_

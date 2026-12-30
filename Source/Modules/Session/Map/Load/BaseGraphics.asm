
                ifndef _MODULE_SESSION_MAP_LOAD_BASE_GRAPHICS_PACKAGES_
                define _MODULE_SESSION_MAP_LOAD_BASE_GRAPHICS_PACKAGES_
; -----------------------------------------
; загрузка базовых графических пакетов
; In:
; Out:
;   A - количество загруженных спрайтов
; Corrupt:
; Note:
;   - включена страница загруженной карты!
; -----------------------------------------
BaseGraphics:   PUSH HL
                PUSH BC

                ; загрузка базовых графических пакетов с сохранением их адресов в резерве модуля "сессии"
                SET_MODULE_PAGE_Session                                         ; включить страницу модуля "сессии"
                LD HL, List.BaseGraphicsPackageIDs
.Buffer         EQU $+1
                LD D, #00                                                       ; старший байт адреса буфера базовых графических пакетов
                LD BC, List.BaseGraphicsPackageIDs.Size
                CALL Session.SharedCode.Load.GraphicsPackages
                
                ; проверка настройки анимации тумана войны
                CHECK_CONFIG_FLAG Graphics, GRAPHICS_FOG_ANIMATION_BIT
                CALL NZ, .LoadFogExplored                                       ; вызов, если анимация тумана включена

                ; восстановление страницы загруженной карты и параметров списка графических пакетов карты
                SET_PAGE_LOADED_MAP                                             ; включить страницу загруженной карты
                POP BC
                POP HL
                LD A, #08                                                       ; всегда резервируем 8 спрайтов
                RET

.LoadFogExplored; загрузка границы тумана и рассеивания с сохранением относительных смещений
                SET_PAGE_ASSETS
                LOAD_ASSETS ASSETS_ID_HEX_FOG_EXPLORED
                RET

List.BaseGraphicsPackageIDs:
                ; список идентификаторов ресурсов графических пакетов
                MAKE_TO_GRAPHICS_PACKAGE BASE_HEX_GRAPHICS_PACKAGE, ASSETS_ID_HEX_FOG_UNEXPLORED
List.BaseGraphicsPackageIDs.Size EQU $-List.BaseGraphicsPackageIDs

                display " - Load base graphics packages:\t\t\t", /A, BaseGraphics, "\t= busy [ ", /D, $-BaseGraphics, " byte(s)  ]"

                endif ; ~_MODULE_SESSION_MAP_LOAD_BASE_GRAPHICS_PACKAGES_
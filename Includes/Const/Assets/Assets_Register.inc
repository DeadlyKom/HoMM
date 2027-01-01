
                ifndef _CONST_ASSETS_REGISTER_
                define _CONST_ASSETS_REGISTER_
ASSETS_ID_COUNTER   defl 0
REG_ASSETS_ID       macro Label?
Label?              EQU ASSETS_ID_COUNTER
ASSETS_ID_COUNTER   = ASSETS_ID_COUNTER + 1
                    endm
REG_ASSETS_ID_DEBUG macro Label?

                    ifdef _DEBUG
                    REG_ASSETS_ID Label?
                    endif

                    endm

                    REG_ASSETS_ID       ASSETS_ID_KERNEL                        ; кернел
                    REG_ASSETS_ID       ASSETS_ID_CORE                          ; модуль - "ядро"
                    REG_ASSETS_ID       ASSETS_ID_PAGE_0                        ; код 0 страницы
                    REG_ASSETS_ID       ASSETS_ID_PAGE_1                        ; код 1 страницы
                    REG_ASSETS_ID       ASSETS_ID_PAGE_3                        ; код 3 страницы
                    REG_ASSETS_ID       ASSETS_ID_PAGE_4                        ; код 4 страницы
                    REG_ASSETS_ID       ASSETS_ID_PROGRESS                      ; модуль - "окно прогресса"
                    REG_ASSETS_ID       ASSETS_ID_PROGRESS_STAGES               ; графика стадий прогресса
                    REG_ASSETS_ID       ASSETS_ID_MAIN_MENU                     ; модуль - "главное меню"
                    REG_ASSETS_ID       ASSETS_ID_MAIN_MENU_GRAPH_PACK_0        ; "главное меню" - графический пакет #00
                    REG_ASSETS_ID       ASSETS_ID_MAIN_MENU_GRAPH_PACK_1        ; "главное меню" - графический пакет #01
                    REG_ASSETS_ID       ASSETS_ID_MAIN_MENU_GRAPH_PACK_2        ; "главное меню" - графический пакет #02
                    REG_ASSETS_ID       ASSETS_ID_FONT_RU_8                     ; русский шрифт 8
                    REG_ASSETS_ID       ASSETS_ID_FONT_RU_8_PARTICLE            ; русский шрифт 8 (для частиц)
                    REG_ASSETS_ID       ASSETS_ID_SESSION                       ; модуль - "сессия"
                    REG_ASSETS_ID       ASSETS_ID_WORLD                         ; модуль - "мир"
                    REG_ASSETS_ID       ASSETS_ID_CHARACTERISTICS               ; модуль - "характеристики"
                    REG_ASSETS_ID       ASSETS_ID_INVENTORY                     ; модуль - "инвентарь"
                    REG_ASSETS_ID       ASSETS_ID_OPTIONS                       ; модуль - "опции"
                    REG_ASSETS_ID       ASSETS_ID_COMBAT                        ; модуль - "сражение"
                    REG_ASSETS_ID       ASSETS_ID_SUBMODULE_CONTOUR             ; сабмодуль - "обводка"
                    REG_ASSETS_ID       ASSETS_ID_SUBMODULE_HEX_OVERLAY         ; сабмодуль - подсветка гексагонов "поля боя"
                    REG_ASSETS_ID       ASSETS_ID_SUBMODULE_SPRITE              ; сабмодуль - регистрация спрайтов
                    REG_ASSETS_ID       ASSETS_ID_DEFAULT_SETTINGS              ; дефолтные настройки объектов
                    REG_ASSETS_ID       ASSETS_ID_CURSOR_PACK                   ; графика: курсора
                    REG_ASSETS_ID       ASSETS_ID_HERO_PACK                     ; графика: героев
                    REG_ASSETS_ID       ASSETS_ID_UI_GAMEPLAY_COMMON_PACK       ; графика: общий UI для Gameplay
                    REG_ASSETS_ID       ASSETS_ID_UI_PAPER_DOLL_MALE_PACK       ; графика: образ персонажа - муржской
                    REG_ASSETS_ID       ASSETS_ID_UI_PAPER_DOLL_FEMALE_PACK     ; графика: образ персонажа - женский
                    REG_ASSETS_ID       ASSETS_ID_UI_ITEMS_PACK                 ; графика: предметов
                    REG_ASSETS_ID       ASSETS_ID_HEX_FOG_EXPLORED              ; графика: граница тумана и рассеивание
                    REG_ASSETS_ID       ASSETS_ID_HEX_FOG_UNEXPLORED            ; графика: туман неисследованных гексагонов
                    REG_ASSETS_ID       ASSETS_ID_HEX_GRASSLANDS                ; графика: гексагонная, природные ландшафты - луга
                    REG_ASSETS_ID       ASSETS_ID_HEX_BATTLEFIELD_GRASSLANDS    ; графика: гексагоны "поля боя" - луга (SURFACE_TYPE_GRASSLANDS)
                    REG_ASSETS_ID       ASSETS_ID_HEX_BATTLEFIELD_FORESTS       ; графика: гексагоны "поля боя" - леса (SURFACE_TYPE_FORESTS)
                    REG_ASSETS_ID       ASSETS_ID_HEX_BATTLEFIELD_MOUNTAINS     ; графика: гексагоны "поля боя" - горы (SURFACE_TYPE_MOUNTAINS)
                    REG_ASSETS_ID       ASSETS_ID_TRIM_BATTLEFIELD_FORESTS      ; графика, обрамление "поля боя" для леса
                    REG_ASSETS_ID       ASSETS_ID_TRIM_BATTLEFIELD_GRASSLANDS   ; графика, обрамление "поля боя" для луга
                    REG_ASSETS_ID       ASSETS_ID_TRIM_BATTLEFIELD_MOUNTAINS    ; графика, обрамление "поля боя" для гор
                    REG_ASSETS_ID       ASSETS_ID_MAP_DEBUG                     ; карта "отладочная"
                    REG_ASSETS_ID       ASSETS_ID_MUSIC_01                      ; музыка "главного меню"
                    REG_ASSETS_ID       ASSETS_ID_MUSIC_02                      ; музыка "игрового процесса"
                    REG_ASSETS_ID       ASSETS_ID_MUSIC_03                      ; музыка "игрового процесса"
                    REG_ASSETS_ID       ASSETS_ID_ITEMS_METADATA_PACK           ; метаданные: предметов
                    REG_ASSETS_ID       ASSETS_ID_ITEMS_TEXT_PACK               ; текст: предметов


                endif ; ~_CONST_ASSETS_REGISTER_

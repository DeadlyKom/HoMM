
                ifndef _BUILDING_ASSETS_MAP_
                define _BUILDING_ASSETS_MAP_
; -----------------------------------------
; регистрация ресурса в карте ресурсов
; In:
;   Label?   - идентификатор ресурса
;   Size?    - размер для регистрации ресурса в байтах
;   SizeSec? - размер файла на диске в секторах
;   Flags?   - флаги
;   Message? - название ресурса для вывода
; -----------------------------------------
REG_BUILD_ASSETS_ID macro Label?, Size?, SizeSec?, Flags?, Message?
                ; -----------------------------------------
                ;      7    6    5    4    3    2    1    0
                ;   +----+----+----+----+----+----+----+----+
                ;   | S6 | S5 | S4 | S3 | S2 | S1 | S0 | AR |
                ;   +----+----+----+----+----+----+----+----+
                ;
                ;   S6-S0   [7..1]      - количество секторов
                ;   AR      [0]         - флаг, архивность ресурса на диске (ASSETS_ARCHIVE)
                ; -----------------------------------------
                ; проверка максимального количества секторов ресурса
                assert (SizeSec?) <= 127, Resource size exceeds 127 sectors

                ; запись количества секторов и флага архивности (ASSETS_ARCHIVE)
                DB ((SizeSec?) << 1) | ((Flags?) & ASSETS_ARCHIVE)

                ; -----------------------------------------
                ;   +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;   | 15 | 14 | 13 | 12 | 11 | 10 |  9 |  8 |   |  7 |  6 |  5 |  4 |  3 |  2 |  1 |  0 |
                ;   +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;   | S13| S12| S11| S10| S9 | S8 | S7 | S6 |   | S5 | S4 | S3 | S2 | S1 | S0 |  0 | MR |
                ;   +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;
                ;   S13-S0  [15..2] - размер ресурса в байтах
                ;   MR      [0]     - флаг, резервирование дополнительной памяти в странице кода (ASSETS_MEMORY_RESERVE)
                ; -----------------------------------------
                ; запись размера ресурса и флага резервирования памяти (ASSETS_MEMORY_RESERVE)
                DW (((Size?) & 0x3FFF) << 2) | (((Flags?) & ASSETS_MEMORY_RESERVE) >> ASSETS_MEMORY_RESERVE_BIT)
                display /D, Label?, Message?, "[ original size: ", /D, Size?, " byte(s),\tdisk space: ", /D, SizeSec?, " sector(s) ]"
                endm
; -----------------------------------------
; регистрация ресурса с дополнительной памятью
; In:
;   ExtraSize?    - дополнительный объём памяти в байтах
;   Label?        - идентификатор ресурса
;   Size?         - размер для регистрации ресурса в байтах
;   OriginalSize? - размер пакета в байтах
;   SizeSec?      - размер файла на диске в секторах
;   Flags?        - флаги
;   Message?      - название ресурса для вывода
; Note:
;   при загрузке архива (ASSETS_ARCHIVE) без резервирования памяти (ASSETS_MEMORY_RESERVE)
;   в объём дополнительной памяти входят временные 256 байт для распаковки
;   временные 256 байт архивного ресурса не помечаются занятыми и после загрузки доступны следующей аллокации
; -----------------------------------------
REG_BUILD_ASSETS_ID_MEMORY macro ExtraSize?, Label?, Size?, OriginalSize?, SizeSec?, Flags?, Message?
                ; проверка максимального количества секторов ресурса
                assert (SizeSec?) <= 127, Resource size exceeds 127 sectors

                ; -----------------------------------------
                ; расчёт размера ресурса для записи в карту ресурсов

                ; проверка наличия дополнительной памяти у архивного ресурса без резервирования памяти
                if ((ExtraSize?) > 0) && ((Flags?) & ASSETS_ARCHIVE) && !((Flags?) & ASSETS_MEMORY_RESERVE)

                ; исключение из размера ресурса временных 256 байт, учитываемых при поиске свободной области
.SizeAsset      EQU (Size?) - #0100
                else
.SizeAsset      EQU Size?
                endif
                ; -----------------------------------------

                ; проверка размещения размера ресурса в 14 битах
                assert .SizeAsset < BankSize, Resource size must fit in 14 bits

                ; запись количества секторов и флага архивности (ASSETS_ARCHIVE)
                DB ((SizeSec?) << 1) | ((Flags?) & ASSETS_ARCHIVE)

                ; запись размера ресурса и флага резервирования памяти (ASSETS_MEMORY_RESERVE)
                DW ((.SizeAsset & 0x3FFF) << 2) | (((Flags?) & ASSETS_MEMORY_RESERVE) >> ASSETS_MEMORY_RESERVE_BIT)
                display /D, Label?, Message?, "[ original size: ", /D, OriginalSize?, " byte(s),\tdisk space: ", /D, SizeSec?, " sector(s) ] + ", /D, ExtraSize?, " byte(s)"
                endm
; -----------------------------------------
; регистрация ресурса в карте ресурсов для отладочной версии
; In:
;   Label?   - идентификатор ресурса
;   Size?    - размер для регистрации ресурса в байтах
;   SizeSec? - размер файла на диске в секторах
;   Flags?   - флаги
;   Message? - название ресурса для вывода
; Note:
;   ресурс регистрируется при определённом _DEBUG
; -----------------------------------------
REG_BUILD_ASSETS_ID_DEBUG macro Label?, Size?, SizeSec?, Flags?, Message?
                ifdef _DEBUG
                REG_BUILD_ASSETS_ID Label?, Size?, SizeSec?, Flags?, Message?
                endif
                endm

                ORG 0x0000

                REG_BUILD_ASSETS_ID ASSETS_ID_KERNEL, \
                                    Kernel.Size, \
                                    Kernel.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Kernel\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_CORE, \
                                    Core.Size, \
                                    Core.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Core\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_PAGE_0, \
                                    Page0.Size, \
                                    Page0.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Page 0\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_PAGE_1, \
                                    Page1.Size, \
                                    Page1.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Page 1\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_PAGE_3, \
                                    Page3.Size, \
                                    Page3.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Page 3\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_PAGE_4, \
                                    Page4.Size, \
                                    Page4.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Page 4\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_PROGRESS, \
                                    Progress.Size, \
                                    Progress.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Progress window\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_PROGRESS_STAGES, \
                                    Graphics.UI.Progress.Stages.Size, \
                                    Graphics.UI.Progress.Stages.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Progress stages graphics\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MAIN_MENU, \
                                    MainMenu.Size, \
                                    MainMenu.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Main menu\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MAIN_MENU_GRAPH_PACK_0, \
                                    Graphics.UI.MainMenu.Portal.Pack.Frame0_7.Size, \
                                    Graphics.UI.MainMenu.Portal.Pack.Frame0_7.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Main menu (content #01)\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MAIN_MENU_GRAPH_PACK_1, \
                                    Graphics.UI.MainMenu.Portal.Pack.Frame8_11.Size, \
                                    Graphics.UI.MainMenu.Portal.Pack.Frame8_11.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Main menu (content #02)\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MAIN_MENU_GRAPH_PACK_2, \
                                    Graphics.UI.MainMenu.Portal.Pack.Frame12_16.Size, \
                                    Graphics.UI.MainMenu.Portal.Pack.Frame12_16.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Main menu (content #03)\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_FONT_RU_8, \
                                    Graphics.Font.Pack.Ru.Size, \
                                    Graphics.Font.Pack.Ru.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Russian font 8\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_FONT_RU_8_PARTICLE, \
                                    Metadata.Font.Pack.Size, \
                                    Metadata.Font.Pack.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Russian font 8 (for particle)\t\t\t"
                REG_BUILD_ASSETS_ID_MEMORY Session.Size.Work, \
                                    ASSETS_ID_SESSION, \
                                    Session.Size.Asset, \
                                    Session.Size, \
                                    Session.Size.Sector.ar, \
                                    ASSETS_ARCHIVE | ASSETS_MEMORY_RESERVE, \
                                    "  - Session\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_WORLD, \
                                    World.Size, \
                                    World.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - World\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_CHARACTERISTICS, \
                                    Characteristics.Size, \
                                    Characteristics.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Characteristics\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_INVENTORY, \
                                    Inventory.Size, \
                                    Inventory.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Inventory\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_OPTIONS, \
                                    Options.Size, \
                                    Options.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Options\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID_MEMORY Combat.Size.Work, \
                                    ASSETS_ID_COMBAT, \
                                    Combat.Size.Asset, \
                                    Combat.Size, \
                                    Combat.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Combat\t\t\t\t\t\t"
                REG_BUILD_ASSETS_ID_MEMORY Submodules.Contour.Size.Work, \
                                    ASSETS_ID_SUBMODULE_CONTOUR, \
                                    Submodules.Contour.Size.Asset, \
                                    Submodules.Contour.Size, \
                                    Submodules.Contour.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Submodules Contour\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_SUBMODULE_HEX_OVERLAY, \
                                    Submodules.HexOverlay.Size, \
                                    Submodules.HexOverlay.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Submodules HexOverlay\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_SUBMODULE_SPRITE, \
                                    Submodules.Sprite.Size, \
                                    Submodules.Sprite.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Submodules Sprite\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_DEFAULT_SETTINGS, \
                                    Metadata.Default.Size, \
                                    Metadata.Default.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Object default settings\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_CURSOR_PACK, \
                                    Graphics.Cursor.Size, \
                                    Graphics.Cursor.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Graphics: Cursor\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HERO_PACK, \
                                    Graphics.Hero.Size, \
                                    Graphics.Hero.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Graphics: Hero\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_UI_GAMEPLAY_COMMON_PACK, \
                                    Graphics.UI.Gameplay.Common.Size, \
                                    Graphics.UI.Gameplay.Common.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Graphics: Gameplay Common\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_UI_PAPER_DOLL_MALE_PACK, \
                                    Graphics.UI.PaperDoll.Male.Size, \
                                    Graphics.UI.PaperDoll.Male.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Graphics: Paper doll 'Male'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_UI_PAPER_DOLL_FEMALE_PACK, \
                                    Graphics.UI.PaperDoll.Female.Size, \
                                    Graphics.UI.PaperDoll.Female.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Graphics: Paper doll 'Female'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_UI_ITEMS_PACK, \
                                    Graphics.UI.Items.Size, \
                                    Graphics.UI.Items.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Graphics: Items\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HEX_FOG_EXPLORED, \
                                    Graphics.Hexagon.World.Fog.Explored.Size, \
                                    Graphics.Hexagon.World.Fog.Explored.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Hexagon Fog: 'Explored'\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HEX_FOG_UNEXPLORED, \
                                    Graphics.Hexagon.World.Fog.Unexplored.Size, \
                                    Graphics.Hexagon.World.Fog.Unexplored.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Hexagon Fog: 'Unexplored'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HEX_GRASSLANDS, \
                                    Graphics.Hexagon.World.NaturalLandscapes.Grasslands.Size, \
                                    Graphics.Hexagon.World.NaturalLandscapes.Grasslands.Size.Sec.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Hexagon NaturalLandscapes: 'Grasslands'\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HEX_BATTLEFIELD_GRASSLANDS, \
                                    Graphics.Hexagon.Battlefield.Grasslands.Size, \
                                    Graphics.Hexagon.Battlefield.Grasslands.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Hexagon Battlefield: 'Grasslands'\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HEX_BATTLEFIELD_FORESTS, \
                                    Graphics.Hexagon.Battlefield.Forests.Size, \
                                    Graphics.Hexagon.Battlefield.Forests.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Hexagon Battlefield: 'Forests'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_HEX_BATTLEFIELD_MOUNTAINS, \
                                    Graphics.Hexagon.Battlefield.Mountains.Size, \
                                    Graphics.Hexagon.Battlefield.Mountains.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Hexagon Battlefield: 'Mountains'\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_TRIM_BATTLEFIELD_FORESTS, \
                                    Graphics.Screen.Battlefield.Forests.Size.ar, \
                                    Graphics.Screen.Battlefield.Forests.Size.Sector.ar, \
                                    ASSETS_ARCHIVE_MANUAL, \
                                    "  - Battlefield Trim: 'Forests'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_TRIM_BATTLEFIELD_GRASSLANDS, \
                                    Graphics.Screen.Battlefield.Grasslands.Size.ar, \
                                    Graphics.Screen.Battlefield.Grasslands.Size.Sector.ar, \
                                    ASSETS_ARCHIVE_MANUAL, \
                                    "  - Battlefield Trim: 'Grasslands'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_TRIM_BATTLEFIELD_MOUNTAINS, \
                                    Graphics.Screen.Battlefield.Mountains.Size.ar, \
                                    Graphics.Screen.Battlefield.Mountains.Size.Sector.ar, \
                                    ASSETS_ARCHIVE_MANUAL, \
                                    "  - Battlefield Trim: 'Mountains'\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MAP_DEBUG, \
                                    Metadata.Map.Debug.Size, \
                                    Metadata.Map.Debug.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Map 'Debug'\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MUSIC_01, \
                                    Sound.Music_01.Size, \
                                    Sound.Music_01.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Music #01\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MUSIC_02, \
                                    Sound.Music_02.Size, \
                                    Sound.Music_02.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Music #02\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_MUSIC_03, \
                                    Sound.Music_03.Size, \
                                    Sound.Music_03.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Music #03\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_ITEMS_METADATA_PACK, \
                                    Metadata.Items.Size, \
                                    Metadata.Items.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Metadata: Items\t\t\t\t\t"
                REG_BUILD_ASSETS_ID ASSETS_ID_ITEMS_TEXT_PACK, \
                                    Text.Items.Size, \
                                    Text.Items.Size.Sector.ar, \
                                    ASSETS_ARCHIVE, \
                                    "  - Text: Items\t\t\t\t\t"
Num             EQU $ / 3                                                       ; количество ресурсов в карте
                ; расчёт количества секторов для трёхбайтовых записей карты
                SIZE_TO_SECTORS Num * 3, Sector
Size            EQU Sector * TRDOS.SECTOR_SIZE                                  ; размер карты ресурсов (кратный 256)

                if PASS = 2
                savetrd TRD_FILENAME, "Resource.#", 0, Num * 3
                endif

                if Num * FAssets > Size.AssetsTable
                error "превышен доступный размер таблицы"                       ; см. ASSETS_MAX
                endif
                

                endif ; ~_BUILDING_ASSETS_MAP_

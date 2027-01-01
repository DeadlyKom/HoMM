                ifndef _MACRO_ASSETS_
                define _MACRO_ASSETS_
; -----------------------------------------
; расчёт адреса расположения ресурса
; In:
;   ID? - идентификатор ресурса
; Out:
;   IX  - адрес структуры FAssets
; Corrupt:
; -----------------------------------------
ASSETS_ADR      macro Reg?, ID?
                LD Reg?, Adr.AssetsTable | (ID? << 3)
                endm
; -----------------------------------------
; расчёт адреса расположения ресурса
; In:
;   A  - идентификатор ресурса
; Out:
;   IX - адрес структуры FAssets
; Corrupt:
; -----------------------------------------
ASSETS_ADR_A    macro
                LD IXL, A
                LD IXH, HIGH Adr.AssetsTable >> 3
                ADD IX, IX  ; x2
                ADD IX, IX  ; x4
                ADD IX, IX  ; x8
                endm
; -----------------------------------------
; расчёт адреса расположения ресурса
; In:
;   Reg? - регистр в котором хранится идентификатор ресурса
; Out:
;   IX   - адрес структуры FAssets
; Corrupt:
; -----------------------------------------
ASSETS_ADR_REG  macro Reg?
                LD IXL, Reg?
                LD IXH, HIGH Adr.AssetsTable >> 3
                ADD IX, IX  ; x2
                ADD IX, IX  ; x4
                ADD IX, IX  ; x8
                endm
; -----------------------------------------
; перенос драйвера TR-DOS во временный буффер
; In:
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Node:
;   включить страницу (с хранением данных о ресурсах)
; -----------------------------------------
ASSETS_TRDOS    macro
                LD HL, Adr.Stash_TRDOS
                LD DE, Adr.ExtraBuffer
                LD BC, Size.Stash_TRDOS
                CALL Memcpy.FastLDIR
                endm
; -----------------------------------------
; включить страницу расположения менеджера ресурсов
; In:
; Out:
;   IX - адрес структуры FAssets
; Corrupt:
;   BC, AF
; -----------------------------------------
SET_PAGE_ASSETS macro
                LD A, Page.AssetManager
                SET_PAGE_A
                endm
; -----------------------------------------
; сохранение страницы загруженного ресурса
; In:
;   Destination? - адрес сохранения страницы
; Out:
; Corrupt:
;   AF
; -----------------------------------------
SAVE_ASSETS_PAGE macro Destination?
                LD A, (GameState.Assets + FAssets.Address.Page)
                LD (Destination?), A
                endm
; -----------------------------------------
; сохранение адреса загруженного ресурса
; In:
;   Destination? - адрес назначения
; Out:
; Corrupt:
;   HL
; -----------------------------------------
SAVE_ASSETS_ADDRESS macro Destination?
                LD HL, (GameState.Assets + FAssets.Address.Adr)
                LD (Destination?), HL
                endm
; -----------------------------------------
; установка загрузки ресурса
; In:
;   ID?      - идентификатор ресурса
;   Page?    - страница расположения ресурса
;   Address? - адрес расположения ресурса
; Out:
;   IX       - адрес структуры FAssets
; Corrupt:
; Node:
;   включить страницу (с хранением данных о ресурсах)
; -----------------------------------------
SET_LOAD_ASSETS macro ID?, Page?, Address?
                ; подготовка к загрузке
                ASSETS_ADR IX, ID?

                ; Page?
                ;
                ;      7    6    5    4    3    2    1    0
                ;   +----+----+----+----+----+----+----+----+
                ;   | 0  | 0  | 0  | A7 | A6 | A5 | A4 | A3 |
                ;   +----+----+----+----+----+----+----+----+
                ;
                ;   A7-A3   [4..0]      - страница памяти 16кб
                ;                         часть адреса хранения битовой маски
                ;   
                ; Address?
                ;
                ;   +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;  | 15 | 14 | 13 | 12 | 11 | 10 |  9 |  8 |   |  7 |  6 |  5 |  4 |  3 |  2 |  1 |  0 |
                ;  +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;  | 1  | 1  | A2 | A1 | A0 | B2 | B1 | B0 |   | X  | X  | X  | X  | X  | X  | X  | X  |
                ;  +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;
                ;   A2-A0   [13..11]    - адрес
                ;                         часть адреса хранения битовой маски
                ;   B2-B0   [10..8]     - адрес
                ;                         номер бита в байте (обратный)

.Page           defl (Page?)
.HighAddress    defl HIGH (Address?)
                if .Page == PAGE_2 || .Page == PAGE_5
.Page           = ASSETS_NOT_SWITCH
                else
.HighAddress    = 0xC0 | .HighAddress
                endif

                ; сохранение линейного адреса размещения ресурса
                LD (IX + FAssets.Address.Page), .Page
                LD (IX + FAssets.Address.Adr.Low), LOW Address?
                LD (IX + FAssets.Address.Adr.High), .HighAddress
                RES ASSETS_ALLOCATION_BIT, (IX + FAssets.Address.Page)          ; сброс флага (не требуется автоматическая аллокация)
                endm
; -----------------------------------------
; установка загрузки ресурса
; In:
;   Reg?     - регистр в котором хранится идентификатор ресурса
;   Page?    - страница расположения ресурса
;   Address? - адрес расположения ресурса
; Out:
;   IX       - адрес структуры FAssets
; Corrupt:
; Node:
;   включить страницу (с хранением данных о ресурсах)
; -----------------------------------------
SET_LOAD_ASSETS_REG macro Reg?, Page?, Address?
                ; подготовка к загрузке
                ASSETS_ADR_REG Reg?

                ; Page?
                ;
                ;      7    6    5    4    3    2    1    0
                ;   +----+----+----+----+----+----+----+----+
                ;   | 0  | 0  | 0  | A7 | A6 | A5 | A4 | A3 |
                ;   +----+----+----+----+----+----+----+----+
                ;
                ;   A7-A3   [4..0]      - страница памяти 16кб
                ;                         часть адреса хранения битовой маски
                ;   
                ; Address?
                ;
                ;   +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;  | 15 | 14 | 13 | 12 | 11 | 10 |  9 |  8 |   |  7 |  6 |  5 |  4 |  3 |  2 |  1 |  0 |
                ;  +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;  | 1  | 1  | A2 | A1 | A0 | B2 | B1 | B0 |   | X  | X  | X  | X  | X  | X  | X  | X  |
                ;  +----+----+----+----+----+----+----+----+   +----+----+----+----+----+----+----+----+
                ;
                ;   A2-A0   [13..11]    - адрес
                ;                         часть адреса хранения битовой маски
                ;   B2-B0   [10..8]     - адрес
                ;                         номер бита в байте (обратный)

.Page           defl (Page?)
.HighAddress    defl HIGH (Address?)
                if .Page == PAGE_2 || .Page == PAGE_5
.Page           = ASSETS_NOT_SWITCH
                else
.HighAddress    = 0xC0 | .HighAddress
                endif

                ; сохранение линейного адреса размещения ресурса
                LD (IX + FAssets.Address.Page), .Page
                LD (IX + FAssets.Address.Adr.Low), LOW Address?
                LD (IX + FAssets.Address.Adr.High), .HighAddress
                RES ASSETS_ALLOCATION_BIT, (IX + FAssets.Address.Page)          ; сброс флага (не требуется автоматическая аллокация)
                endm
; -----------------------------------------
; загрузка ресурса
; In:
;   ID? - идентификатор ресурса
;   IX  - адрес структуры FAssets
; Out:
;   HL - адрес загрузки/распаковки
; Corrupt:
; -----------------------------------------
LOAD_ASSETS     macro ID?
                LD A, ID?
                ; -----------------------------------------
                ; загрузка ресурса
                ; In:
                ;   A  - идентификатор ресурса
                ; Out:
                ;   HL - адрес загруженного ресурса
                ;   IX - адрес структуры FAssets
                ;   флаг переполнения установлен, если не удалось найти необходимого размера непрерывную область ОЗУ
                ;   иначе установлена страница загруженного ресурса, рег. пара HL указывает адрес
                ; Note:
                ;   ℹ️ необходимо включить страницу с данными о доступной ОЗУ
                ; -----------------------------------------
                CALL AssetsManager.Load                                         ; загрузка ресурса
                CALL C, AssetsManager.TryToFree                                 ; попытка освободить память под ресурс в случае ошибочной загрузки
                DEBUG_BREAK_POINT_C                                             ; ошибка загрузки ресурса
                endm
; -----------------------------------------
; загрузка ресурса
; In:
;   A - идентификатор ресурса
; Out:
;   HL - адрес загрузки/распаковки
; Corrupt:
; -----------------------------------------
LOAD_ASSETS_A   macro
                ; -----------------------------------------
                ; загрузка ресурса
                ; In:
                ;   A  - идентификатор ресурса
                ; Out:
                ;   HL - адрес загруженного ресурса
                ;   IX - адрес структуры FAssets
                ;   флаг переполнения установлен, если не удалось найти необходимого размера непрерывную область ОЗУ
                ;   иначе установлена страница загруженного ресурса, рег. пара HL указывает адрес
                ; Note:
                ;   ℹ️ необходимо включить страницу с данными о доступной ОЗУ
                ; -----------------------------------------
                CALL AssetsManager.Load                                         ; загрузка ресурса
                CALL C, AssetsManager.TryToFree                                 ; попытка освободить память под ресурс в случае ошибочной загрузки
                DEBUG_BREAK_POINT_C                                             ; ошибка загрузки ресурса
                endm
; -----------------------------------------
; загрузка ресурса
; In:
;   Reg? - регистр в котором хранится идентификатор ресурса
;   IX   - адрес структуры FAssets
; Out:
;   HL   - адрес загрузки/распаковки
; Corrupt:
; Note:
;   - портит данные буферов начиная с Adr.ExtraBuffer (TR-DOS)
; -----------------------------------------
LOAD_ASSETS_REG macro Reg?
                LD A, Reg?
                ; -----------------------------------------
                ; загрузка ресурса
                ; In:
                ;   A  - идентификатор ресурса
                ; Out:
                ;   HL - адрес загруженного ресурса
                ;   IX - адрес структуры FAssets
                ;   флаг переполнения установлен, если не удалось найти необходимого размера непрерывную область ОЗУ
                ;   иначе установлена страница загруженного ресурса, рег. пара HL указывает адрес
                ; Note:
                ;   ℹ️ необходимо включить страницу с данными о доступной ОЗУ
                ; -----------------------------------------
                CALL AssetsManager.Load                                         ; загрузка ресурса
                CALL C, AssetsManager.TryToFree                                 ; попытка освободить память под ресурс в случае ошибочной загрузки
                DEBUG_BREAK_POINT_C                                             ; ошибка загрузки ресурса
                endm
; -----------------------------------------
; загрузка ресурса (находясь в странице)
; In:
;   A - идентификатор ресурса
; Out:
; Corrupt:
; -----------------------------------------
LOAD_ASSETS_IN_PAGE_A macro
                CALL Func.LoadAssetInPage
                endm
JP_LOAD_ASSETS_IN_PAGE_A macro
                JP Func.LoadAssetInPage
                endm
; -----------------------------------------
; загрузка ресурса (находясь в странице)
; In:
;   ID? - идентификатор ресурса
; Out:
; Corrupt:
; -----------------------------------------
LOAD_ASSETS_IN_PAGE macro ID?
                LD A, ID?
                LOAD_ASSETS_IN_PAGE_A
                endm
; -----------------------------------------
; загрузка ресурса, с копированием блока ресурса в буфер (находясь в странице)
; In:
;   ID?     - идентификатор ресурса
;   Offset? - смещение блока от начала ресурса
;   Buffer? - адрес буфера (ниже #C000)
;   Size?   - размер блока
; Out:
;   HL - адрес блока в ресурсе
;   DE - адрес буфера
; Corrupt:
;   HL, DE, BC, AF, AF'
; -----------------------------------------
LOAD_ASSET_BLOCK_IN_PAGE macro ID?, Offset?, Buffer?, Size?
                LD A, ID?
                LD HL, Offset?
                LD DE, Buffer?
                LD BC, Size?
                CALL Func.LoadAssetBlockInPage
                endm
; -----------------------------------------
; освобождение ресурса
; In:
;   A - идентификатор ресурса
; Out:
; Corrupt:
; -----------------------------------------
RELEASE_ASSET_A macro
                CALL AssetsManager.ReleaseAsset
                endm
JP_RELEASE_ASSET_A macro
                JP AssetsManager.ReleaseAsset
                endm
; -----------------------------------------
; освобождение ресурса
; In:
;   ID? - идентификатор ресурса
; Out:
; Corrupt:
; -----------------------------------------
RELEASE_ASSET   macro ID?
                LD A, ID?
                RELEASE_ASSET_A
                endm
JP_RELEASE_ASSET macro ID?
                LD A, ID?
                JP_RELEASE_ASSET_A
                endm
; -----------------------------------------
; освобождение ресурса (находясь в странице)
; In:
;   ID? - идентификатор ресурса
; Out:
; Corrupt:
; -----------------------------------------
RELEASE_ASSETS_IN_PAGE macro ID?
                LD A, ID?
                CALL Func.ReleaseAssetInPage
                endm
JP_RELEASE_ASSETS_IN_PAGE macro ID?
                LD A, ID?
                JP Func.ReleaseAssetInPage
                endm
; -----------------------------------------
; пометка ресурса как невостребованного (находясь в странице)
; In:
;   ID? - идентификатор ресурса
; Out:
; Corrupt:
;   BC, AF, AF', IX
; -----------------------------------------
MARK_ASSETS_UNCLAIMED_IN_PAGE macro ID?
                LD A, ID?
                CALL Func.MarkAsUnclaimedInPage
                endm
JP_MARK_ASSETS_UNCLAIMED_IN_PAGE macro ID?
                LD A, ID?
                JP Func.MarkAsUnclaimedInPage
                endm
; -----------------------------------------
; проверка перед запуском ресурса
; In:
;   ID? - идентификатор ресурса
; Out:
;   A - идентификатор ресурса
; Corrupt:
;   BC, AF, IX
; -----------------------------------------
PRE_LAUNCH_CHECK macro ID?
                LD A, ID?
                CALL Func.PreLaunchCheck
                endm
; -----------------------------------------
; загрузка ресурса и запуск
; In:
;   ID? - идентификатор ресурса
;   IX  - адрес структуры FAssets
; Out:
; Corrupt:
; -----------------------------------------
LOAD_EXE_ASSETS macro ID?
                LD A, ID?
                CALL AssetsManager.Load                                         ; загрузка ресурса
                CALL C, AssetsManager.TryToFree                                 ; попытка освободить память под ресурс в случае ошибочной загрузки
                DEBUG_BREAK_POINT_C                                             ; ошибка загрузки ресурса
                LD B, #00                                                       ; выбор функции автостарта для повторного запуска
                JP Func.LaunchAsset                                             ; запуск загруженного блока
                endm
; -----------------------------------------
; загрузка модуля или возобновление его работы
; In:
;   ID?     - идентификатор ресурса
;   Resume? - бинд функции повторного запуска
; Out:
; Corrupt:
;   зависит от загрузчика и вызываемой функции
; Note:
;   - новый экземпляр ресурса проходит релокацию и запускает функцию с биндом 0
;   - повторный запуск уже релокированного ресурса вызывает функцию с биндом Resume?
;   - пометка ресурса невостребованным сохраняет возможность повторного запуска
;   - после полной выгрузки и новой загрузки снова вызывается функция с биндом 0
; -----------------------------------------
LOAD_OR_RESUME_ASSETS macro ID?, Resume?
                ; загрузка ресурса или получение уже загруженного экземпляра
                LD A, ID?
                CALL AssetsManager.Load
                CALL C, AssetsManager.TryToFree                                 ; переход, если загрузчику не хватило непрерывной области ОЗУ
                DEBUG_BREAK_POINT_C                                             ; ошибка загрузки ресурса

                ; передача бинда повторного запуска после работы загрузчика
                LD B, Resume?
                JP Func.LaunchAsset                                             ; запуск нового или возобновление загруженного модуля
                endm
; -----------------------------------------
; загрузка ресурса и запуск
; In:
;   AssetID? - идентификатор ресурса
;   Func?    - имя бинд функции
; Out:
; Corrupt:
; -----------------------------------------
EXE_ASSETS_NOT_PARAM macro AssetID?, Func?
                LD HL, .Continue + 3
                PUSH HL
                PUSH_PAGE                                                       ; сохранение номера страницы в стеке
                LD HL, SetPageInStack
                PUSH HL
                LD A, Func?
                PUSH AF
                LD A, AssetID?
.Continue       JP Func.ExeAssetCode
                endm
JP_EXE_ASSETS_NOT_PARAM macro AssetID?, Func?
                PUSH_PAGE                                                       ; сохранение номера страницы в стеке
                LD HL, SetPageInStack
                PUSH HL
                LD A, Func?
                PUSH AF
                LD A, AssetID?
.Continue       JP Func.ExeAssetCode
                endm
; -----------------------------------------
; запуск функции ресурса
; In:
;   SP+0     - 16-битный аргумент
;   AssetID? - идентификатор ресурса
; Out:
; Corrupt:
; -----------------------------------------
EXE_ASSET_FUNCTION_ONE_PARAM macro AssetID?
                LD HL, .Continue + 3
                EX (SP), HL
                PUSH_PAGE                                                       ; сохранение номера страницы в стеке
                PUSH HL
                LD HL, SetPageInStack
                EX (SP), HL
                PUSH HL
                LD A, AssetID?
.Continue       JP Func.ExeAssetCode
                endm
JP_EXE_ASSET_FUNCTION_ONE_PARAM macro AssetID?
                CALL GetPage                                                    ; получение текущей страницы исходника
                LD H, A
                EX (SP), HL
                PUSH HL
                LD HL, SetPageInStack
                EX (SP), HL
                PUSH HL
                LD A, AssetID?
                JP Func.ExeAssetCode
                endm
; -----------------------------------------
; запуск функции ресурса
; In:
;   SP+0     - FunctionID, снимается диспетчером ресурса
;   SP+2     - параметр вызываемой функции
;   AssetID? - идентификатор ресурса
; Out:
; Corrupt:
;   HL, DE, BC, AF
; Note:
;   после диспетчеризации SP+0 указывает на второй параметр
;   вызываемая функция должна снять его со стека перед RET
; -----------------------------------------
EXE_ASSETS_FUNCTION_TWO_PARAMS macro AssetID?, Func?
                POP DE                                                          ; первый параметр (FunctionID)
                POP BC                                                          ; второй параметр
                LD HL, .Continue + 3
                PUSH HL                                                         ; адрес продолжения после возврата из ресурса
                PUSH_PAGE                                                       ; сохранение номера страницы в стеке
                LD HL, SetPageInStack
                PUSH HL                                                         ; адрес восстановления страницы
                PUSH BC                                                         ; второй параметр функции
                PUSH DE                                                         ; FunctionID для диспетчера ресурса
                LD A, AssetID?
.Continue       JP Func.ExeAssetCode
                endm
; -----------------------------------------
; переход к функции ресурса с двумя параметрами в стеке
; In:
;   SP+0 - FunctionID, снимается диспетчером ресурса
;   SP+2 - параметр вызываемой функции
; Corrupt:
;   HL, DE, BC, AF
; Note:
; -----------------------------------------
JP_EXE_ASSET_FUNCTION_TWO_PARAMS macro AssetID?
                POP DE                                                          ; первый параметр (FunctionID)
                POP HL                                                          ; второй параметр
                PUSH_PAGE                                                       ; сохранение номера страницы исходника
                LD BC, SetPageInStack
                PUSH BC                                                         ; адрес восстановления страницы
                PUSH HL                                                         ; второй параметр функции
                PUSH DE                                                         ; FunctionID для диспетчера ресурса
                LD A, AssetID?
                JP Func.ExeAssetCode
                endm
; -----------------------------------------
; отметить область ОЗУ как занятая
; In:
;   Page?    - страница области
;   Address? - адрес области
;   Size?    - размер области (занимаемой)
; Out:
; Corrupt:
;   HL, BC, AF
; -----------------------------------------
MARK_RAM        macro Page?, Address?, Size?
                ; -----------------------------------------
                ; отметить занятую область данными в доступной ОЗУ (принудительно)
                ; In:
                ;   L - смещение расположения бита линейного адреса
                ;   C - количество блоков по 256 байт
                ;   B - номер бита линейного адреса (0..7)
                ; -----------------------------------------
                LD L, (((Page?) << 14) | ((Address?) & 0x3FFF)) >> 11
                LD BC, (((~(((Address?) & #3FFF) >> 8)) & #07) << 8) | \
                        (((Size?) + TRDOS.SECTOR_SIZE - 1) / TRDOS.SECTOR_SIZE)
                CALL AssetsManager.Mark.Force                                   ; отметить область ОЗУ как занятая
                endm
; -----------------------------------------
; сохранение идентификатора последнего загруженного ресурса
; In:
; Out:
; Corrupt:
; -----------------------------------------
ASSETS_PUSH     macro
                LD A, (GameState.AssetID)                                       ; идентификатора последнего загруженного ресурса
                PUSH AF
                endm
; -----------------------------------------
; восстановление ранее загруженного ресурса
; In:
; Out:
; Corrupt:
; -----------------------------------------
ASSETS_POP      macro
                POP AF
                LOAD_ASSETS_A
                endm

                endif ; ~_MACRO_ASSETS_

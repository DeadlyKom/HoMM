
                ifndef _CONST_ASSETS_FLAGS_
                define _CONST_ASSETS_FLAGS_
; -----------------------------------------
;   флаги ресурсов
; -----------------------------------------
ASSETS_ARCHIVE_BIT      EQU 0x00                                                ; флаг, архивности ресурса на диске
ASSETS_LOAD_BIT         EQU 0x01                                                ; флаг, загруженности ресурса в память
ASSETS_MARKED_BIT       EQU 0x07                                                ; флаг, помечен как невостребованный (в поле страницы адреса)
ASSETS_ALLOCATION_BIT   EQU 0x06                                                ; флаг, необходимости аллокации ресурса
                                                                                ;   0 - не требуется автоматическая аллокация
                                                                                ;   1 - требуется автоматическая аллокация
ASSETS_NOT_SWITCH_BIT   EQU 0x05                                                ; флаг, не требуется переключать страницу (она лежит в адресном пространстве)
ASSETS_MEMORY_RESERVE_BIT EQU 0x07                                              ; флаг, загрузка ресурса с резервированием дополнительной памяти в странице кода
ASSETS_SECTORS_MASK     EQU %01111111                                           ; маска количества секторов
ASSETS_MEMORY_RESERVE   EQU 1 << ASSETS_MEMORY_RESERVE_BIT
ASSETS_ARCHIVE          EQU 1 << ASSETS_ARCHIVE_BIT
ASSETS_ORIGINAL         EQU 0 << ASSETS_ARCHIVE_BIT
ASSETS_ARCHIVE_MANUAL   EQU ASSETS_ORIGINAL                                     ; сжатый ресурс, распаковка вызывающим кодом
ASSETS_NOT_SWITCH       EQU 1 << ASSETS_NOT_SWITCH_BIT
ASSETS_NONE             EQU 0xFF                                                ; идентификатор отсутствующего ресурса
ASSETS_EMPTY_ELEMENT    EQU 0xFF
ASSETS_MAX              EQU 128                                                 ; максимальное количество ресурсов

                endif ; ~_CONST_ASSETS_FLAGS_

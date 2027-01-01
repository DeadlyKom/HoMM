
                ifndef _KERNEL_SPRITE_
                define _KERNEL_SPRITE_
Sprite:                     ; регистрация спрайтов
.Initialize                 EQU Submodules.Sprite.Initialize                    ; инициализация массива информации о спрайтах SpriteInfoBuffer
.Add                        EQU Submodules.Sprite.Add                           ; добавление спрайта
.Copy                       EQU Submodules.Sprite.Copy                          ; копирование структуры FSprite в буфер SpriteInfoBuffer
.FindGraphHeader            EQU Submodules.Sprite.FindGraphHeader               ; поиск графического заголовка
.FindGraphHeader.HeaderNum  EQU Submodules.Sprite.FindGraphHeader.HeaderNum     ; количество заголовков графики FGraphicHeader
.FindGraphHeader.HeaderAdr  EQU Submodules.Sprite.FindGraphHeader.HeaderAdr     ; адрес массива заголовков графики FGraphicHeader
.FillSpriteIndices          EQU Submodules.Sprite.FillSpriteIndices             ; заполнение массива индексов спрайтов, согласно указанной последовательности

                endif ; ~_KERNEL_SPRITE_

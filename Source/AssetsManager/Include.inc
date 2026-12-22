
                ifndef _ASSETS_MANAGER_INCLUDE_
                define _ASSETS_MANAGER_INCLUDE_

                module AssetsManager
                ; -----------------------------------------
                ; жизненный цикл ресурса
                ;
                ;       ┌──────────── ReleaseAsset ──────────┐
                ;       ▼                                    │
                ;  не загружен ───────── Load ──────────► загружен
                ;       ▲                                  │   ▲
                ;       │                  MarkAsUnclaimed │   │ Load
                ;       │                                  ▼   │
                ;       └──────────── ReleaseAsset ─── невостребован
                ;
                ; регистрация ресурса (Initialize)
                ;   при инициализации менеджер читает с диска карту ресурсов и заполняет таблицу
                ;   сам ресурс на этом этапе ещё не загружен
                ;
                ; загрузка с диска (Load)
                ;   при первом обращении менеджер загружает ресурс в память, при необходимости
                ;   распаковывает его и возвращает адрес загруженного ресурса
                ;
                ; пометка ресурса как невостребованного (MarkAsUnclaimed)
                ;   если ресурс временно не нужен, его можно пометить как невостребованный
                ;   ресурс остаётся в памяти и сохраняет все внесённые изменения
                ;
                ; повторное использование (Load)
                ;   пока ресурс загружен, менеджер возвращает его прежний адрес без чтения с диска
                ;   если ресурс был помечен как невостребованный, менеджер снимает пометку
                ;
                ; выгрузка ресурса (ReleaseAsset)
                ;   менеджер освобождает память загруженного ресурса независимо от наличия пометки
                ;   запись о ресурсе остаётся в таблице, при следующем обращении ресурс загружается с диска
                ; -----------------------------------------
Begin:          EQU $
                include "Core.asm"
                include "Load.asm"
                include "Mark.asm"
                include "Release.asm"
                include "CheckFree.asm"
                include "TryToFree.asm"
                include "MemRelease.asm"
                include "Allocation.asm"
                include "SelectDisk.asm"
                include "FindFreeMem.asm"
                include "MemAllocation.asm"
                include "MarkAsUnclaimed.asm"
                include "FindInitialBlock.asm"
Size            EQU $-Begin
                display " - Assets manager: \t\t\t\t\t", /A, Begin, "\t= busy [ ", /D, Size, " byte(s)  ]"
                endmodule

                endif ; ~ _ASSETS_MANAGER_INCLUDE_

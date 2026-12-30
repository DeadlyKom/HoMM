FOG_COLUMN_NONE EQU #0000                                                       ; графика столбца отсутствует

FOG_IDLE_E_BIT  EQU 0x00                                                        ; восток
FOG_IDLE_SE_BIT EQU 0x01                                                        ; юго-восток
FOG_IDLE_SW_BIT EQU 0x02                                                        ; юго-запад
FOG_IDLE_W_BIT  EQU 0x03                                                        ; запад
FOG_IDLE_NW_BIT EQU 0x04                                                        ; северо-запад
FOG_IDLE_NE_BIT EQU 0x05                                                        ; северо-восток

FOG_IDLE_E      EQU 1 << FOG_IDLE_E_BIT
FOG_IDLE_SE     EQU 1 << FOG_IDLE_SE_BIT
FOG_IDLE_SW     EQU 1 << FOG_IDLE_SW_BIT
FOG_IDLE_W      EQU 1 << FOG_IDLE_W_BIT
FOG_IDLE_NW     EQU 1 << FOG_IDLE_NW_BIT
FOG_IDLE_NE     EQU 1 << FOG_IDLE_NE_BIT

Idle            EQU $                                                           ; таблицы смещений столбцов анимации границы тумана
.Mask0          EQU FOG_IDLE_NW | FOG_IDLE_W | FOG_IDLE_SW
.C0             ; смещения графики столбца C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F1_C0,     Columns.I_W_F1_C0,      Columns.I_SW_W_F1_C0,   Columns.I_NW_F1_C0,     Columns.I_SW_NW_F1_C0,  Columns.I_W_NW_F1_C0,   Columns.I_M1C_F1_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F2_C0,     Columns.I_W_F2_C0,      Columns.I_SW_W_F2_C0,   Columns.I_NW_F2_C0,     Columns.I_SW_NW_F2_C0,  Columns.I_W_NW_F2_C0,   Columns.I_M1C_F2_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F3_C0,     Columns.I_W_F3_C0,      Columns.I_SW_W_F3_C0,   Columns.I_NW_F3_C0,     Columns.I_SW_NW_F3_C0,  Columns.I_W_NW_F3_C0,   Columns.I_M1C_F3_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F4_C0,     Columns.I_W_F4_C0,      Columns.I_SW_W_F4_C0,   Columns.I_NW_F4_C0,     Columns.I_SW_NW_F4_C0,  Columns.I_W_NW_F4_C0,   Columns.I_M1C_F4_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F5_C0,     Columns.I_W_F5_C0,      Columns.I_SW_W_F5_C0,   Columns.I_NW_F5_C0,     Columns.I_SW_NW_F5_C0,  Columns.I_W_NW_F5_C0,   Columns.I_M1C_F5_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F6_C0,     Columns.I_W_F6_C0,      Columns.I_SW_W_F6_C0,   Columns.I_NW_F6_C0,     Columns.I_SW_NW_F6_C0,  Columns.I_W_NW_F6_C0,   Columns.I_M1C_F6_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F7_C0,     Columns.I_W_F7_C0,      Columns.I_SW_W_F7_C0,   Columns.I_NW_F7_C0,     Columns.I_SW_NW_F7_C0,  Columns.I_W_NW_F7_C0,   Columns.I_M1C_F7_C0
                DW FOG_COLUMN_NONE,        Columns.I_SW_F8_C0,     Columns.I_W_F8_C0,      Columns.I_SW_W_F8_C0,   Columns.I_NW_F8_C0,     Columns.I_SW_NW_F8_C0,  Columns.I_W_NW_F8_C0,   Columns.I_M1C_F8_C0

.Mask1          EQU FOG_IDLE_NW | FOG_IDLE_W | FOG_IDLE_SW
.C1             ; смещения графики столбца C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F1_C1,     Columns.I_W_F1_C1,      Columns.I_SW_W_F1_C1,   Columns.I_NW_F1_C1,     Columns.I_SW_NW_F1_C1,  Columns.I_W_NW_F1_C1,   Columns.I_M1C_F1_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F2_C1,     Columns.I_W_F2_C1,      Columns.I_SW_W_F2_C1,   Columns.I_NW_F2_C1,     Columns.I_SW_NW_F2_C1,  Columns.I_W_NW_F2_C1,   Columns.I_M1C_F2_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F3_C1,     Columns.I_W_F3_C1,      Columns.I_SW_W_F3_C1,   Columns.I_NW_F3_C1,     Columns.I_SW_NW_F3_C1,  Columns.I_W_NW_F3_C1,   Columns.I_M1C_F3_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F4_C1,     Columns.I_W_F4_C1,      Columns.I_SW_W_F4_C1,   Columns.I_NW_F4_C1,     Columns.I_SW_NW_F4_C1,  Columns.I_W_NW_F4_C1,   Columns.I_M1C_F4_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F5_C1,     Columns.I_W_F5_C1,      Columns.I_SW_W_F5_C1,   Columns.I_NW_F5_C1,     Columns.I_SW_NW_F5_C1,  Columns.I_W_NW_F5_C1,   Columns.I_M1C_F5_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F6_C1,     Columns.I_W_F6_C1,      Columns.I_SW_W_F6_C1,   Columns.I_NW_F6_C1,     Columns.I_SW_NW_F6_C1,  Columns.I_W_NW_F6_C1,   Columns.I_M1C_F6_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F7_C1,     Columns.I_W_F7_C1,      Columns.I_SW_W_F7_C1,   Columns.I_NW_F7_C1,     Columns.I_SW_NW_F7_C1,  Columns.I_W_NW_F7_C1,   Columns.I_SW_NW_F7_C1
                DW FOG_COLUMN_NONE,        Columns.I_SW_F8_C1,     Columns.I_W_F8_C1,      Columns.I_SW_F8_C1,     Columns.I_NW_F8_C1,     Columns.I_SW_NW_F8_C1,  Columns.I_W_NW_F8_C1,   Columns.I_SW_NW_F8_C1

.Mask2          EQU FOG_IDLE_NE | FOG_IDLE_NW | FOG_IDLE_SW | FOG_IDLE_SE
.C2             ; смещения графики столбца C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F1_C2,     Columns.I_SW_F1_C2,     Columns.I_SW_F1_C2,     Columns.I_NW_F1_C2,     Columns.I_SE_NW_F1_C2,  Columns.I_SW_NW_F1_C2,  Columns.I_SW_NW_F1_C2
                DW Columns.I_NE_F1_C2,     Columns.I_SE_NE_F1_C2,  Columns.I_SW_NE_F1_C2,  Columns.I_SW_NE_F1_C2,  Columns.I_NW_NE_F1_C2,  Columns.I_M32_F1_C2,    Columns.I_M34_F1_C2,    Columns.I_M34_F1_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F2_C2,     Columns.I_SW_F2_C2,     Columns.I_SW_F2_C2,     Columns.I_NW_F2_C2,     Columns.I_SE_NW_F2_C2,  Columns.I_SW_NW_F2_C2,  Columns.I_SW_NW_F2_C2
                DW Columns.I_NE_F2_C2,     Columns.I_SE_NE_F2_C2,  Columns.I_SW_NE_F2_C2,  Columns.I_SW_NE_F2_C2,  Columns.I_NW_NE_F2_C2,  Columns.I_M32_F2_C2,    Columns.I_M34_F2_C2,    Columns.I_M34_F2_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F3_C2,     Columns.I_SW_F3_C2,     Columns.I_SE_SW_F3_C2,  Columns.I_NW_F3_C2,     Columns.I_SE_NW_F3_C2,  Columns.I_SW_NW_F3_C2,  Columns.I_M16_F3_C2
                DW Columns.I_NE_F3_C2,     Columns.I_SE_NE_F3_C2,  Columns.I_SW_NE_F3_C2,  Columns.I_M26_F3_C2,    Columns.I_NW_F3_C2,     Columns.I_SE_NW_F3_C2,  Columns.I_SW_NW_F3_C2,  Columns.I_M16_F3_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F4_C2,     Columns.I_SW_F4_C2,     Columns.I_SE_SW_F4_C2,  Columns.I_NW_F4_C2,     Columns.I_SE_NW_F4_C2,  Columns.I_SW_NW_F4_C2,  Columns.I_M16_F4_C2
                DW Columns.I_NE_F4_C2,     Columns.I_SE_NE_F4_C2,  Columns.I_SW_NE_F4_C2,  Columns.I_M26_F4_C2,    Columns.I_NW_F4_C2,     Columns.I_SE_NW_F4_C2,  Columns.I_SW_NW_F4_C2,  Columns.I_M16_F4_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F5_C2,     Columns.I_SW_F5_C2,     Columns.I_SE_SW_F5_C2,  Columns.I_NW_F5_C2,     Columns.I_SE_NW_F5_C2,  Columns.I_SW_NW_F5_C2,  Columns.I_M16_F5_C2
                DW Columns.I_NE_F5_C2,     Columns.I_SE_NE_F5_C2,  Columns.I_SW_NE_F5_C2,  Columns.I_M26_F5_C2,    Columns.I_NW_F5_C2,     Columns.I_SE_NW_F5_C2,  Columns.I_SW_NW_F5_C2,  Columns.I_M16_F5_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F6_C2,     Columns.I_SW_F6_C2,     Columns.I_SE_SW_F6_C2,  Columns.I_NW_F6_C2,     Columns.I_SE_NW_F6_C2,  Columns.I_SW_NW_F6_C2,  Columns.I_M16_F6_C2
                DW Columns.I_NE_F6_C2,     Columns.I_SE_NE_F6_C2,  Columns.I_SW_NE_F6_C2,  Columns.I_M26_F6_C2,    Columns.I_NW_NE_F6_C2,  Columns.I_M32_F6_C2,    Columns.I_M34_F6_C2,    Columns.I_M36_F6_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F7_C2,     Columns.I_SW_F7_C2,     Columns.I_SW_F7_C2,     Columns.I_NW_F7_C2,     Columns.I_SE_NW_F7_C2,  Columns.I_SW_NW_F7_C2,  Columns.I_SW_NW_F7_C2
                DW Columns.I_NE_F7_C2,     Columns.I_SE_NE_F7_C2,  Columns.I_SW_NE_F7_C2,  Columns.I_SW_NE_F7_C2,  Columns.I_NW_NE_F7_C2,  Columns.I_M32_F7_C2,    Columns.I_M34_F7_C2,    Columns.I_M34_F7_C2
                DW FOG_COLUMN_NONE,        Columns.I_SE_F8_C2,     Columns.I_SW_F8_C2,     Columns.I_SW_F8_C2,     Columns.I_NW_F8_C2,     Columns.I_SE_NW_F8_C2,  Columns.I_SW_NW_F8_C2,  Columns.I_SW_NW_F8_C2
                DW Columns.I_NE_F8_C2,     Columns.I_SE_NE_F8_C2,  Columns.I_SW_NE_F8_C2,  Columns.I_SW_NE_F8_C2,  Columns.I_NW_NE_F8_C2,  Columns.I_M32_F8_C2,    Columns.I_M34_F8_C2,    Columns.I_M34_F8_C2

.Mask3          EQU FOG_IDLE_NE | FOG_IDLE_NW | FOG_IDLE_SW | FOG_IDLE_SE
.C3             ; смещения графики столбца C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F1_C3,     Columns.I_SW_F1_C3,     Columns.I_SE_SW_F1_C3,  Columns.I_NW_F1_C3,     Columns.I_SE_NW_F1_C3,  Columns.I_SW_NW_F1_C3,  Columns.I_M16_F1_C3
                DW Columns.I_NE_F1_C3,     Columns.I_SE_NE_F1_C3,  Columns.I_SW_NE_F1_C3,  Columns.I_M26_F1_C3,    Columns.I_NE_F1_C3,     Columns.I_SE_NE_F1_C3,  Columns.I_SW_NE_F1_C3,  Columns.I_M26_F1_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F2_C3,     Columns.I_SW_F2_C3,     Columns.I_SE_F2_C3,     Columns.I_NW_F2_C3,     Columns.I_SE_NW_F2_C3,  Columns.I_SW_NW_F2_C3,  Columns.I_SE_NW_F2_C3
                DW Columns.I_NE_F2_C3,     Columns.I_SE_NE_F2_C3,  Columns.I_SW_NE_F2_C3,  Columns.I_SE_NE_F2_C3,  Columns.I_NW_NE_F2_C3,  Columns.I_M32_F2_C3,    Columns.I_M34_F2_C3,    Columns.I_M32_F2_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F3_C3,     Columns.I_SW_F3_C3,     Columns.I_SE_F3_C3,     Columns.I_NW_F3_C3,     Columns.I_SE_NW_F3_C3,  Columns.I_SW_NW_F3_C3,  Columns.I_SE_NW_F3_C3
                DW Columns.I_NE_F3_C3,     Columns.I_SE_NE_F3_C3,  Columns.I_SW_NE_F3_C3,  Columns.I_SE_NE_F3_C3,  Columns.I_NW_NE_F3_C3,  Columns.I_M32_F3_C3,    Columns.I_M34_F3_C3,    Columns.I_M32_F3_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F4_C3,     Columns.I_SW_F4_C3,     Columns.I_SE_SW_F4_C3,  Columns.I_NW_F4_C3,     Columns.I_SE_NW_F4_C3,  Columns.I_SW_NW_F4_C3,  Columns.I_M16_F4_C3
                DW Columns.I_NE_F4_C3,     Columns.I_SE_NE_F4_C3,  Columns.I_SW_NE_F4_C3,  Columns.I_M26_F4_C3,    Columns.I_NW_NE_F4_C3,  Columns.I_M32_F4_C3,    Columns.I_M34_F4_C3,    Columns.I_M36_F4_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F5_C3,     Columns.I_SW_F5_C3,     Columns.I_SE_F5_C3,     Columns.I_NW_F5_C3,     Columns.I_SE_NW_F5_C3,  Columns.I_SW_NW_F5_C3,  Columns.I_SE_NW_F5_C3
                DW Columns.I_NE_F5_C3,     Columns.I_SE_NE_F5_C3,  Columns.I_SW_NE_F5_C3,  Columns.I_SE_NE_F5_C3,  Columns.I_NW_NE_F5_C3,  Columns.I_M32_F5_C3,    Columns.I_M34_F5_C3,    Columns.I_M32_F5_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F6_C3,     Columns.I_SW_F6_C3,     Columns.I_SE_F6_C3,     Columns.I_NW_F6_C3,     Columns.I_SE_NW_F6_C3,  Columns.I_SW_NW_F6_C3,  Columns.I_SE_NW_F6_C3
                DW Columns.I_NE_F6_C3,     Columns.I_SE_NE_F6_C3,  Columns.I_SW_NE_F6_C3,  Columns.I_SE_NE_F6_C3,  Columns.I_NW_NE_F6_C3,  Columns.I_M32_F6_C3,    Columns.I_M34_F6_C3,    Columns.I_M32_F6_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F7_C3,     Columns.I_SW_F7_C3,     Columns.I_SE_F7_C3,     Columns.I_NW_F7_C3,     Columns.I_SE_NW_F7_C3,  Columns.I_SW_NW_F7_C3,  Columns.I_SE_NW_F7_C3
                DW Columns.I_NE_F7_C3,     Columns.I_SE_NE_F7_C3,  Columns.I_SW_NE_F7_C3,  Columns.I_SE_NE_F7_C3,  Columns.I_NE_F7_C3,     Columns.I_SE_NE_F7_C3,  Columns.I_SW_NE_F7_C3,  Columns.I_SE_NE_F7_C3
                DW FOG_COLUMN_NONE,        Columns.I_SE_F8_C3,     Columns.I_SW_F8_C3,     Columns.I_SE_F8_C3,     Columns.I_NW_F8_C3,     Columns.I_SE_NW_F8_C3,  Columns.I_SW_NW_F8_C3,  Columns.I_SE_NW_F8_C3
                DW Columns.I_NE_F8_C3,     Columns.I_SE_NE_F8_C3,  Columns.I_SW_NE_F8_C3,  Columns.I_SE_NE_F8_C3,  Columns.I_NE_F8_C3,     Columns.I_SE_NE_F8_C3,  Columns.I_SW_NE_F8_C3,  Columns.I_SE_NE_F8_C3

.Mask4          EQU FOG_IDLE_NE | FOG_IDLE_SE | FOG_IDLE_E
.C4             ; смещения графики столбца C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F1_C4,      Columns.I_SE_F1_C4,     Columns.I_E_SE_F1_C4,   Columns.I_NE_F1_C4,     Columns.I_E_NE_F1_C4,   Columns.I_SE_NE_F1_C4,  Columns.I_M23_F1_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F2_C4,      Columns.I_SE_F2_C4,     Columns.I_E_SE_F2_C4,   Columns.I_NE_F2_C4,     Columns.I_E_NE_F2_C4,   Columns.I_SE_NE_F2_C4,  Columns.I_M23_F2_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F3_C4,      Columns.I_SE_F3_C4,     Columns.I_E_SE_F3_C4,   Columns.I_NE_F3_C4,     Columns.I_E_NE_F3_C4,   Columns.I_SE_NE_F3_C4,  Columns.I_M23_F3_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F4_C4,      Columns.I_SE_F4_C4,     Columns.I_E_SE_F4_C4,   Columns.I_NE_F4_C4,     Columns.I_E_NE_F4_C4,   Columns.I_SE_NE_F4_C4,  Columns.I_M23_F4_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F5_C4,      Columns.I_SE_F5_C4,     Columns.I_E_SE_F5_C4,   Columns.I_NE_F5_C4,     Columns.I_E_NE_F5_C4,   Columns.I_SE_NE_F5_C4,  Columns.I_SE_NE_F5_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F6_C4,      Columns.I_SE_F6_C4,     Columns.I_E_SE_F6_C4,   Columns.I_NE_F6_C4,     Columns.I_E_NE_F6_C4,   Columns.I_SE_NE_F6_C4,  Columns.I_M23_F6_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F7_C4,      Columns.I_SE_F7_C4,     Columns.I_E_SE_F7_C4,   Columns.I_NE_F7_C4,     Columns.I_E_NE_F7_C4,   Columns.I_SE_NE_F7_C4,  Columns.I_M23_F7_C4
                DW FOG_COLUMN_NONE,        Columns.I_E_F8_C4,      Columns.I_SE_F8_C4,     Columns.I_E_SE_F8_C4,   Columns.I_NE_F8_C4,     Columns.I_E_NE_F8_C4,   Columns.I_SE_NE_F8_C4,  Columns.I_M23_F8_C4

.Mask5          EQU FOG_IDLE_NE | FOG_IDLE_SE | FOG_IDLE_E
.C5             ; смещения графики столбца C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F1_C5,      Columns.I_SE_F1_C5,     Columns.I_E_SE_F1_C5,   Columns.I_NE_F1_C5,     Columns.I_E_NE_F1_C5,   Columns.I_SE_NE_F1_C5,  Columns.I_M23_F1_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F2_C5,      Columns.I_SE_F2_C5,     Columns.I_E_SE_F2_C5,   Columns.I_NE_F2_C5,     Columns.I_E_NE_F2_C5,   Columns.I_SE_NE_F2_C5,  Columns.I_M23_F2_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F3_C5,      Columns.I_SE_F3_C5,     Columns.I_E_SE_F3_C5,   Columns.I_NE_F3_C5,     Columns.I_E_NE_F3_C5,   Columns.I_SE_NE_F3_C5,  Columns.I_M23_F3_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F4_C5,      Columns.I_SE_F4_C5,     Columns.I_E_SE_F4_C5,   Columns.I_NE_F4_C5,     Columns.I_E_NE_F4_C5,   Columns.I_SE_NE_F4_C5,  Columns.I_M23_F4_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F5_C5,      Columns.I_SE_F5_C5,     Columns.I_E_SE_F5_C5,   Columns.I_NE_F4_C5,     Columns.I_E_NE_F5_C5,   Columns.I_SE_NE_F5_C5,  Columns.I_M23_F5_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F6_C5,      Columns.I_SE_F6_C5,     Columns.I_E_SE_F6_C5,   Columns.I_NE_F6_C5,     Columns.I_E_NE_F6_C5,   Columns.I_SE_NE_F6_C5,  Columns.I_M23_F6_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F7_C5,      Columns.I_SE_F7_C5,     Columns.I_E_SE_F7_C5,   Columns.I_NE_F7_C5,     Columns.I_E_NE_F7_C5,   Columns.I_SE_NE_F7_C5,  Columns.I_M23_F7_C5
                DW FOG_COLUMN_NONE,        Columns.I_E_F8_C5,      Columns.I_SE_F7_C5,     Columns.I_E_SE_F8_C5,   Columns.I_NE_F8_C5,     Columns.I_E_NE_F8_C5,   Columns.I_SE_NE_F8_C5,  Columns.I_M23_F8_C5

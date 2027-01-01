Recon           EQU $                                                           ; таблицы смещений столбцов рассеивания тумана
                ; для каждого кадра храним шесть смещений слева направо
.Center         ; рассеивание, из центра во все стороны, смещения столбцов C0..C5 по кадрам
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_Center_F1_C2, Columns.R_Center_F1_C3, Columns.R_Center_F1_C4, Columns.I_M23_F8_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F2_C1, Columns.R_Center_F2_C2, Columns.R_Center_F2_C3, Columns.R_Center_F2_C4, Columns.I_M23_F8_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F3_C1, Columns.R_Center_F3_C2, Columns.R_Center_F3_C3, Columns.R_Center_F3_C4, Columns.I_M23_F8_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F4_C1, Columns.R_Center_F4_C2, Columns.R_Center_F4_C3, Columns.R_Center_F4_C4, Columns.R_Center_F4_C5
                DW Columns.R_Center_F5_C0, Columns.R_Center_F5_C1, Columns.R_Center_F5_C2, Columns.R_Center_F5_C3, Columns.R_Center_F5_C4, Columns.R_Center_F5_C5
                DW Columns.R_Center_F6_C0, Columns.R_Center_F6_C1, Columns.R_Center_F6_C2, Columns.R_Center_F6_C3, Columns.R_Center_F6_C4, Columns.R_Center_F6_C5
                DW Columns.R_Center_F7_C0, Columns.R_Center_F7_C1, Columns.R_Center_F7_C2, Columns.R_Center_F7_C3, Columns.R_Center_F7_C4, Columns.R_Center_F7_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

.E              ; рассеивание, восток, смещения столбцов C0..C5 по кадрам
                DW Columns.R_E_F1_C0,      Columns.R_E_F1_C1,      Columns.R_E_F1_C2,      Columns.R_E_F1_C3,      Columns.R_Center_F1_C4, Columns.I_M23_F8_C5
                DW Columns.R_E_F2_C0,      Columns.R_E_F2_C1,      Columns.R_E_F2_C2,      Columns.R_E_F1_C3,      Columns.R_Center_F1_C4, Columns.I_M23_F8_C5
                DW FOG_COLUMN_NONE,        Columns.R_E_F3_C1,      Columns.R_E_F3_C2,      Columns.R_E_F1_C3,      Columns.R_Center_F1_C4, Columns.I_M23_F8_C5
                DW FOG_COLUMN_NONE,        Columns.R_E_F4_C1,      Columns.R_E_F4_C2,      Columns.R_E_F4_C3,      Columns.R_Center_F1_C4, Columns.I_M23_F8_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        Columns.R_E_F5_C2,      Columns.R_E_F5_C3,      Columns.R_E_F5_C4,      Columns.I_M23_F8_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        Columns.R_E_F6_C3,      Columns.R_E_F6_C4,      Columns.R_E_F6_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        Columns.R_E_F7_C4,      Columns.R_E_F7_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

.SE             ; рассеивание, юго-восток, смещения столбцов C0..C5 по кадрам
                DW Columns.R_SE_F1_C0,     Columns.R_SE_F1_C1,     Columns.R_SE_F1_C2,     Columns.R_SE_F1_C3,     Columns.R_Center_F1_C4, Columns.I_M23_F8_C5
                DW Columns.R_SE_F2_C0,     Columns.R_SE_F2_C1,     Columns.R_SE_F2_C2,     Columns.R_SE_F2_C3,     Columns.R_SE_F2_C4,     Columns.I_M23_F8_C5
                DW Columns.R_SE_F3_C0,     Columns.R_SE_F3_C1,     Columns.R_SE_F3_C2,     Columns.R_SE_F3_C3,     Columns.R_SE_F3_C4,     Columns.I_M23_F8_C5
                DW Columns.R_SE_F4_C0,     Columns.R_SE_F4_C1,     Columns.R_SE_F4_C2,     Columns.R_SE_F4_C3,     Columns.R_SE_F4_C4,     Columns.R_SE_F4_C5
                DW FOG_COLUMN_NONE,        Columns.R_SE_F5_C1,     Columns.R_SE_F5_C2,     Columns.R_SE_F5_C3,     Columns.R_SE_F5_C4,     Columns.R_SE_F5_C5
                DW FOG_COLUMN_NONE,        Columns.R_SE_F6_C1,     Columns.R_SE_F6_C2,     Columns.R_SE_F6_C3,     Columns.R_SE_F6_C4,     Columns.R_SE_F6_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        Columns.R_SE_F7_C2,     Columns.R_SE_F7_C3,     Columns.R_SE_F7_C4,     Columns.R_SE_F7_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

.SW             ; рассеивание, юго-запад, смещения столбцов C0..C5 по кадрам
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_SW_F1_C2,     Columns.R_SW_F1_C3,     Columns.R_SW_F1_C4,     Columns.R_SW_F1_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_SW_F2_C1,     Columns.R_SW_F2_C2,     Columns.R_SW_F2_C3,     Columns.R_SW_F2_C4,     Columns.R_SW_F2_C5
                DW Columns.R_SW_F3_C0,     Columns.R_SW_F3_C1,     Columns.R_SW_F3_C2,     Columns.R_SW_F3_C3,     Columns.R_SW_F3_C4,     Columns.R_SW_F3_C5
                DW Columns.R_SW_F4_C0,     Columns.R_SW_F4_C1,     Columns.R_SW_F4_C2,     Columns.R_SW_F4_C3,     Columns.R_SW_F4_C4,     Columns.R_SW_F4_C5
                DW Columns.R_SW_F5_C0,     Columns.R_SW_F5_C1,     Columns.R_SW_F5_C2,     Columns.R_SW_F5_C3,     Columns.R_SW_F5_C4,     Columns.R_SW_F5_C5
                DW Columns.R_SW_F6_C0,     Columns.R_SW_F6_C1,     Columns.R_SW_F6_C2,     Columns.R_SW_F6_C3,     Columns.R_SW_F6_C4,     FOG_COLUMN_NONE
                DW Columns.R_SW_F7_C0,     Columns.R_SW_F7_C1,     FOG_COLUMN_NONE,        Columns.R_SW_F7_C3,     Columns.R_SW_F7_C4,     FOG_COLUMN_NONE
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

.W              ; рассеивание, запад, смещения столбцов C0..C5 по кадрам
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_E_F1_C2,      Columns.R_E_F1_C3,      Columns.R_W_F1_C4,      Columns.R_W_F1_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_E_F1_C2,      Columns.R_E_F1_C3,      Columns.R_W_F2_C4,      Columns.R_W_F2_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_E_F1_C2,      Columns.R_W_F3_C3,      Columns.R_W_F3_C4,      FOG_COLUMN_NONE
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_W_F4_C2,      Columns.R_W_F4_C3,      Columns.R_W_F4_C4,      FOG_COLUMN_NONE
                DW Columns.I_M1C_F3_C0,    Columns.R_W_F5_C1,      Columns.R_W_F5_C2,      Columns.R_W_F5_C3,      FOG_COLUMN_NONE,        FOG_COLUMN_NONE
                DW Columns.R_W_F6_C0,      Columns.R_W_F6_C1,      Columns.R_W_F6_C2,      FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE
                DW Columns.R_W_F7_C0,      Columns.R_W_F7_C1,      FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

.NW             ; рассеивание, северо-запад, смещения столбцов C0..C5 по кадрам
                DW Columns.I_M1C_F3_C0,    Columns.R_Center_F1_C1, Columns.R_NW_F1_C2,     Columns.R_NW_F1_C3,     Columns.R_NW_F1_C4,     Columns.R_NW_F1_C5
                DW Columns.I_M1C_F3_C0,    Columns.R_NW_F2_C1,     Columns.R_NW_F2_C2,     Columns.R_NW_F2_C3,     Columns.R_NW_F2_C4,     Columns.R_NW_F2_C5
                DW Columns.R_NW_F3_C0,     Columns.R_NW_F3_C1,     Columns.R_NW_F3_C2,     Columns.R_NW_F3_C3,     Columns.R_NW_F3_C4,     Columns.R_NW_F3_C5
                DW Columns.R_NW_F4_C0,     Columns.R_NW_F4_C1,     Columns.R_NW_F4_C2,     Columns.R_NW_F4_C3,     Columns.R_NW_F4_C4,     Columns.R_NW_F4_C5
                DW Columns.R_NW_F5_C0,     Columns.R_NW_F5_C1,     Columns.R_NW_F5_C2,     Columns.R_NW_F5_C3,     Columns.R_NW_F5_C4,     Columns.R_NW_F5_C5
                DW Columns.R_NW_F6_C0,     Columns.R_NW_F6_C1,     Columns.R_NW_F6_C2,     Columns.R_NW_F6_C3,     FOG_COLUMN_NONE,        FOG_COLUMN_NONE
                DW Columns.R_NW_F7_C0,     Columns.R_NW_F7_C1,     Columns.R_NW_F7_C2,     FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

.NE             ; рассеивание, северо-восток, смещения столбцов C0..C5 по кадрам
                DW Columns.R_NE_F1_C0,     Columns.R_NE_F1_C1,     Columns.R_NE_F1_C2,     Columns.R_NE_F1_C3,     Columns.R_NE_F1_C4,     Columns.I_M23_F8_C5
                DW Columns.R_NE_F2_C0,     Columns.R_NE_F2_C1,     Columns.R_NE_F2_C2,     Columns.R_NE_F2_C3,     Columns.R_NE_F2_C4,     Columns.I_M23_F8_C5
                DW Columns.R_NE_F3_C0,     Columns.R_NE_F3_C1,     Columns.R_NE_F3_C2,     Columns.R_NE_F3_C3,     Columns.R_NE_F3_C4,     Columns.I_M23_F8_C5
                DW Columns.R_NE_F4_C0,     Columns.R_NE_F4_C1,     Columns.R_NE_F4_C2,     Columns.R_NE_F4_C3,     Columns.R_NE_F4_C4,     Columns.R_NE_F4_C5
                DW Columns.R_NE_F5_C0,     Columns.R_NE_F5_C1,     Columns.R_NE_F5_C2,     Columns.R_NE_F5_C3,     Columns.R_NE_F5_C4,     Columns.R_NE_F5_C5
                DW Columns.R_NE_F6_C0,     Columns.R_NE_F6_C1,     Columns.R_NE_F6_C2,     Columns.R_NE_F6_C3,     Columns.R_NE_F6_C4,     Columns.R_NE_F6_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        Columns.R_NE_F7_C3,     Columns.R_NE_F7_C4,     Columns.R_NE_F7_C5
                DW FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE,        FOG_COLUMN_NONE

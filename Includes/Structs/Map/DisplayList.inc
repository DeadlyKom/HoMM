
                ifndef _STRUCT_MAP_DISPLAY_LIST_
                define _STRUCT_MAP_DISPLAY_LIST_

                struct FDisplayList                                             ; одна строка списка отображения гексагонов
Column          DB #00                                                          ; первый видимый столбец гексагона и флаг чётности строки
Index           DB #00                                                          ; индекс первого гексагона в буфере рендера
Height          DB #00                                                          ; индекс битов высоты первого видимого столбца
Row             DB #00                                                          ; нижняя видимая строка в пикселях
Skip            DB #00                                                          ; количество пропускаемых знакомест ниже игрового поля
                ends

                endif ; ~_STRUCT_MAP_DISPLAY_LIST_

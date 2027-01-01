
                ; проверка исходной графики тумана перед упаковкой ресурса
                ifdef _REBUILD
                lua pass1
                    RunPython("Fog.py --auto")
                endlua
                endif ; ~_REBUILD


                ; запуск скрипта Python с ожиданием результата
                lua allpass
                    function RunPython(command)
                        local pipe = io.popen([[Script\Python\Run.bat ]] .. command .. " 2>&1", "r")
                        if not pipe then
                            sj.error("Cannot start " .. command)
                            sj.exit(1)
                        end

                        local output = pipe:read("*a")
                        local ok, how, code = pipe:close()
                        if output and output ~= "" then
                            print(output)
                        end
                        if ok ~= true and ok ~= 0 then
                            sj.error(command .. " failed: " .. tostring(code or how or ok))
                            sj.exit(1)
                        end
                    end
                endlua

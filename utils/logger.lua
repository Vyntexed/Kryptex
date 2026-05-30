local logger = {}

local cache = {}

function logger.new(sys_name)
    if cache[sys_name] ~= nil then
        return cache[sys_name]
    end
    local f = io.open("output/system/"..sys_name..".ktx","w")

    cache[sys_name] = {
        log = function (level,event,content)
            f:write(string.format("\n[ %-5s ] [ %-5s ]   %-15s > %s",os.date("%Y-%m-%d %H:%M:%S"),level,event,content))
            f:flush()
        end,

        close = function()
            f:close()
        end
    }

    cache[sys_name].log("INFO","INIT",sys_name.." log branch created and ready to go.")

    return cache[sys_name]
end

function logger.close_all()
    for i, v in pairs(cache) do
        v:close()
    end
end

return logger

local socket = require("socket")

local fn = {
    timer = function ()
        local t = socket.gettime()
        
        return function()
           return string.format("%.3f",tostring(socket.gettime()-t)).."s"
        end
    end,

    timer_s = function ()
        local t = socket.gettime()

        return function ()
            return socket.gettime()-t
        end
    end
}

fn.formatSize = function(bytes)
    local units = { "B", "KB", "MB"}

    local size = bytes
    local unit = 1

    while size >= 1024 and unit < #units do
        size = size / 1024
        unit = unit + 1
    end

    return string.format("%.2f %s", size, units[unit])
end

fn.table_to_string = function(tbl,indentation,itr)
    local a = "{\n"

    local indent = indentation

    if indent == nil then
        indent = 3
        itr = 1
        indentation = 3
    end

    indent = string.rep(" ",indent)

    local last = 0

    for i, v in pairs(tbl) do
        last = i
    end

    local d = ",\n"

    for i, v in pairs(tbl) do
        local t = type(v)
        
        if i == last then
            d = "\n"
        end

        if t == "number" or t == "function" or t == "boolean" then
            a = a..indent..'["'..tostring(i)..'"] = '..tostring(v)..d
        elseif t == "string" then
            a = a..indent..'["'..tostring(i)..'"] = "'..tostring(v)..'"'..d
        elseif t == "table" then
            a = a..indent..'["'..tostring(i)..'"] = '..fn.table_to_string(v,indentation+3,itr+1)..d
        end
    end

    if itr > 1 then
        return a..string.rep(" ",indentation-3).."}"
    end

    return a.."}"
end

return fn
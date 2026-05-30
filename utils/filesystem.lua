
local slf = {}

local is_windows = package.config:sub(1,1) == '\\'

local function normalize(path)
    if is_windows then
        return path:gsub('/', '\\')
    else
        return path:gsub('\\', '/')
    end
end

-- Check if a file or directory exists
function slf.exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

-- Check if path is a directory
function slf.isdir(path)
    if not slf.exists(path) then return false end
    if is_windows then
        local cmd = 'cd "' .. path .. '" >nul 2>nul'
        local ok = os.execute(cmd)
        return ok ~= nil
    else
        local ok = os.execute('test -d "' .. path .. '"')
        return ok == 0
    end
end

-- Create directory (including parents)
function slf.mkdir(path)
    path = normalize(path)
    if slf.exists(path) then return true end
    if is_windows then
        os.execute('mkdir "' .. path .. '" >nul 2>nul')
    else
        os.execute('mkdir -p "' .. path .. '" 2>/dev/null')
    end
    return slf.exists(path)
end

-- Remove directory or file recursively
function slf.rmdir(path)
    path = normalize(path)
    if not slf.exists(path) then return true end
    if is_windows then
        os.execute('rmdir /s /q "' .. path .. '" >nul 2>nul')
    else
        os.execute('rm -rf "' .. path .. '" 2>/dev/null')
    end
    return not slf.exists(path)
end

-- List files/directories in a directory
function slf.list(path)
    path = normalize(path)
    local t = {}
    if is_windows then
        local p = io.popen('dir "' .. path .. '" /b /a')
        if p then
            for file in p:lines() do
                table.insert(t, file)
            end
            p:close()
        end
    else
        local p = io.popen('ls -A "' .. path .. '" 2>/dev/null')
        if p then
            for file in p:lines() do
                table.insert(t, file)
            end
            p:close()
        end
    end
    return t
end

-- Read entire file
function slf.readfile(path)
    local f, err = io.open(path, "rb")
    if not f then return nil, err end
    local content = f:read("*a")
    f:close()
    return content
end

-- Write entire file
function slf.writefile(path, content)
    local f, err = io.open(path, "wb")
    if not f then return false, err end
    f:write(content)
    f:close()
    return true
end

return slf
local Handlers = { -- Order matters. Everything here is executed by order
    {"COMMENTS",require("systems.lexer.Handlers.comments")},
    {"STRINGS",require("systems.lexer.Handlers.strings")},
    {"BRACKETS",require("systems.lexer.Handlers.brackets")},
    {"OPERATORS",require("systems.lexer.Handlers.operators")},
    {"NUMBERS",require("systems.lexer.Handlers.numbers")},
    {"SEPARATORS",require("systems.lexer.Handlers.separators")},
    {"KEYWORDS",require("systems.lexer.Handlers.keywords")},
    
    {"IDENTIFIERS",require("systems.lexer.Handlers.identifiers")} -- must always be last
}

local Token = require("systems.lexer.Token")
local logger = require("utils.logger").new("Lexer")
local Utils = require("utils.general")

local Reader = {}
Reader.__index = Reader

-- cursor
local Cursor = {}
Cursor.__index = Cursor

function Cursor.new(src)
    local self = setmetatable({},Cursor)
    self.Location = {
        Index = 1,
        Column = 1,
        Line = 1
    }

    self.code = src

    return self
end


function Cursor:Peek(n)
    n = n or 1
    return string.sub(self.code,self.Location.Index,self.Location.Index+n-1)
end


function Cursor:Peek_Next()
    return string.sub(self.code,self.Location.Index+1,self.Location.Index+1)
end

function Cursor:Peek_Previous()
    return string.sub(self.code,self.Location.Index-1,self.Location.Index-1)
end


function Cursor:Advance(by)
    by = by or 1
    local maxIndex = #self.code + 1
    local target = self.Location.Index + by

    if target < 1 then
        target = 1
    elseif target > maxIndex then
        target = maxIndex
    end

    if by > 0 then
        for i = self.Location.Index, target - 1 do
            local ch = string.sub(self.code, i, i)

            if ch == "\n" then
                self.Location.Line = self.Location.Line + 1
                self.Location.Column = 1
            else
                self.Location.Column = self.Location.Column + 1
            end
        end
    elseif by < 0 then
        for i = self.Location.Index - 1, target, -1 do
            local ch = string.sub(self.code, i, i)

            if ch == "\n" then
                self.Location.Line = self.Location.Line - 1
                local prefix = string.sub(self.code, 1, i - 1)
                local last_newline = prefix:match(".*()\n")

                if last_newline then
                    self.Location.Column = i - last_newline
                else
                    self.Location.Column = i
                end
            else
                self.Location.Column = math.max(self.Location.Column - 1, 1)
            end
        end
    end

    self.Location.Index = target
end

function Cursor:Consume(by)
    by = by or 1

    self:Advance(by)
    
    return string.sub(self.code, self.Location.Index, self.Location.Index)
end

-- reader logic

function Reader.new(src, lexicon)
    local self = setmetatable({},Reader)
    self.Cursor = Cursor.new(src)
    self.lexicon = lexicon
    self.code = src
    self.tokens = Token.new(self.Cursor)

    return self
end

function Reader:Run()
    local t = Utils.timer()
    logger.log("INFO","Reader.Run","Starting the reader.")

    local times = {}
    local times_when_found = {}

    for i, v in pairs(Handlers) do
        times[v[1]] = 0
        times_when_found[v[1]] = 0
    end

    while self.Cursor.Location.Index <= #self.code do
        local cur_char = self.Cursor:Peek()
        if string.match(cur_char, "%s") then
            -- Skip whitespace
        else
            local skip = {t=false,v=false}

            for _, v in ipairs(Handlers) do
                local xct = Utils.timer_s()
                skip = v[2](self.Cursor,self.code,self.lexicon)

                if skip.t ~= false and skip.v ~= false then
                    self.tokens:Emit(skip.t,skip.v, skip.d)
                    times_when_found[v[1]] = times_when_found[v[1]]+xct()
                    break
                else
                    times[v[1]] = times[v[1]]+xct()
                end
            end
        end
        
        self.Cursor:Advance()
    end

    logger.log("INFO","Reader.Run","Reading was completed succesfully. ("..t()..")")
    logger.log("INFO","Reader.Run","Times taken for execution when no match was found:")
    
    for i, v in pairs(times) do
        logger.log("INFO","Reader.Run",i.."    "..string.format("%.3f",tostring(v)).."s")
    end

    logger.log("INFO","Reader.Run","Times taken when a match was found:")
    
    for i, v in pairs(times_when_found) do
        logger.log("INFO","Reader.Run",i.."    "..string.format("%.3f",tostring(v)).."s")
    end
    return self.tokens:Get()
end

return Reader
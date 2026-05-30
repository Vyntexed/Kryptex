local logger = require("utils.logger").new("Lexer")
local manip = require("utils.manipulation")
local utils = require("utils.general")

local Lexicon = {}
Lexicon.__index = Lexicon

-- LEXICON DATA

Lexicon.STRINGS = {
    General = {
        '"', "'", {"[[","]]"}
    },

    Lua = {},
    Luau = {'`'}
}

Lexicon.KEYWORDS = {
    General = {
        "and", "break", "do","else","elseif","end","false","for","function","if","in","local","nil","not","or","repeat","return","then","true","until","while"
    },

    Lua = {"goto"},
    Luau = {"continue"}
}

Lexicon.BRACKETS = {
    General = {
        "()","{}","[]" -- one char is opening bracket the other is closing
    },

    Lua = {},
    Luau = {}
}

Lexicon.SEPARATORS = {
    General = {
        ".","," -- SEPARATORS
    },

    Lua = {},
    Luau = {}
}


Lexicon.OPERATORS = {
    General = {
        "...","..","==","+","=","-","/","*","^"
    },

    Lua = {"<<",">>"},
    Luau = {"+=","-=","^=","*="}
}

-- code

local lookup_table = {
    ["lua"] = "Lua",
    ["luau"] = "Luau"
}

function Lexicon.new(Dialect)
    local self = setmetatable({},Lexicon)
    self.Dialect = Dialect
    return self
end

function Lexicon:Build()
    local t = utils.timer()
    logger.log("INFO","Lexicon.Build","Starting build process")

    Dialect = string.lower(self.Dialect) or ""

    if lookup_table[Dialect] ~= nil then
        logger.log("INFO","Lexicon.Build","Building the lexicon general + "..Dialect)
        local a = {}
        
        for i, v in pairs(Lexicon) do
            if type(v) == "table" and i ~= "__index" then
                a[i] = manip.tables.add_array_tables(v.General,v[lookup_table[Dialect]])
            end
        end
        
        table.sort(a.OPERATORS,function(a,b)
            return #a > #b
        end)

        logger.log("INFO","Lexicon.Build","Lexicon built succesfully ("..t()..")")

        return a
    elseif Dialect == "general" then
        logger.log("INFO","Lexicon.Build","Building the lexicon general + "..Dialect)
        local a = {}
        
        for i, v in pairs(Lexicon) do
            if type(v) == "table" then
                a[i] = v.General
            end
        end

        table.sort(a.OPERATORS,function(a,b)
            return #a > #b
        end)

        
        logger.log("INFO","Lexicon.Build","Lexicon built succesfully ("..t()..")")
        return a
    end

    logger.log("BAD","Lexicon.Build",'"'..tostring(Dialect)..'" is not a valid dialect.')
    return false
end

return Lexicon
local Token = {}
Token.__index = Token

Token.Enum = {
    ["IDENTIFIER"] = "IDENTIFIER",
    ["NUMBER"] = "NUMBER",
    ["KEYWORD"] = "KEYWORD",
    ["OPERATOR"] = "OPERATOR",
    ["STRING_LITERAL"] = "STRING_LITERAL",
    ["BRACKET"] = "BRACKET",
    ["SEPARATOR"] = "SEPARATOR",
    ["COMMENT"] = "COMMENT"
}

function Token.new(Cursor)
    local self = setmetatable({},Token)
    self.Cursor = Cursor
    self.Tokens = {}
    return self
end

function Token:Emit(TYPE,VALUE,DATA)
    table.insert(self.Tokens,{
        VALUE = VALUE,
        TYPE = TYPE,
        COLUMN = self.Cursor.Location.Column,
        LINE = self.Cursor.Location.Line,
        DATA = DATA
    })
end

function Token:Get()
    return self.Tokens
end

return Token
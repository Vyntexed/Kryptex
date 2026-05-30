-- code identifier identifier code
local Token = require("systems.lexer.Token")

return function(cursor, src, lexicon)
    local feedback = {t = false, v = false}

    local cur_char = cursor:Peek()

    if string.match(cur_char, "[A-Za-z%_]" ) then
        local idx = cursor.Location.Index

        while cursor.Location.Index < #src and string.match(cursor:Peek(), "[A-Za-z0-9%_]" ) do
            cursor:Advance()
        end

        cursor:Advance(-1)
        feedback.v = string.sub(src, idx, cursor.Location.Index)
        feedback.t = Token.Enum["IDENTIFIER"]
    end

    return feedback
end

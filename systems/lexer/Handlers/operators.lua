-- all good here

local Token = require("systems.lexer.Token")

return function(cursor,src,lexicon)
    local feedback = {t=false,v=false}
    
    for i, v in ipairs(lexicon.OPERATORS) do
        local sx = string.sub(src,cursor.Location.Index,cursor.Location.Index+#v-1)
        if sx == v then
            cursor:Advance(#v-1)
            feedback = {t=Token.Enum["OPERATOR"],v=sx}

            break
        end
    end

    return feedback
end
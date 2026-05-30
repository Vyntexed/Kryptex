-- all good here

local Token = require("systems.lexer.Token")

return function(cursor,src,lexicon) -- no need to advance because the reader already advances
    local feedback = {t=false,v=false}
    
    for i, v in ipairs(lexicon.BRACKETS) do
        local sx = cursor:Peek()

        if string.sub(v,1,1) == sx or sx == string.sub(v,2,2) then
            feedback = {t=Token.Enum["BRACKET"],v=sx}
            break
        end
    end

    return feedback
end
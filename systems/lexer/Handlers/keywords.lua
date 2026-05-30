-- all good here

local Token = require("systems.lexer.Token")

return function(cursor,src,lexicon) -- no need to advance because the reader already advances
    local feedback = {t=false,v=false}
    
    local idx = cursor.Location.Index

    local pttrn = "[a-zA-Z0-9%_]"

    for i, v in ipairs(lexicon.KEYWORDS) do
        if string.sub(src,idx,idx+#v-1) == v and (string.sub(src,idx+#v,idx+#v) == nil or not string.match(string.sub(src,idx+#v,idx+#v),pttrn)) and (string.sub(src,idx-1,idx-1) == nil or not string.match(string.sub(src,idx-1,idx-1),pttrn)) then
            feedback = {t=Token.Enum["KEYWORD"],v=string.sub(src,idx,idx+#v-1)}

            cursor:Advance(#v-1)
            break
        end
    end

    return feedback
end
-- all good here

local Token = require("systems.lexer.Token")

return function(cursor, src, lexicon)
    local feedback = {t = false, v = false}

    for _, v in ipairs(lexicon.STRINGS) do
        if type(v) == "string" then
            v = {v, v}
        end

        local open, close = v[1], v[2]
        local idx = cursor.Location.Index

        local extract = string.sub(src,idx,idx+#open-1)

        if extract == open then
            local unterminated = true

            cursor:Advance(#open)

            while cursor:Peek(#close) ~= close and cursor:Peek() ~= "" do
                local idc = cursor.Location.Index

                if string.sub(src, idc, idc) == "\\" and idc < #src then
                    cursor:Advance(2)
                else
                    cursor:Advance()
                end
            end

            if cursor:Peek(#close) == close then
                cursor:Advance(#close)
                unterminated = false
                feedback.t = Token.Enum["STRING_LITERAL"]
                feedback.v = string.sub(src, idx, cursor.Location.Index - 1)
            else
                feedback.t = Token.Enum["STRING_LITERAL"]
                feedback.v = string.sub(src, idx, cursor.Location.Index)
                feedback.d = {
                    COMMENT = "Unterminated string at line " .. tostring(cursor.Location.Line) .. ", column " .. tostring(cursor.Location.Column),
                    UNTERMINATED = unterminated
                }
            end

            break
        end
    end

    return feedback
end
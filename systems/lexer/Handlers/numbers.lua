local Token = require("systems.lexer.Token")

return function(cursor, src, lexicon)
    local feedback = {t=false, v=false}
    local idx = cursor.Location.Index
    local cur_char = cursor:Peek()

    if string.lower(tostring(cursor:Peek())..tostring(cursor:Peek_Next())) == "0x" then -- hex
        cursor:Advance(2)

        while cursor.Location.Index < #src and string.match(cursor:Peek(), "[a-fA-F0-9]") do
            cursor:Advance()
        end

        cursor:Advance(-1)
        feedback.t = Token.Enum["NUMBER"]
        feedback.v = string.sub(src, idx, cursor.Location.Index)

    elseif string.match(cur_char, "[0-9%.]") then -- decimal & float detector
        local float_counter = 0

        while cursor.Location.Index < #src do
            cur_char = cursor:Peek()

            if cur_char == "." then
                float_counter = float_counter + 1

                if float_counter > 1 then
                    feedback.d = {
                        COMMENT = "Invalid float string: " .. tostring(string.sub(src, idx, cursor.Location.Index-1)) .. " at line " .. tostring(cursor.Location.Line) .. ", column " .. tostring(cursor.Location.Column),
                    }
                    break
                end

            elseif string.lower(cur_char) == "e" then -- scientific notation
                cursor:Advance()

                if string.match(cursor:Peek(), "[%+%-]") then
                    cursor:Advance()
                end

                while cursor.Location.Index < #src and string.match(cursor:Peek(), "[0-9]") do
                    cursor:Advance()
                end
                break

            elseif not string.match(cur_char, "[0-9]") then
                break
            end

            cursor:Advance()
        end

        cursor:Advance(-1)
        feedback.t = Token.Enum["NUMBER"]
        feedback.v = string.sub(src, idx, cursor.Location.Index)
    end

    if feedback.v ~= false and tonumber(feedback.v) == nil then
        feedback.t = false
        feedback.v = false
    end

    return feedback
end

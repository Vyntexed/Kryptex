local Token = require("systems.lexer.Token")

return function(cursor,src,lexicon)
    local feedback = {t=false,v=false}

    if cursor:Peek(2) == "--" then
        local start = cursor.Location.Index

        if cursor:Peek(3) == "--[" then
            local pos = start + 3
            local eq_count = 0

            while string.sub(src,pos,pos) == "=" do
                eq_count = eq_count + 1
                pos = pos + 1
            end

            if string.sub(src,pos,pos) == "[" then
                cursor:Advance(3 + eq_count)
                cursor:Advance()

                local closing_seq = "]"..string.rep("=",eq_count).."]"

                while cursor:Peek(#closing_seq) ~= closing_seq and cursor:Peek() ~= "" do
                    cursor:Advance()
                end

                if cursor:Peek(#closing_seq) == closing_seq then
                    cursor:Advance(#closing_seq)
                end

                feedback.t = Token.Enum["COMMENT"]
                feedback.v = string.sub(src,start,cursor.Location.Index-1)

                return feedback
            end
        end

        cursor:Advance(2) -- goes over the 2 --

        while cursor:Peek() ~= "\n" and cursor:Peek() ~= "" do
            cursor:Advance()
        end

        feedback.t = Token.Enum["COMMENT"]
        feedback.v = string.sub(src,start,cursor.Location.Index-1)
    end

    return feedback
end
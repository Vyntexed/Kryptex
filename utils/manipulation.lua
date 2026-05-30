return {
    tables = {
        add_array_tables = function (t1,t2)
            local a = {}

            for i, v in ipairs(t1) do
                table.insert(a,v)
            end

            for i, v in ipairs(t2) do
                table.insert(a,v)
            end

            return a
        end,

        add_tables = function (t1,t2)
            local a = {}

            for i, v in pairs(t1) do
                table.insert(a,v)
            end

            for i, v in pairs(t2) do
                table.insert(a,v)
            end

            return a
        end
    }
}

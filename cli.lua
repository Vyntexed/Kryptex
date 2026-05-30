local logger = require("utils.logger")
local filesystem = require("utils.filesystem")
local utils = require("utils.general")

filesystem.rmdir("output")
filesystem.mkdir("output/system")

local tokenizer = require("systems.lexer.Lexer")

local parameters = {
    ["output"] = true, -- takes value (false or true)
    ["input"] = true,
    ["dialect"] = true,
    ["help"] = false,
}

local flags = {}
local count = 0

do
    local bl = {}

    for i,v in pairs(arg) do
        if i > 0 and string.sub(v,1,2) == "--" and bl[i] ~= true then
            
            local nm = string.lower(string.sub(v,3,#v))

            if parameters[nm] == nil then
                print("Unrecognized parameter "..'"'..nm..'". Use the --help flag for help.')
                os.exit()
            end

            if parameters[nm] == true then
                if arg[i+1] == nil then
                    print('Parameter "'..nm..'" requires an argument, but no argument was given. Use the --help flag for help.')
                    os.exit()
                end

                bl[i+1] = true
                flags[nm] = arg[i+1]
                count = count + 1
            else
                flags[nm] = true
                count = count + 1
            end
        end
    end
end

if flags["help"] == true then
    print("This is the Command Line Interface for the Kryptex which is ai lua/luau obfuscator. Below you can find helpful information")
    print("    Github: https://github.com/Vyntexed/Kryptex/")
    print("    Version: 0.0.1\n")
    print("    All flags:")
    print("         --help")
    print("             Takes no arguments, provides information on the CLI")
    print("         --input")
    print("             Path to input file from the directory that the script is being run in.")
    print("             This argument is required. ")
    print("         --output")
    print("             This parameter is optional. Defaults to output.lua")
    print("             This parameter will output obfuscated source code to the specified location")
    print("         --dialect")
    print("             Optional parameter. Defaults to lua. (No built in detector)")
    print('             Takes either lua or luau')
    os.exit()
end

local input = "input.lua"
local output = "output.lua"
local dialect = "lua"

if count >= 1 then
    if flags["input"] ~= nil then
        input = flags["input"] 
    end

    if flags["output"] ~= nil then
        output = flags["output"]
    end

    if flags["dialect"] ~= nil then
        dialect = flags["dialect"]

        if dialect ~= "lua" and dialect ~= "luau" then
            print("Invalid dialect selected. Use the --help flag for help.")
            os.exit()
        end
    end
else
    print("Input file: ")
    input = io.read("*l")
    print("Output file: ")
    output = io.read("*l")
    print("Dialect (lua, luau): ")
    dialect = io.read("*l")

    if input == nil or string.gsub(tostring(input)," ","") == "" then
        print("Invalid input file given, try re-running the CLI.")
        os.exit()
    end

    if output == nil or string.gsub(tostring(output)," ","") == "" then
        output = "output.lua"
    end

    if string.lower(dialect) ~= "lua" and string.lower(dialect) ~= "luau" then
        print("Invalid dialect selected, try entering either lua or luau.")
        os.exit()
    end
end

local input_file = io.open(input,"r")

if input_file == nil then
    print("Input file does not exist.")
    os.exit()
end

filesystem.rmdir("output")

filesystem.mkdir("output/system")

local code_input = input_file:read("*a")

input_file:close()

local code_output = ""

local tokenizer_output = io.open("output/system/lexer_o.ktx","w")

tokenizer = tokenizer.new(code_input,dialect)
local tot = tokenizer:Run()

for i, v in pairs(tot) do
    local tw = tostring(v.TYPE)

    if v.TYPE == "COMMENT" then
        tw = tw..'("'..v.VALUE..'")'
    else
        tw = tw..'("'..v.VALUE..'")'
    end

    if v.DATA ~= nil and v.DATA.COMMENT ~= nil then
        tw = tw.." --"..v.DATA.COMMENT
    end

    tw = tw.."\n"

    tokenizer_output:write(tw)
end

tokenizer_output:close()

do
   local a = io.open("output/"..output,"w")
   a:write(code_output)
   a:close()
end

logger.close_all()
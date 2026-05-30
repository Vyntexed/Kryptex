local logger = require("utils.logger").new("Lexer")
local utils = require("utils.general")

-- Lexer modules

local Reader = require("systems.lexer.Reader")
local lexicon = require("systems.lexer.lexicon")
local tokens = require("systems.lexer.Token")

-- Main code

local Lexer = {}
Lexer.__index = Lexer

function Lexer.new(Code,Dialect)
    local self = setmetatable({},Lexer)
    self.Code = Code
    self.Dialect = Dialect

    return self
end

function Lexer:Run()

    logger.log("INFO","Lexer.Run","Starting the tokenization process on a file the size of "..utils.formatSize(#self.Code))

    local t = utils.timer() 

    lexicon = lexicon.new(self.Dialect)

    local reader = Reader.new(self.Code,lexicon:Build())
    
    local result = reader:Run()

    logger.log("INFO","Lexer.Run","Tokenization complete ("..t()..")")
    
    return result 
end

return Lexer
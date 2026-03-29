local Vector2 = require "Vector2"

local liveSplit = {}
liveSplit.__index = liveSplit


function liveSplit.new()
    local self = setmetatable({}, liveSplit)

    self.position = Vector2.new()
    self.size = Vector2.new()
    self.splits = {}
    self.time = 0

    return self
end

function liveSplit:draw()
    love.graphics.setColor(.3, .3, .3, .5)
    love.graphics.rectangle("fill", self.position.x, self.position.y, self.size.x, self.size.y)
end
math.randomseed(os.clock()+2)

local Vector2 = require "Vector2"

local Food = {}
Food.__index = Food

function Food.new(spawnPosition)
    local self = setmetatable({}, Food)

    self.isFood = true

    self.velocity = Vector2.zero
    self.maxVelocity = 50
    self.baseFriction = 0
    self.acceleration = Vector2.zero
    self.friction = self.baseFriction

    self.position = spawnPosition or Vector2.new()
    self.radius = 5
    self.colorSat = math.random()

    return self
end

function Food:update(dt)
    if self.velocity:magnitude() < .1 then
        self.velocity = Vector2.zero
    elseif self.velocity:magnitude() ~= 0 then
        self.velocity = self.velocity - self.velocity:unit()*math.min(self.friction*dt, self.velocity:magnitude())
    end
    self.velocity = self.velocity + self.acceleration*dt
    if self.velocity:magnitude() > self.maxVelocity then
        self.velocity = self.velocity:unit()*self.maxVelocity
    end
    self.acceleration = Vector2.zero
    self.friction = self.baseFriction
    self.position = self.position + self.velocity*dt
end

function Food:draw()
    love.graphics.setColor(1, self.colorSat, self.colorSat, 1)
    love.graphics.circle("fill", self.position.x, self.position.y, math.abs(self.radius))
end

return Food
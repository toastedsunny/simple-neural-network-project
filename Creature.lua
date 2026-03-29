local PI = 4*math.atan(1)

local Vector2 = require "Vector2"
local NeuralNetwork = require "NeuralNetwork"
local numberRemap   = require "numberRemap"

local Creature = {}
Creature.__index = Creature

function Creature.new(spawnPosition, direction, life)
    local self = setmetatable({}, Creature)

    self.isCreature = true

    self.brain = NeuralNetwork.new({3, 16, 16, 4})
    self.position = spawnPosition or Vector2.new()
    self.direction = 0
    self.directionVector = Vector2.xAxis

    self.last360Direction = self.direction
    self.last360Reset = self.direction
    self.last360Turning = -1
    self.last360Turn2 = -1

    self.velocity1d = 0
    self.velocity = Vector2.zero
    self.maxVelocity = 500
    self.baseFriction = 500
    self.acceleration = 0
    self.friction = self.baseFriction

    self.life = life or 0
    self.fitness = 0

    self.heldTimes = {0, 0, 0, 0}

    self.moveSpeed = 325
    self.turnSpeed = 2*PI
    self.size = 10
    self.player = false

    self:setDirection(direction or 0)

    return self
end

function Creature:update(foods, target, dt)
    if love.keyboard.isDown("up") then
        self:move(1, dt)
    elseif love.keyboard.isDown("down") then
        self:move(2, dt)
    end
    if love.keyboard.isDown("right") then
        self:move(3, dt)
    elseif love.keyboard.isDown("left") then
        self:move(4, dt)
    end
    local closestFood = foods[1]
    local foodIndex = 1
    for j, food in ipairs(foods) do
        if (food.position-self.position):magnitude() < (closestFood.position-self.position):magnitude() then
            closestFood = food
            foodIndex = j
        end
    end
    if not closestFood then
        closestFood = target
    end
    local directionToFood = (closestFood.position-self.position)
    local distanceToFood = directionToFood:magnitude()
    directionToFood = directionToFood:unit()
    local directionForwardDot = self.directionVector:dot(directionToFood)
    local directionRightDot = self.directionVector:rotate(PI/2):dot(directionToFood)
    self.brain:input({numberRemap.remap(directionForwardDot, -1, 1, 0 , 1), numberRemap.remap(directionRightDot, -1, 1, 0 , 1), numberRemap.sigmoid(distanceToFood)})
    local output = self.brain:output()
    for i, v in ipairs(output) do
        if v > .5 then
            self:move(i, dt)
        end
    end
    --self:moveP(output, dt)
    self:updatePosition(dt)
    --self.position = self.position + self.directionVector*self.velocity1d*dt
    local fitChange = ((1-distanceToFood/200) + directionForwardDot)*dt
    if distanceToFood < (closestFood.radius and closestFood.radius or -1) then
        --closestFood.position = Vector2.new(math.random(0, 640), math.random(0, 640))
        table.remove(foods, foodIndex)
        fitChange = fitChange + 20*directionForwardDot
        self.life = self.life + 10*directionForwardDot
    end
    self.fitness = self.fitness + fitChange
    self.life = self.life - dt
end

function Creature:updatePosition(dt)
    if self.velocity:magnitude() < .1 then
        self.velocity = Vector2.zero
    elseif self.velocity:magnitude() ~= 0 then
        self.velocity = self.velocity - self.velocity:unit()*math.min(self.friction*dt, self.velocity:magnitude())
    end
    self.velocity = self.velocity + self.directionVector*self.acceleration*dt
    if self.velocity:magnitude() > self.maxVelocity then
        self.velocity = self.velocity:unit()*self.maxVelocity
    end
    self.acceleration = 0
    self.friction = self.baseFriction
    self.position = self.position + self.velocity*dt
end

function Creature:mutate(export, mutationChance)
    local mutated = export or self.brain:export()
    mutationChance = mutationChance or .5
    for j, v in ipairs(mutated.neurons) do
        if math.random() < mutationChance then
            mutated.neurons[j] = v+numberRemap.remap(math.random(), 0, 1, -1, 1)
        end
    end
    for j, v in ipairs(mutated.connections) do
        if math.random() < mutationChance then
            mutated.connections[j] = v+numberRemap.remap(math.random(), 0, 1, -1, 1)
        end
    end
    self.brain = NeuralNetwork.import(mutated)
    self.brain.r = numberRemap.clamp(self.brain.r + math.random(-100, 100)/100/(10), 0, 1)
    self.brain.g = numberRemap.clamp(self.brain.g + math.random(-100, 100)/100/(10), 0, 1)
    self.brain.b = numberRemap.clamp(self.brain.b + math.random(-100, 100)/100/(10), 0, 1)
end

local sssdfg = love.graphics.newImage("images/sssdfgcat.png")
local car = love.graphics.newImage("images/cat.jpg")

function Creature:draw(r, g, b, lr, lg, lb)
    love.graphics.stencil(function()
        love.graphics.circle("fill", self.position.x, self.position.y, self.size)
    end)
    love.graphics.setStencilTest("greater", 0)
    love.graphics.setColor(r or self.brain.r, g or self.brain.g, b or self.brain.b, .9)
    love.graphics.circle("fill", self.position.x, self.position.y, self.size)
    --love.graphics.setColor(1, 1, 1, 1)
    if self.player then
        love.graphics.draw(car, self.position.x, self.position.y, self.direction+PI*1.5, self.size*2/960, self.size*2/910, 480, 455)
    else
       love.graphics.draw(sssdfg, self.position.x, self.position.y, self.direction+PI*1.5, self.size*2/128, self.size*2/128, 64, 64) 
    end
    love.graphics.setStencilTest()
    love.graphics.setColor(lr or 0, lg or 0, lb or 0, .9)
    love.graphics.setLineWidth(1)
    love.graphics.circle("line", self.position.x, self.position.y, self.size)
    love.graphics.setColor(1, 0, 0, 1)
    love.graphics.setLineWidth(3)
    --[[love.graphics.setColor(1, 0, 0, 1)
    love.graphics.setLineWidth(3)
    love.graphics.line(
        self.position.x,
        self.position.y,
        self.position.x+math.cos(self.last360Reset)*15,
        self.position.y+math.sin(self.last360Reset)*15
    )
    love.graphics.setColor(0, 1, 0, 1)
    love.graphics.setLineWidth(2)
    love.graphics.line(
        self.position.x,
        self.position.y,
        self.position.x+math.cos(self.last360Direction)*20,
        self.position.y+math.sin(self.last360Direction)*20
    )]]
    love.graphics.setColor(self.elite and 1 or 0, 1, self.elite and 0 or 1, .5)
    love.graphics.setLineWidth(3)
    love.graphics.line(
        self.position.x,
        self.position.y,
        self.position.x+self.directionVector.x*(self.size+2),
        self.position.y+self.directionVector.y*(self.size+2)
    )
    love.graphics.setColor(1, 1, 1, .7)
    love.graphics.print(string.format("fit:%.2f",self.fitness), self.position.x+5, self.position.y+5)
    love.graphics.print(string.format("life:%.2f",self.life), self.position.x+5, self.position.y+20)
    --love.graphics.print(string.format("pos:%s", self.position:toString()), self.position.x+5, self.position.y+35)
    --love.graphics.print(string.format("rad:%.2f", self.direction), self.position.x+5, self.position.y+50)
    --love.graphics.print(string.format("dir:%s",self.directionVector:toString()), self.position.x+5, self.position.y+65)
end

function Creature:move(input, dt)
    self.heldTimes[input] = self.heldTimes[input] and self.heldTimes[input] + dt or 0
    if input == 1 then
        --self.position = self.position + self.directionVector*self.moveSpeed*dt
        self.acceleration = (self.moveSpeed + self.baseFriction)
        self.velocity1d = numberRemap.clamp(self.velocity1d + self.moveSpeed*dt, -self.maxVelocity, self.maxVelocity)
    elseif input == 2 then
        --self.position = self.position - self.directionVector*self.moveSpeed*dt
        self.acceleration = -(self.moveSpeed + self.baseFriction)
        self.velocity1d = numberRemap.clamp(self.velocity1d - self.moveSpeed*dt, -self.maxVelocity, self.maxVelocity)
    elseif input == 3 then
        self:addDirection(self.turnSpeed*dt)
    elseif input == 4 then
        self:addDirection(-self.turnSpeed*dt)
    end
end

function Creature:moveP(input, dt)
    --self.position = self.position + self.directionVector*self.moveSpeed*dt*input[1]
    --self.position = self.position - self.directionVector*self.moveSpeed*dt*input[2]
    self.acceleration = self.moveSpeed*dt*(input[1] - input[2])
    self:addDirection(self.turnSpeed*dt*input[3])
    self:addDirection(-self.turnSpeed*dt*input[4])
end

function Creature:addDirection(radian)
    self:setDirection(self.direction + radian)
    if numberRemap.clamp(radian*math.huge, -1, 1) ~= self.last360Turning then -- positive = right
        self.last360Reset = self.direction
        self.last360Turning = numberRemap.clamp(radian*math.huge, -1, 1)
    elseif self.last360Turning ~= self.last360Turn2 and math.abs(self.last360Reset-self.direction) > PI/4 then
        self.last360Direction = self.direction
        self.last360Turn2 = numberRemap.clamp(radian*math.huge, -1, 1)
    end
    if math.abs(self.last360Direction-self.direction) > 2*PI then
        --self.fitness = self.fitness - 1*math.abs(radian/self.turnSpeed) --math.abs(self.last360Direction-self.direction)
    end
end

function Creature:setDirection(radian)
    --radian = radian%(2*PI)
    self.direction = radian
    self.directionVector = Vector2.new(math.cos(radian), math.sin(radian))
end

return Creature
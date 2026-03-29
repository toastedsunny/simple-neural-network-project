local Vector2       = require "Vector2"
local Creature      = require "Creature"
local QuadTree      = require "QuadTree"
local NeuralNetwork = require "NeuralNetwork"
local numberRemap   = require "numberRemap"
local json          = require "json"
local Food          = require "Food"
local LineGraph     = require "LineGraph"

local lldebugger
if arg[2] == "debug" then
    lldebugger = require("lldebugger")
    lldebugger.start()
end

local grid = {}

for i = 1, 128, 1 do
    grid[i] = {}
    for j = 1, 128, 1 do
        grid[i][j] = 0
    end
end

local EULER = math.exp(1)
local PI = 4*math.atan(1)
math.randomseed(os.time())

local nelly = Creature.new(Vector2.new(10, 320), 0)
nelly.player = true
--nelly.moveSpeed = 300
nelly.size = 15

local johnFood = Food.new(Vector2.new(320, 320))
johnFood.radius = -30
johnFood.colorSat = 1

local saveDirectoryItems = {}
local saves = {"save1.txt", "save2.txt", "save3.txt", "save4.txt", "save5.txt", "save6.txt", "save7.txt", "save8.txt", "save9.txt" }
local saveSlot = 1

local timer = math.huge
local timeElapsed = 0
local realTimeElapsed = 0
local duration = 60
local generation = 0
local highestFit = 0
local highestFitG = 0

local topFits = {}
local highlightedCreature = nil
local forceLoad = false

local nOfCreatures = 10
local nOfTopCreatures = 2
local nOfrandomCreatures = 0 -- how much of the total population is always has a random brain

local nOfFood = 100

local creatures = {}
local foods = {}

local fitGraph = LineGraph.new(Vector2.new(320, 100), Vector2.new(320, 540), Vector2.new(1, 5), Vector2.new(10, 100))
fitGraph:newTrack("fitness", 1, .5, 0, 1, 1)
local outGraph = LineGraph.new(Vector2.new(320, 100), Vector2.new(0, 540), Vector2.new(1/100, 1/100), Vector2.new(10, .5))
outGraph:newTrack("F", 1, .5, .5, 1, 4)
outGraph:newTrack("B", .5, 1, 1, 1, 3)
outGraph:newTrack("R", .5, .5, 1, 1, 2)
outGraph:newTrack("L", 1, 1, .5, 1, 1)

local vineboom = love.audio.newSource("audio/vine-boom.mp3", "static")
vineboom:setVolume(.1)

local function sortByFitness(a, b)
    if a and b then
        return a.fitness > b.fitness
    end
    return a
end

local function findFittest(n)
    if #creatures > 0 and not forceLoad then
        n = n or 1
        table.sort(creatures, sortByFitness)

        for i = 1, n, 1 do
            table.insert(topFits, creatures[i])
        end

        table.sort(topFits, sortByFitness)
        for i = #topFits, 1, -1 do -- removes duplicates and negative fitness
            if topFits[i].fitness <= 0 or topFits[i] == topFits[i-1] then
                table.remove(topFits, i)
            end
        end

        for i = #topFits, n+1, -1 do
            table.remove(topFits, i)
        end
    end
end

function love.load()
    love.graphics.setBackgroundColor(.5, .5, .5, 1)
    saveDirectoryItems = love.filesystem.getDirectoryItems("saves")
end

function love.update(dt)
    local mouseX, mouseY = love.mouse.getPosition()
    local mousePosition = Vector2.new(mouseX, mouseY)

    realTimeElapsed = realTimeElapsed + dt

    local stepsPerFrame = 1
    local fixedFrameRate = 60
    local speedUpTime = 10 -- simulated seconds per frame
    if love.keyboard.isDown("space") then
        stepsPerFrame = speedUpTime*fixedFrameRate
        dt = 1/fixedFrameRate
    end
    for _ = 1, stepsPerFrame, 1 do
        timeElapsed = timeElapsed + dt
        if timer > duration or #creatures <= 0 or forceLoad then
            timer = 0
            generation = #topFits > 0 and generation + 1 or 0
            highestFit = 0
            findFittest(nOfTopCreatures)
            creatures = {}
            for i = 1, nOfCreatures, 1 do
                local creature = Creature.new(Vector2.new(math.random(0, 640), math.random(0, 640)), math.random()*2*PI, 5)
                if topFits[1] and not topFits[i] and i > (#topFits + nOfrandomCreatures) then
                    creature:mutate(topFits[math.random(1, #topFits)].brain:export(), .2)
                elseif topFits[i] then
                    creature.brain = topFits[i].brain
                    creature.elite = true
                end
                creatures[i] = creature
            end
            foods = {}
            for i = 1, nOfFood, 1 do
                foods[i] = Food.new(Vector2.new(math.random(0, 640), math.random(0, 640)))
            end
            forceLoad = false
            collectgarbage("collect")
        else
            timer = timer + dt
        end
        if #foods <= 0 then
            for i = 1, nOfFood, 1 do
                foods[i] = Food.new(Vector2.new(math.random(0, 640), math.random(0, 640)))
            end
        end

        if love.keyboard.isDown("w") then
            nelly:move(1, dt)
        elseif love.keyboard.isDown("s") then
            nelly:move(2, dt)
        end
        if love.keyboard.isDown("d") then
            nelly:move(3, dt)
        elseif love.keyboard.isDown("a") then
            nelly:move(4, dt)
        end
        if love.keyboard.isDown("f") then
            nelly.position = Vector2.new(320, 320)
            nelly:setDirection(0)
        end

        nelly:updatePosition(dt)
        --nelly.position = nelly.position + nelly.directionVector*nelly.velocity1d*dt

        --[[for i = 1, 128, 1 do
            grid[i] = {}
            for j = 1, 128, 1 do
                grid[i][j] = 0
            end
        end]]

        --local r, c = vector2ToGrid(nelly.position, 5, 640)
        --grid[r][c] = grid[r][c] + 1

        for i = #foods, 1, -1 do
            local food = foods[i]
            food.acceleration = Vector2.new(math.random(-100, 100), math.random(-100, 100)):unit()*25
            food:update(dt)
            --[[if (nelly.position-food.position):magnitude() < food.radius then
                food.position = Vector2.new(math.random(0, 640), math.random(0, 640))
                nelly.fitness = nelly.fitness + 10
            end]]
        end

        for i = #creatures, 1, -1 do
            local creature = creatures[i]
            creature:update(foods, johnFood, dt)
            if stepsPerFrame == 1 and (creature.position-mousePosition):magnitude() < creature.size + 15 then
                highlightedCreature = creature
            end
            if creature.fitness > highestFit then
                highestFit = creature.fitness
            end
            if creature.fitness > highestFitG then
                highestFitG = creature.fitness
            end
            if creature.life <= 0 then
               table.remove(creatures, i)
               --love.audio.play(vineboom)
            end
            --local r, c = vector2ToGrid(creature.position, 5, 640)
            --grid[r][c] = grid[r][c] + 1
        end
        findFittest(nOfTopCreatures)
        johnFood.position = Vector2.new(320+math.cos(os.clock()/2/PI)*320, 320+math.sin(os.clock()/2/PI)*320)
        
        if creatures[1] then
        local out = creatures[1].brain:output()
            fitGraph:addPoint("fitness", Vector2.new(timeElapsed, creatures[1].fitness))
            outGraph:addPoint("F", Vector2.new(timeElapsed, out[1]))
            outGraph:addPoint("B", Vector2.new(timeElapsed, out[2]))
            outGraph:addPoint("R", Vector2.new(timeElapsed, out[3]))
            outGraph:addPoint("L", Vector2.new(timeElapsed, out[4]))
        end
        fitGraph:setScroll(timeElapsed, 0)
        fitGraph:cull("fitness")
        outGraph:setScroll(timeElapsed, 0)
        outGraph:cull("F")
        outGraph:cull("B")
        outGraph:cull("R")
        outGraph:cull("L")
    end
end

function love.keypressed(key, scancode, isrepeat)
    if key == "l" then -- cycle save
        saveSlot = saveSlot+1
        if saveSlot > #saves then
            saveSlot = 1
        end
    elseif key == "p" then -- reset networks
        forceLoad = true
        generation = 0
        highestFitG = 0
        timeElapsed = 0
        realTimeElapsed = 0
        topFits = {}
    elseif key == "o" then -- skip generation
        timer = math.huge
    elseif key == "i" then -- load save
        local raw, size = love.filesystem.read("saves/"..saves[saveSlot])
        print(raw, size)
        if raw then
            forceLoad = true
            local creature = Creature.new()
            creature.brain = NeuralNetwork.import(json.decode(raw))
            if love.keyboard.isDown("n") then
                topFits = {creature}
            else
                table.insert(topFits, 1, creature)
            end
        end
    elseif (key == "y" and love.keyboard.isDown("n")) or (key == "n" and love.keyboard.isDown("y")) then -- write save
        if topFits[1] then
            local succ, msg = love.filesystem.write("saves/"..saves[saveSlot], json.encode(topFits[1].brain:export()))
            print(succ, msg)
        end
    end
end

function love.draw()
    --QuadTree.new(grid, 128)
    johnFood:draw()
    for _, food in ipairs(foods) do
        food:draw()
    end
    for i = #creatures-1, 0, -1 do -- draws fittest last (on top), 0 == last draws the least fit on top
        local creature = i == 0 and creatures[#creatures] or creatures[i]
        local r, g, b
        if creature == topFits[1] then
            r, g, b = 1, 1, 0
        elseif creature == creatures[1] then
            r, g, b = 0, 1, 0
        elseif creature == creatures[#creatures] then
            r, g, b = 1, 0, 0
        elseif creature.fitness > highestFitG*.9 then
            r, g, b = 0, 1, 1
        elseif creature.fitness > highestFit*.9 then
            r, g, b = 0, 0, 1
        else
            r, g, b = .25, .25, .25
        end
        creature:draw(nil, nil, nil, r, g, b)
    end
    nelly:draw(0, 1, 0)

    love.graphics.setColor(0, 0, 0, .1)
    love.graphics.rectangle("fill", 0, 0, 640, 18*9)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(string.format("real time elapsed:%010.2f",realTimeElapsed), 0, 0)
    love.graphics.print(string.format("time elapsed:%010.2f",timeElapsed), 0, 18*1)
    love.graphics.print(string.format("time left:%06.2f",duration-timer), 0, 18*2)
    love.graphics.print(string.format("generation:%03d", generation), 0, 18*3)
    love.graphics.setColor(1, 1, 0, 1)
    love.graphics.print(string.format("highest global fitness:%06.2f", highestFitG), 0, 18*4)
    love.graphics.setColor(0, 1, 0, 1)
    love.graphics.print(string.format("highest generation fitness:%06.2f", highestFit), 0, 18*5)
    if topFits[1] then
        love.graphics.setColor(1, 1, 0, 1)
        local out = topFits[1].brain:output()
        love.graphics.print(string.format("Fittest Network: Forward:%f, Backward:%f, Right:%f, Left:%f", out[1], out[2], out[3], out[4]), 0, 18*6)
    end
    if creatures[1] then
        love.graphics.setColor(0, 1, 0, 1)
        local out = creatures[1].brain:output()
        love.graphics.print(string.format("Fittest Living Network: Forward:%f, Backward:%f, Right:%f, Left:%f", out[1], out[2], out[3], out[4]), 0, 18*7)
    end
    if creatures[#creatures] then
        love.graphics.setColor(1, 0, 0, 1)
        local out = creatures[#creatures].brain:output()
        love.graphics.print(string.format("Unfittest Living Network: Forward:%f, Backward:%f, Right:%f, Left:%f", out[1], out[2], out[3], out[4]), 0, 18*8)
    end
    --love.graphics.setColor(1, 1, 1, 1)
    --love.graphics.print(string.format("nelly:%06.2f", nelly.fitness), 0, 18*11)
    love.graphics.setColor(1, .7, .7, 1)
    love.graphics.print(string.format("save to: %s", saves[saveSlot]), 0, 540)
    love.graphics.print(table.concat(saveDirectoryItems, ", "),0, 500)
    love.graphics.print("[P] to reset, [O] skip generation, [I] to load into top, [I + N] to load override, [Y + N] to save, [L] to cycle.", 0, 555)
    if highlightedCreature then
        local mouseX, mouseY = love.mouse.getPosition()
        mouseX = mouseX + 15
        love.graphics.setColor(0, 0, 0, .5)
        local out = highlightedCreature.brain:output()
        love.graphics.rectangle("fill", mouseX, mouseY, 151, 32)
        love.graphics.setColor(1, 1, 0, 1)
        love.graphics.print(string.format("F:%f, B:%f", out[1], out[2]), mouseX, mouseY)
        love.graphics.print(string.format("R:%f, L:%f", out[3], out[4]), mouseX, mouseY + 18)
        highlightedCreature = nil
    end
    fitGraph:draw()
    outGraph:draw()
end



local love_errorhandler = love.errorhandler

function love.errorhandler(msg)
    if lldebugger then
        error(msg, 2)
    else
        return love_errorhandler(msg)
    end
end
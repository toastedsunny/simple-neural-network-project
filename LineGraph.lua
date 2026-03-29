local Vector2 = require "Vector2"
local LineGraph = {}
LineGraph.__index = LineGraph

local function sortByX(a, b)
    if a and b then
        return a.x < b.x
    end
    return a
end

function LineGraph.new(size, position, scale, gridUnit, offset)
    local self = setmetatable({}, LineGraph)

    self.size = size or Vector2.new(640, 480)
    self.canvas = love.graphics.newCanvas(self.size.x, self.size.y)
    self.tracks = {}
    self.zIndex = {}
    self.xBounds = Vector2.new(-math.huge, math.huge)
    self.yBounds = Vector2.new(-math.huge, math.huge)
    self.scale = scale or Vector2.one
    self.position = position or Vector2.zero
    self.offset = offset or Vector2.new(0, -self.size.y)
    self.scrollOffset = Vector2.zero
    self.gridEnabled = true
    self.gridUnit = gridUnit or Vector2.one*10
    self.labelSize = 18
    self.labelSpacing = 5
    self.scrolling = false

    return self
end

function LineGraph:setScroll(x, y)
    x = x or 0
    y = y or 0
    self.xBounds = Vector2.new(x-self.size.x*self.scale.x, x)
    self.yBounds = Vector2.new(y, y+self.size.y*self.scale.y)
    self.scrollOffset = Vector2.new(-x/self.scale.x+self.size.x, y/self.scale.y)
end

function LineGraph:addPoint(trackName, vector2, unsorted)
    if not self.tracks[trackName] then
        self:newTrack(trackName)
    end
    table.insert(self.tracks[trackName].points, vector2)
    if unsorted then
        self:sortTrack(trackName)
    end
end

function LineGraph:newTrack(name, r, g, b, a, width)
    local track = {
        name = name,
        r = r or 1,
        g = g or 1,
        b = b or 1,
        a = a or 1,
        width = width or 1,
        points = {}
    }
    self.tracks[name] = track
    table.insert(self.zIndex, name)
end

function LineGraph:shiftTrackZIndex(trackName, zIndex)
    if self.tracks[trackName] then
        for i, name in ipairs(self.zIndex) do
            if name == trackName then
                table.remove(self.zIndex, i)
                break
            end
        end
        table.insert(self.zIndex, zIndex, trackName)
    end
end

function LineGraph:sortTrack(trackName)
    table.sort(self.tracks[trackName].points, sortByX)
end

function LineGraph:cull(trackName)
    local track = self.tracks[trackName]
    if track then
        for i = #track.points, 1, -1 do
            local point = track.points[i]
            if point.x < self.xBounds.x or point.x > self.xBounds.y or point.y < self.yBounds.x or point.y > self.yBounds.y then
                table.remove(track.points, i)
            end
        end
    end
end

function LineGraph:draw()
    love.graphics.setCanvas(self.canvas)
    love.graphics.clear(.2, .2, .2, .5)
    if self.gridEnabled then
        love.graphics.setColor(1, 1, 1, .2)
        love.graphics.setLineWidth(1)
        if self.gridUnit.x > 0 then
            local scaledUnit = self.gridUnit.x/self.scale.x
            local xOffset = (self.offset.x + self.scrollOffset.x)%scaledUnit
            local xAmount = self.size.x/scaledUnit
            for i = 0, xAmount, 1 do
                love.graphics.line(xOffset + i*scaledUnit, 0, xOffset + i*scaledUnit, self.size.y)
            end
        end

        if self.gridUnit.y > 0 then
            local scaledUnit = self.gridUnit.y/self.scale.y
            local yOffset = (self.offset.y - self.scrollOffset.y)%scaledUnit
            local yAmount = self.size.y/scaledUnit
            for i = 0, yAmount, 1 do
                love.graphics.line(0, yOffset + i*scaledUnit, self.size.x, yOffset + i*scaledUnit)
            end
        end
    end
    --love.graphics.setColor(1, 1, 1, 1)
    --love.graphics.print((-self.scrollOffset*self.scale):toString(), 0, 0)
    for i, name in ipairs(self.zIndex) do
        local track = self.tracks[name]
        love.graphics.setColor(track.r, track.g, track.b, track.a)
        love.graphics.setLineWidth(track.width)
        for i = 2, #track.points, 1 do
            --love.graphics.setColor(0, 0, i/#track.points, 1)
            local prev = (track.points[i-1]/self.scale + self.offset + self.scrollOffset)
            local point = (track.points[i]/self.scale + self.offset + self.scrollOffset)
            love.graphics.line(prev.x, -prev.y, point.x, -point.y)
        end
    end
    for i, name in ipairs(self.zIndex) do -- loop again for labels so they draw on top
        local track = self.tracks[name]
        love.graphics.setColor(track.r, track.g, track.b, 1)
        love.graphics.rectangle("fill", 10, 10 + (i-1)*(self.labelSpacing + self.labelSize), self.labelSize, self.labelSize)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print(name, 15 + self.labelSize, 10 + (i-1)*(self.labelSpacing + self.labelSize))
    end
    love.graphics.setCanvas()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.canvas, self.position.x, self.position.y)
end

return LineGraph
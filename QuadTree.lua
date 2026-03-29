local numberRemap = require "numberRemap"

local Partition = {}
Partition.__index = Partition

function Partition.new(count, n, r, c, terminal, tl, tr, bl, br)
    local self = {}

    self.count = count
    self.instances = {}
    self.n = n*5
    self.r = r*5
    self.c = c*5
    self.terminal = terminal
    self.topLeft = tl
    self.topRight = tr
    self.bottomLeft = bl
    self.bottomRight = br

    love.graphics.setColor(.8, .7, .9, 1)
    love.graphics.setLineWidth(n/128*5)
    love.graphics.line(self.r, self.c, self.r + self.n, self.c)
    love.graphics.line(self.r, self.c, self.r, self.c + self.n)
    love.graphics.line(self.r + self.n, self.c, self.r + self.n, self.c + self.n)
    love.graphics.line(self.r, self.c + self.n, self.r + self.n, self.c + self.n)

    return self
end

local QuadTree = {}
QuadTree.__index = QuadTree

function QuadTree.new(grid, size)
    local self = setmetatable({}, QuadTree)

    self.threshold = 1
    self.grid = grid
    self.size = size
    --local bench = os.clock()
    self.tree = self:dfs(size, 0, 0)
    --print(os.clock()-bench)
    return self
end

function QuadTree:dfs(n, r, c)
    local count = 0
    local instances = {}
    for i = 1, n, 1 do
        for j = 1, n, 1 do
            count = count + (self.grid[r + i][c + j] or 0) -- each grid value is {count = number, instances = {}}
            if count > self.threshold then
                break
            end
        end
    end

    if count <= self.threshold then
        return Partition.new(count, n, r, c, true)
    end

    n = math.floor(n/2)

    local tl = self:dfs(n, r, c)
    local tr = self:dfs(n, r, c + n)
    local bl = self:dfs(n, r + n, c)
    local br = self:dfs(n, r + n, c + n)

    return Partition.new(nil, n, r, c, false, tl, tr, bl, br)
end

function QuadTree:queryRect()
    
end

function QuadTree:queryRadius()
    
end

function QuadTree:remove()
    
end

function QuadTree:insert()
    
end

function QuadTree.vector2ToCell(vector2, cellSize, bound)
    return
    math.ceil(numberRemap.clamp(vector2.x, 1, bound)/cellSize),
    math.ceil(numberRemap.clamp(vector2.y, 1, bound)/cellSize)
end

function QuadTree:draw()
    
end

function QuadTree:collapse()
    
end

return QuadTree
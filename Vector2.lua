local Vector2 = {}
local meta = {}
meta.__index = Vector2

local function sign(val)
    return math.max(math.min(val * math.huge, 1), -1)
end

function Vector2.new(x, y)
    local self = setmetatable({},meta)
    
    self.x = x or 0
    self.y = y or 0
    
    return self
end

function Vector2:magnitude()
    return math.sqrt(self.x^2+self.y^2)
end

function Vector2:unit()
    if self:magnitude() <= 0 then -- prevents dividing by zero and nan propagation
        return Vector2.xAxis -- a compremise
    end
    return self/self:magnitude()
end

-- equation operators

function Vector2:eq(other)
    return self.x == other.x and self.y == other.y
end

function Vector2:lt(other)
    return self.x < other.x and self.y < other.y
end

function Vector2:le(other)
    return self.x >= other.x and self.y >= other.y
end

-- misc operators

function Vector2:toString()
    return string.format("%.2f, %.2f", self.x, self.y)
end

-- math operators (atleast the useful ones)

function Vector2:add(other)
    if type(other) == "number" then
        return Vector2.new(self.x+other, self.y+other)
    end
    return Vector2.new(self.x+other.x, self.y+ other.y)
end

function Vector2:sub(other)
    return self:add(-other)
end

function Vector2:mul(other)
    if type(other) == "number" then
        return Vector2.new(self.x*other, self.y*other)
    end
    return Vector2.new(self.x*other.x, self.y*other.y)
end

function Vector2:div(other)
    if type(other) == "number" then
        return Vector2.new(self.x/other, self.y/other)
    end
    return Vector2.new(self.x/other.x, self.y/other.y)
end

function Vector2:unm()
    return self:mul(-1)
end

-- math library wrapping

function Vector2:cross(other) -- cross product
    return "not implemented"
end

function Vector2:dot(other) -- dot product
    return self.x*other.x + self.y*other.y
end

function Vector2:rotate(radian)
    return Vector2.new(self.x*math.cos(radian) - self.y*math.sin(radian), self.x*math.sin(radian) + self.y*math.cos(radian))
end

function Vector2:applyFunction(func, ...)
    return Vector2.new(func(self.x, ...), func(self.y, ...))
end

function Vector2:abs()
    return self:applyFunction(math.abs)
end

function Vector2:ceil()
    return self:applyFunction(math.ceil)
end

function Vector2:min()
    local min = math.min(self.x, self.y)
    return Vector2.new(min, min)
end

function Vector2:max()
    local max = math.max(self.x, self.y)
    return Vector2.new(max, max)
end

function Vector2:sign()
    return self:applyFunction(sign)
end

function Vector2:floor()
    return self:applyFunction(math.floor)
end

Vector2.zero = Vector2.new(0, 0)
Vector2.one = Vector2.new(1, 1)
Vector2.xAxis = Vector2.new(1, 0)
Vector2.yAxis = Vector2.new(0, 1)

meta.__add = Vector2.add
meta.__mul = Vector2.mul
meta.__sub = Vector2.sub
meta.__div = Vector2.div
meta.__unm = Vector2.unm
meta.__eq = Vector2.eq
meta.__lt = Vector2.lt
meta.__le = Vector2.le
meta.__len = Vector2.magnitude -- doesnt work :(
meta.__tostring = Vector2.toString

return Vector2
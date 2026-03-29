local EULER = math.exp(1)
local PI = 4*math.atan(1)

return {
    remap = function(value, low1, high1, low2, high2)
        return low2 + (value - low1) * (high2 - low2) / (high1 - low1)
    end,
    clamp = function(value, min, max)
        return math.max(math.min(value, max), min)
    end,
    sign = function(value)
        return math.max(math.min(value * math.huge, 1), -1)
    end,
    sigmoid = function(x)
        return 1/(1 + EULER^(-x))
    end,
    reLU = function(a)
        return math.max(0, a)
    end,
}
local Connection = {}
Connection.__index = Connection

function Connection.new(neuron1, neuron2, weight)
    local self = setmetatable({}, Connection)

    self.n1 = neuron1
    self.n2 = neuron2
    self.weight = weight or 0

    return self
end

return Connection
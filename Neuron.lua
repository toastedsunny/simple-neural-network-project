
local Neuron = {}
Neuron.__index = Neuron

function Neuron.new(activation, bias, connections)
    local self = setmetatable({}, Neuron)

    self.activation = activation or 0
    self.bias = bias or 0
    self.connections = connections or {}

    return self
end

return Neuron
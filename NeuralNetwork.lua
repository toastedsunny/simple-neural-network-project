local Neuron = require "Neuron"
local Connection = require "Connection"
local numberRemap= require "numberRemap"

math.randomseed(os.time())

local Network = {}
Network.__index = Network

function Network.new(size)
    local self = setmetatable({}, Network)

    self.r = math.random()
    self.g = math.random()
    self.b = math.random()
    self.size = size
    self.layers = {}
    for layer, n in ipairs(size) do
        self.layers[layer] = {}
        for i = 1, n, 1 do
            local n1 = Neuron.new(0, numberRemap.remap(math.random(), 0, 1, -1, 1))
            self.layers[layer][i] = n1
            if layer > 1 then
                for j, n2 in ipairs(self.layers[layer-1]) do
                    n1.connections[j] = Connection.new(n1, n2, numberRemap.remap(math.random(), 0, 1, -1, 1))
                end
            end
        end
    end

    return self
end

function Network.import(data)
    local self = setmetatable({}, Network)

    local offset = 0
    local cOffset = 0

    self.r = data.r
    self.g = data.g
    self.b = data.b
    self.size = data.size
    self.layers = {}
    for layer, n in ipairs(self.size) do
        self.layers[layer] = {}
        for i = 1, n, 1 do
            local n1 = Neuron.new(0, data.neurons[offset+i])
            self.layers[layer][i] = n1
            if layer > 1 then
                for j, n2 in ipairs(self.layers[layer-1]) do
                    n1.connections[j] = Connection.new(n1, n2, data.connections[cOffset+j])
                end
                cOffset = cOffset + #n1.connections
            end
        end
        offset = offset + n
    end

    return self
end

function Network:input(inputs)
    for i, v in ipairs(inputs) do
        self.layers[1][i].activation = v
    end
end

function Network:output()
    local out = {}
    for layer, neurons in ipairs(self.layers) do
        if layer > 1 then
            for i, neuron in ipairs(neurons) do
                local sum = 0
                for _, connection in pairs(neuron.connections) do
                    if connection.n1 == neuron then
                        sum = sum + connection.weight*connection.n2.activation
                    end
                end
                if layer == #self.layers then
                    neuron.activation = numberRemap.sigmoid(sum + neuron.bias)
                else
                    neuron.activation = numberRemap.reLU(sum + neuron.bias)
                end
                
                if layer == #self.layers then
                    out[i] = neuron.activation
                end
            end
        end
    end
    return out
end

function Network:choice()
    local max = 0
    local choice = 1
    for i,a in ipairs(self:output()) do
        if a > max then
            max = a
            choice = i
        end
    end
    return choice
end

function Network:backPropagation()
    
end

function Network:copy()
    return Network.import(self:export())
end

function Network:export()
    local out = {
        r = self.r,
        g = self.g,
        b = self.b,
        size = self.size,
        neurons = {},
        connections = {},
    }

    local offset = 0
    local cOffset = 0

    for layer, n in ipairs(self.layers) do
        for i, neuron in ipairs(n) do
            out.neurons[offset+i] = neuron.bias
            if layer > 1 then
                for j, connection in ipairs(neuron.connections) do
                    out.connections[cOffset+j] = connection.weight
                end
                cOffset = cOffset + #neuron.connections
            end
        end
        offset = offset + #n
    end

    return out
end

return Network
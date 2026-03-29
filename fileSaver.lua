local fileSaver = {
    slot = 1,
    directoryItems = {},
    mode = 1,
    buffer = {},
}

function fileSaver:write(filePath, data)
    return love.filesystem.write(filePath, data)
end

function fileSaver:read(filePath, bytes)
    return love.filesystem.read(filePath, bytes)
end

function fileSaver:updateDirectory()
    self.directoryItems = love.filesystem.getDirectoryItems("saves")
end

function fileSaver:saveSlot()
    
end

function fileSaver:loadSlot()
    
end

function fileSaver:loadToBuffer()
    
end

function fileSaver:loadBuffer()
    
end

return fileSaver
local State = {
    players = {},
    modules = {},
}

function State.setPlayer(source, data)
    State.players[source] = data
end

function State.getPlayer(source)
    return State.players[source]
end

function State.removePlayer(source)
    State.players[source] = nil
end

function State.registerModule(name, moduleData)
    State.modules[name] = moduleData
end

function State.getModule(name)
    return State.modules[name]
end

return State

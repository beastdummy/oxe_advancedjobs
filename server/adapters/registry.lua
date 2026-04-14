local AdapterRegistry = {}

local adapters = {}

function AdapterRegistry.register(name, adapter)
    adapters[name] = adapter
end

function AdapterRegistry.get(name)
    return adapters[name]
end

function AdapterRegistry.all()
    return adapters
end

return AdapterRegistry

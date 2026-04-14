local FuelNoop = {}

function FuelNoop.getFuel(_entity)
    return nil, 'fuel adapter not configured'
end

function FuelNoop.setFuel(_entity, _value)
    return false, 'fuel adapter not configured'
end

return FuelNoop

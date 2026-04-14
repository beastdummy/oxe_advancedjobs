local InventoryNoop = {}

function InventoryNoop.addItem(_inv, _item, _count, _metadata)
    return false, 'inventory adapter not configured'
end

function InventoryNoop.removeItem(_inv, _item, _count, _metadata)
    return false, 'inventory adapter not configured'
end

function InventoryNoop.openStash(_playerId, _stashId, _owner)
    return false, 'inventory adapter not configured'
end

return InventoryNoop

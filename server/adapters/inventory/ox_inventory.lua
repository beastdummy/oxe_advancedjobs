local InventoryOx = {}

function InventoryOx.addItem(inv, item, count, metadata)
    local success, response = exports.ox_inventory:AddItem(inv, item, count, metadata)
    return success, response
end

function InventoryOx.removeItem(inv, item, count, metadata)
    local success, response = exports.ox_inventory:RemoveItem(inv, item, count, metadata)
    return success, response
end

function InventoryOx.openStash(playerId, stashId, owner)
    exports.ox_inventory:forceOpenInventory(playerId, 'stash', {
        id = stashId,
        owner = owner,
    })

    return true
end

return InventoryOx

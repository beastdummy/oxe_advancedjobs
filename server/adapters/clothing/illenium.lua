local ClothingIllenium = {}

function ClothingIllenium.openWardrobe(source, workplace)
    if GetResourceState('illenium-appearance') ~= 'started' then
        return false, 'illenium_appearance_not_started'
    end

    TriggerClientEvent('oxe_advancedjobs:client:clothing:openWardrobe', source, {
        workplaceId = workplace.id,
        room = workplace.wardrobe and workplace.wardrobe.room or workplace.id,
    })

    return true
end

return ClothingIllenium

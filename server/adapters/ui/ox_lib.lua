local UiOxLib = {}

function UiOxLib.notify(source, payload)
    TriggerClientEvent('oxe_advancedjobs:client:ui:notify', source, payload)
    return true
end

function UiOxLib.progress(source, payload)
    TriggerClientEvent('oxe_advancedjobs:client:ui:progress', source, payload)
    return true
end

return UiOxLib

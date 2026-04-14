RegisterNetEvent('oxe_advancedjobs:client:ui:notify', function(payload)
    if not payload then
        return
    end

    lib.notify({
        title = payload.title,
        description = payload.description or payload.text,
        type = payload.type or 'inform',
        duration = payload.duration or 5000,
        position = payload.position,
    })
end)

local dashboardOpen = false

local function setDashboard(state)
    dashboardOpen = state
    if state then
        lib.setNuiFocus(false, false)
    else
        lib.resetNuiFocus()
    end

    SendNUIMessage({
        action = 'dashboard:visibility',
        data = {
            open = state,
        },
    })
end

RegisterCommand('oxejobs', function()
    setDashboard(not dashboardOpen)
end, false)

RegisterNUICallback('closeDashboard', function(_, cb)
    setDashboard(false)
    cb({ ok = true })
end)

RegisterNUICallback('triggerServerCallback', function(data, cb)
    if type(data) ~= 'table' or type(data.name) ~= 'string' then
        cb({
            ok = false,
            error = 'invalid_payload',
        })
        return
    end

    local eventName = ('oxe_advancedjobs:server:%s'):format(data.name)
    local ok, response = pcall(function()
        return lib.callback.await(eventName, false, data.payload)
    end)

    if not ok then
        cb({
            ok = false,
            error = response,
        })
        return
    end

    cb({
        ok = true,
        data = response,
    })
end)

RegisterNetEvent('oxe_advancedjobs:client:ui:progress', function(payload)
    if not payload then
        return
    end

    lib.progressBar({
        duration = payload.duration or 2500,
        label = payload.label or 'Working...',
        useWhileDead = payload.useWhileDead or false,
        canCancel = payload.canCancel ~= false,
        disable = payload.disable or {},
        anim = payload.anim,
        prop = payload.prop,
    })
end)

RegisterNetEvent('oxe_advancedjobs:client:clothing:openWardrobe', function(payload)
    if GetResourceState('illenium-appearance') ~= 'started' then
        lib.notify({
            title = 'Wardrobe',
            description = 'illenium-appearance is not started.',
            type = 'error',
        })
        return
    end

    TriggerEvent('illenium-appearance:client:openOutfitMenu')
end)

exports('triggerServerCallback', function(name, payload)
    local eventName = ('oxe_advancedjobs:server:%s'):format(name)
    return lib.callback.await(eventName, false, payload)
end)

exports('registerClientCallback', function(name, handler)
    local eventName = ('oxe_advancedjobs:client:%s'):format(name)
    lib.callback.register(eventName, function(payload)
        return handler(payload)
    end)

    return eventName
end)

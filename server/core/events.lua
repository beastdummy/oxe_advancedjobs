local Events = {}

local listeners = {}

function Events.on(eventName, handler)
    listeners[eventName] = listeners[eventName] or {}
    listeners[eventName][#listeners[eventName] + 1] = handler
end

function Events.emit(eventName, payload)
    local eventListeners = listeners[eventName]
    if not eventListeners then
        return
    end

    for i = 1, #eventListeners do
        eventListeners[i](payload)
    end
end

return Events

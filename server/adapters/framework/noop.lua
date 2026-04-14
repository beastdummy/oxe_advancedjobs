local FrameworkNoop = {}

function FrameworkNoop.getPlayer(_source)
    return nil
end

function FrameworkNoop.hasGroup(_source, _filter)
    return false
end

function FrameworkNoop.notify(_source, _text, _notifyType, _duration)
    return false, 'framework adapter not configured'
end

return FrameworkNoop

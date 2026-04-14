local UiNoop = {}

function UiNoop.notify(_source, _payload)
    return false, 'ui adapter not configured'
end

function UiNoop.progress(_source, _payload)
    return false, 'ui adapter not configured'
end

return UiNoop

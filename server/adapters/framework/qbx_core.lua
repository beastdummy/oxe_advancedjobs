local FrameworkQbxCore = {}

function FrameworkQbxCore.getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

function FrameworkQbxCore.hasGroup(source, filter)
    return exports.qbx_core:HasGroup(source, filter)
end

function FrameworkQbxCore.notify(source, text, notifyType, duration)
    exports.qbx_core:Notify(source, text, notifyType or 'inform', duration or 5000)
    return true
end

return FrameworkQbxCore

local BankingQbxCore = {}

function BankingQbxCore.addMoney(playerId, account, amount, reason)
    return exports.qbx_core:AddMoney(playerId, account or 'bank', amount, reason)
end

function BankingQbxCore.removeMoney(playerId, account, amount, reason)
    return exports.qbx_core:RemoveMoney(playerId, account or 'bank', amount, reason)
end

function BankingQbxCore.getBalance(playerId, account)
    local result = exports.qbx_core:GetMoney(playerId, account or 'bank')
    if result == false then
        return 0
    end

    return result
end

return BankingQbxCore

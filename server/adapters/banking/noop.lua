local BankingNoop = {}

function BankingNoop.addMoney(_playerId, _account, _amount, _reason)
    return false, 'banking adapter not configured'
end

function BankingNoop.removeMoney(_playerId, _account, _amount, _reason)
    return false, 'banking adapter not configured'
end

function BankingNoop.getBalance(_playerId, _account)
    return 0
end

return BankingNoop

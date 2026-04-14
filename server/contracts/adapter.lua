local AdapterContract = {}

function AdapterContract.validate(adapterName, adapter, requiredMethods)
    if type(adapter) ~= 'table' then
        return false, ('Adapter "%s" must return a table'):format(adapterName)
    end

    for i = 1, #requiredMethods do
        local methodName = requiredMethods[i]
        if type(adapter[methodName]) ~= 'function' then
            return false, ('Adapter "%s" missing method "%s"'):format(adapterName, methodName)
        end
    end

    return true
end

return AdapterContract

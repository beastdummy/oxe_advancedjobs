local CallbackContract = {}

local function validateField(value, rule, key)
    local ruleType = type(rule)

    if ruleType == 'string' then
        if type(value) ~= rule then
            return false, ('Field "%s" must be of type "%s"'):format(key, rule)
        end

        return true
    end

    if ruleType ~= 'table' then
        return false, ('Invalid rule for field "%s"'):format(key)
    end

    local expectedType = rule.type
    if expectedType and type(value) ~= expectedType then
        return false, ('Field "%s" must be of type "%s"'):format(key, expectedType)
    end

    return true
end

function CallbackContract.validatePayload(payload, schema, label)
    if not schema then
        return true
    end

    if type(schema) ~= 'table' then
        return false, ('Invalid %s schema'):format(label or 'payload')
    end

    if type(payload) ~= 'table' then
        return false, ('%s must be a table'):format(label or 'Payload')
    end

    for key, rule in pairs(schema) do
        local value = payload[key]
        local required = type(rule) == 'table' and rule.required == true

        if value == nil then
            if required then
                return false, ('Missing required field "%s"'):format(key)
            end
        else
            local ok, reason = validateField(value, rule, key)
            if not ok then
                return false, reason
            end
        end
    end

    return true
end

return CallbackContract

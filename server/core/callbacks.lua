local Callbacks = {}

local prefix = 'oxe_advancedjobs'
local logger
local contract

local function buildServerName(name)
    return ('%s:server:%s'):format(prefix, name)
end

local function buildClientName(name)
    return ('%s:client:%s'):format(prefix, name)
end

function Callbacks.configure(deps)
    logger = deps and deps.logger or logger
    contract = deps and deps.contract or contract
end

function Callbacks.register(name, handler)
    local eventName = buildServerName(name)

    lib.callback.register(eventName, function(source, payload)
        return handler(source, payload)
    end)

    return eventName
end

function Callbacks.registerValidated(name, handler, options)
    options = options or {}
    local requestSchema = options.request
    local responseSchema = options.response
    local allowNilResponse = options.allowNilResponse ~= false
    local eventName = buildServerName(name)

    lib.callback.register(eventName, function(source, payload)
        if contract and requestSchema then
            local validRequest, requestError = contract.validatePayload(payload, requestSchema, 'request payload')
            if not validRequest then
                if logger then
                    logger.error('callbacks', ('invalid request for %s: %s'):format(name, requestError), {
                        source = source,
                        payload = payload,
                    })
                end

                return {
                    ok = false,
                    error = 'invalid_request',
                    detail = requestError,
                }
            end
        end

        local response = handler(source, payload)
        if response == nil and allowNilResponse then
            return nil
        end

        if contract and responseSchema then
            local validResponse, responseError = contract.validatePayload(response, responseSchema, 'response payload')
            if not validResponse then
                if logger then
                    logger.error('callbacks', ('invalid response for %s: %s'):format(name, responseError), {
                        source = source,
                        response = response,
                    })
                end

                return {
                    ok = false,
                    error = 'invalid_response',
                    detail = responseError,
                }
            end
        end

        return response
    end)

    return eventName
end

function Callbacks.awaitClient(source, name, payload)
    return lib.callback.await(buildClientName(name), source, payload)
end

function Callbacks.serverEvent(name)
    return buildServerName(name)
end

function Callbacks.clientEvent(name)
    return buildClientName(name)
end

return Callbacks

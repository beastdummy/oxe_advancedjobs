local Logger = {}
local debugEnabled = false

local function stringify(value)
    if type(value) == 'table' then
        local ok, encoded = pcall(json.encode, value)
        if ok then
            return encoded
        end
    end

    return tostring(value)
end

function Logger.configure(options)
    debugEnabled = options and options.debug == true or false
end

function Logger.info(scope, message, data)
    local line = ('[oxe_advancedjobs][INFO][%s] %s'):format(scope, message)
    if data ~= nil then
        line = ('%s | %s'):format(line, stringify(data))
    end

    print(line)
end

function Logger.debug(scope, message, data)
    if not debugEnabled then
        return
    end

    local line = ('[oxe_advancedjobs][DEBUG][%s] %s'):format(scope, message)
    if data ~= nil then
        line = ('%s | %s'):format(line, stringify(data))
    end

    print(line)
end

function Logger.error(scope, message, data)
    local line = ('[oxe_advancedjobs][ERROR][%s] %s'):format(scope, message)
    if data ~= nil then
        line = ('%s | %s'):format(line, stringify(data))
    end

    print(line)
end

return Logger

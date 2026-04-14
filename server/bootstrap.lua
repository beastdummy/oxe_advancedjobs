local Bootstrap = {}

local resourceName = GetCurrentResourceName()
local loadedChunks = {}

function Bootstrap.load(path)
    if loadedChunks[path] then
        return loadedChunks[path]
    end

    local chunk = LoadResourceFile(resourceName, path)
    if not chunk then
        error(('Missing module file: %s'):format(path))
    end

    local fn, loadErr = load(chunk, ('@@%s/%s'):format(resourceName, path))
    if not fn then
        error(('Could not load module %s: %s'):format(path, loadErr))
    end

    local ok, result = pcall(fn)
    if not ok then
        error(('Could not execute module %s: %s'):format(path, result))
    end

    loadedChunks[path] = result
    return result
end

return Bootstrap

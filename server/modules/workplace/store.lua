local WorkplaceStore = {}

local FILE_PATH = 'data/workplaces.json'

local function decodeOrEmpty(raw)
    if not raw or raw == '' then
        return {}
    end

    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then
        return {}
    end

    return decoded
end

function WorkplaceStore.load(resourceName)
    local raw = LoadResourceFile(resourceName, FILE_PATH)
    return decodeOrEmpty(raw)
end

function WorkplaceStore.save(resourceName, workplaces)
    local payload = json.encode(workplaces or {})
    SaveResourceFile(resourceName, FILE_PATH, payload, -1)
end

return WorkplaceStore

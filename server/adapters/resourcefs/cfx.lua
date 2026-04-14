local ResourceFs = {}

local function isSafePath(path)
    if type(path) ~= 'string' or path == '' then
        return false
    end

    if path:find('%.%.', 1, true) then
        return false
    end

    if path:sub(1, 1) == '/' or path:sub(2, 2) == ':' then
        return false
    end

    return true
end

function ResourceFs.readFile(resource, path)
    if type(resource) ~= 'string' or resource == '' then
        return false, nil, 'invalid_resource'
    end

    if not isSafePath(path) then
        return false, nil, 'invalid_path'
    end

    local content = LoadResourceFile(resource, path)
    if content == nil then
        return false, nil, 'file_not_found'
    end

    return true, content
end

function ResourceFs.writeFile(resource, path, content)
    if type(resource) ~= 'string' or resource == '' then
        return false, 'invalid_resource'
    end

    if not isSafePath(path) then
        return false, 'invalid_path'
    end

    if type(content) ~= 'string' then
        return false, 'invalid_content'
    end

    SaveResourceFile(resource, path, content, -1)
    return true
end

return ResourceFs

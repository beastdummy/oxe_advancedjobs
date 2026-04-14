local ResourceFsNoop = {}

function ResourceFsNoop.readFile(_resource, _path)
    return false, nil, 'resourcefs adapter not configured'
end

function ResourceFsNoop.writeFile(_resource, _path, _content)
    return false, 'resourcefs adapter not configured'
end

return ResourceFsNoop

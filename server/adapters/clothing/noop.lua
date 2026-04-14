local ClothingNoop = {}

function ClothingNoop.openWardrobe(_source, _workplace)
    return false, 'clothing adapter not configured'
end

return ClothingNoop

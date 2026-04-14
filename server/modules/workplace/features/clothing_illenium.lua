local ClothingFeature = {}

function ClothingFeature.setup(ctx)
    local callbacks = ctx.callbacks
    local clothing = ctx.adapters.get('clothing')

    callbacks.registerValidated('workplace:clothing:openWardrobe', function(source, payload)
        local workplace = ctx.getWorkplace(payload.workplaceId)
        if not workplace then
            return { ok = false, error = 'workplace_not_found' }
        end

        if not workplace.wardrobe or workplace.wardrobe.enabled ~= true then
            return { ok = false, error = 'wardrobe_disabled' }
        end

        local ok, reason = clothing.openWardrobe(source, workplace)
        return {
            ok = ok == true,
            error = reason,
        }
    end, {
        request = {
            workplaceId = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            error = { type = 'string', required = false },
        },
    })
end

return ClothingFeature

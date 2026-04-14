local BossmenuFeature = {}

function BossmenuFeature.setup(ctx)
    local callbacks = ctx.callbacks
    local framework = ctx.adapters.get('framework')

    callbacks.registerValidated('workplace:bossmenu:open', function(source, payload)
        local workplace = ctx.getWorkplace(payload.workplaceId)
        if not workplace then
            return { ok = false, error = 'workplace_not_found' }
        end

        local hasAccess = framework.hasGroup(source, { [workplace.group] = payload.grade or 0 })
        if not hasAccess then
            return { ok = false, error = 'no_access' }
        end

        return { ok = true, workplace = workplace.id }
    end, {
        request = {
            workplaceId = { type = 'string', required = true },
            grade = { type = 'number', required = false },
        },
        response = {
            ok = { type = 'boolean', required = true },
        },
    })
end

return BossmenuFeature

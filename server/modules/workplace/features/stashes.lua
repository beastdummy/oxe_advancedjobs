local StashesFeature = {}

function StashesFeature.setup(ctx)
    local callbacks = ctx.callbacks
    local inventory = ctx.adapters.get('inventory')

    callbacks.registerValidated('workplace:stash:open', function(source, payload)
        local workplace = ctx.getWorkplace(payload.workplaceId)
        if not workplace then
            return { ok = false, error = 'workplace_not_found' }
        end

        local stashId = payload.stashId
        if not stashId and workplace.stashes and workplace.stashes[1] then
            stashId = workplace.stashes[1].id
        end

        if not stashId then
            return { ok = false, error = 'stash_not_configured' }
        end

        local ok, reason = inventory.openStash(source, stashId, payload.owner)
        return { ok = ok == true, error = reason }
    end, {
        request = {
            workplaceId = { type = 'string', required = true },
            stashId = { type = 'string', required = false },
            owner = { type = 'string', required = false },
        },
        response = {
            ok = { type = 'boolean', required = true },
            error = { type = 'string', required = false },
        },
    })
end

return StashesFeature

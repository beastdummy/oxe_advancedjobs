local ApplicationsFeature = {}

function ApplicationsFeature.setup(ctx)
    local callbacks = ctx.callbacks
    local state = ctx.state

    callbacks.registerValidated('workplace:applications:submit', function(source, payload)
        local workplace = ctx.getWorkplace(payload.workplaceId)
        if not workplace then
            return { ok = false, error = 'workplace_not_found' }
        end

        local key = ('applications:%s'):format(workplace.id)
        local bucket = state.getModule(key) or { items = {} }
        bucket.items[#bucket.items + 1] = {
            source = source,
            message = payload.message,
            submittedAt = os.time(),
        }
        state.registerModule(key, bucket)

        return { ok = true }
    end, {
        request = {
            workplaceId = { type = 'string', required = true },
            message = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
        },
    })
end

return ApplicationsFeature

local BoardFeature = {}

function BoardFeature.setup(ctx)
    local callbacks = ctx.callbacks
    local state = ctx.state

    callbacks.registerValidated('workplace:board:list', function(_source, payload)
        local workplace = ctx.getWorkplace(payload.workplaceId)
        if not workplace then
            return { ok = false, error = 'workplace_not_found', posts = {} }
        end

        local key = ('board:%s'):format(workplace.id)
        local bucket = state.getModule(key) or { posts = {} }

        return {
            ok = true,
            posts = bucket.posts,
        }
    end, {
        request = {
            workplaceId = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            posts = { type = 'table', required = false },
        },
    })
end

return BoardFeature

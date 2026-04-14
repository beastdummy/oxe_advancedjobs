local Bootstrap = assert(load(LoadResourceFile(GetCurrentResourceName(), 'server/bootstrap.lua'), '@@bootstrap.lua'))()
local resourceName = GetCurrentResourceName()

local config = Bootstrap.load('config/shared.lua')
local logger = Bootstrap.load('server/core/logger.lua')
local events = Bootstrap.load('server/core/events.lua')
local state = Bootstrap.load('server/core/state.lua')
local callbacks = Bootstrap.load('server/core/callbacks.lua')
local adapterContract = Bootstrap.load('server/contracts/adapter.lua')
local callbackContract = Bootstrap.load('server/contracts/callback.lua')
local adapterRegistry = Bootstrap.load('server/adapters/registry.lua')
local workplaceModule = Bootstrap.load('server/modules/workplace/module.lua')
local workplaceStore = Bootstrap.load('server/modules/workplace/store.lua')

logger.configure({
    debug = config.debug == true,
})

callbacks.configure({
    logger = logger,
    contract = callbackContract,
})

local function loadAdapter(adapterType, requiredMethods)
    local adapterName = config.adapters[adapterType] or 'noop'
    local path = ('server/adapters/%s/%s.lua'):format(adapterType, adapterName)
    local adapter = Bootstrap.load(path)
    local valid, reason = adapterContract.validate(('%s:%s'):format(adapterType, adapterName), adapter, requiredMethods)

    if not valid then
        error(reason)
    end

    adapterRegistry.register(adapterType, adapter)
    logger.info('bootstrap', ('adapter loaded: %s (%s)'):format(adapterType, adapterName))
    logger.debug('bootstrap', 'adapter requirements validated', {
        adapterType = adapterType,
        requiredMethods = requiredMethods,
    })
end

local function loadWorkplacesModule()
    workplaceModule.setup({
        resourceName = resourceName,
        bootstrap = Bootstrap,
        config = config,
        store = workplaceStore,
        logger = logger,
        events = events,
        state = state,
        callbacks = callbacks,
        adapters = adapterRegistry,
    })

    state.registerModule('workplace', {
        loadedAt = os.time(),
        kind = 'system',
    })
end

CreateThread(function()
    loadAdapter('framework', { 'getPlayer', 'hasGroup', 'notify' })
    loadAdapter('banking', { 'addMoney', 'removeMoney', 'getBalance' })
    loadAdapter('fuel', { 'getFuel', 'setFuel' })
    loadAdapter('phone', { 'sendMessage', 'sendMail' })
    loadAdapter('inventory', { 'addItem', 'removeItem', 'openStash' })
    loadAdapter('ui', { 'notify', 'progress' })
    loadAdapter('clothing', { 'openWardrobe' })
    loadAdapter('resourcefs', { 'readFile', 'writeFile' })
    if config.modules.workplaces then
        loadWorkplacesModule()
    end

    logger.info('bootstrap', 'oxe_advancedjobs backend initialized')
    logger.debug('bootstrap', 'debug mode enabled')
end)

AddEventHandler('playerDropped', function()
    state.removePlayer(source)
end)

exports('emitDomainEvent', function(eventName, payload)
    events.emit(eventName, payload)
end)

exports('registerServerCallback', function(name, handler)
    return callbacks.register(name, handler)
end)

exports('registerValidatedServerCallback', function(name, handler, options)
    return callbacks.registerValidated(name, handler, options)
end)

exports('awaitClientCallback', function(source, name, payload)
    return callbacks.awaitClient(source, name, payload)
end)

exports('getAdapter', function(adapterName)
    return adapterRegistry.get(adapterName)
end)

exports('notifyPlayer', function(source, payload)
    local ui = adapterRegistry.get('ui')
    if not ui then
        return false, 'ui adapter unavailable'
    end

    return ui.notify(source, payload)
end)

exports('progressPlayer', function(source, payload)
    local ui = adapterRegistry.get('ui')
    if not ui then
        return false, 'ui adapter unavailable'
    end

    return ui.progress(source, payload)
end)

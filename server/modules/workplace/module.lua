local WorkplaceModule = {}

local function loadFeatures(bootstrap)
    return {
        bossmenu = bootstrap.load('server/modules/workplace/features/bossmenu.lua'),
        stashes = bootstrap.load('server/modules/workplace/features/stashes.lua'),
        applications = bootstrap.load('server/modules/workplace/features/applications.lua'),
        board = bootstrap.load('server/modules/workplace/features/board.lua'),
        clothing = bootstrap.load('server/modules/workplace/features/clothing_illenium.lua'),
    }
end

function WorkplaceModule.setup(deps)
    local workplaces = deps.store.load(deps.resourceName)
    local features = loadFeatures(deps.bootstrap)
    local framework = deps.adapters.get('framework')
    local resourcefs = deps.adapters.get('resourcefs')
    local fileTargets = {
        qbx_jobs = { resource = 'qbx_core', path = 'shared/jobs.lua', writable = true },
        qbx_gangs = { resource = 'qbx_core', path = 'shared/gangs.lua', writable = true },
        qbx_vehicles = { resource = 'qbx_core', path = 'shared/vehicles.lua', writable = true },
        ox_stashes = { resource = 'ox_inventory', path = 'data/stashes.lua', writable = true },
        ox_items = { resource = 'ox_inventory', path = 'data/items.lua', writable = false },
        ox_crafting = { resource = 'ox_inventory', path = 'data/crafting.lua', writable = false },
        ox_evidence = { resource = 'ox_inventory', path = 'data/evidence.lua', writable = false },
        ox_weapons = { resource = 'ox_inventory', path = 'data/weapons.lua', writable = false },
    }
    local inventoryCapabilities = {
        items = {
            sizing = {
                enabled = true,
                fields = { 'width', 'height' },
                defaults = { width = 1, height = 1 },
            },
            stacking = {
                enabled = true,
                fields = { 'stack', 'stackSize' },
                behavior = {
                    default = 'unlimited',
                    stackFalse = 'no_stacking',
                    stackSize = 'limited_per_cell',
                },
            },
            rarity = {
                enabled = true,
                field = 'rarity',
                tiers = { 'common', 'uncommon', 'rare', 'epic', 'legendary' },
            },
            metadata = {
                enabled = true,
                modes = { 'keyvalue', 'json' },
            },
        },
        weapons = {
            sizing = {
                enabled = true,
                fields = { 'width', 'height' },
            },
            rarity = {
                enabled = true,
                field = 'rarity',
                tiers = { 'common', 'uncommon', 'rare', 'epic', 'legendary' },
            },
            components = {
                sizeModifier = {
                    enabled = true,
                    field = 'sizeModifier',
                    shape = '{width_change,height_change}',
                },
                fallbackByType = {
                    muzzle = { 1, 0 },
                    barrel = { 1, 0 },
                    sight = { 0, 1 },
                    magazine = { 0, 1 },
                    grip = { 0, 0 },
                    flashlight = { 0, 0 },
                    skin = { 0, 0 },
                },
            },
        },
        backpacks = {
            enabled = true,
            requires = {
                itemDefinition = 'data/items.lua',
                containerDefinition = 'modules/items/containers.lua',
                imageFolder = 'web/images',
            },
            containerFields = { 'slots', 'maxWeight', 'gridWidth', 'gridHeight' },
        },
        vehicles = {
            enabled = true,
            files = { 'data/vehicles.lua' },
            storageFields = { 'gridWidth', 'gridHeight', 'maxWeight' },
            slotFormula = 'gridWidth*gridHeight',
            priority = { 'model', 'class', 'default' },
        },
        convars = {
            enabled = true,
            keys = {
                'inventory:gridwidth',
                'inventory:gridheight',
                'inventory:slotratio',
                'inventory:searchable',
            },
        },
        searchable = {
            enabled = true,
            flag = 'inventory:searchable',
        },
    }
    local profile = deps.config.inventoryProfile or 'default'

    local function readTargetContent(targetKey)
        local target = fileTargets[targetKey]
        if not target then
            return nil
        end

        local ok, content = resourcefs.readFile(target.resource, target.path)
        if not ok then
            return nil
        end

        return content
    end

    local function hasPattern(content, pattern)
        return content and content:find(pattern) ~= nil
    end

    local function detectInventoryFeatures()
        local itemsContent = readTargetContent('ox_items')
        local weaponsContent = readTargetContent('ox_weapons')
        local vehiclesOk, vehiclesContent = resourcefs.readFile('ox_inventory', 'data/vehicles.lua')
        local containersOk, containersContent = resourcefs.readFile('ox_inventory', 'modules/items/containers.lua')
        local evidenceContent = readTargetContent('ox_evidence')

        if not vehiclesOk then
            vehiclesContent = nil
        end

        if not containersOk then
            containersContent = nil
        end

        return {
            itemsSizing = hasPattern(itemsContent, 'width%s*=') and hasPattern(itemsContent, 'height%s*='),
            stackSize = hasPattern(itemsContent, 'stackSize%s*='),
            rarity = hasPattern(itemsContent, 'rarity%s*=') or hasPattern(weaponsContent, 'rarity%s*='),
            weaponsSizing = hasPattern(weaponsContent, 'width%s*=') and hasPattern(weaponsContent, 'height%s*='),
            sizeModifier = hasPattern(weaponsContent, 'sizeModifier%s*='),
            backpacks = hasPattern(containersContent, 'setBackpackProperties%s*%('),
            vehiclesGrid = hasPattern(vehiclesContent, 'gridWidth%s*=') and hasPattern(vehiclesContent, 'gridHeight%s*='),
            evidence = evidenceContent ~= nil,
        }
    end

    local function applyProfileCapabilities()
        if profile == 'default' then
            inventoryCapabilities.items.sizing.enabled = false
            inventoryCapabilities.items.stacking.enabled = false
            inventoryCapabilities.items.rarity.enabled = false
            inventoryCapabilities.weapons.sizing.enabled = false
            inventoryCapabilities.weapons.rarity.enabled = false
            inventoryCapabilities.weapons.components.sizeModifier.enabled = false
            inventoryCapabilities.backpacks.enabled = false
            inventoryCapabilities.vehicles.enabled = false
            inventoryCapabilities.searchable.enabled = false
        end
    end

    local function mergeDetectedCapabilities(detected)
        inventoryCapabilities.items.sizing.enabled = inventoryCapabilities.items.sizing.enabled and detected.itemsSizing
        inventoryCapabilities.items.stacking.enabled = inventoryCapabilities.items.stacking.enabled and detected.stackSize
        inventoryCapabilities.items.rarity.enabled = inventoryCapabilities.items.rarity.enabled and detected.rarity
        inventoryCapabilities.weapons.sizing.enabled = inventoryCapabilities.weapons.sizing.enabled and detected.weaponsSizing
        inventoryCapabilities.weapons.rarity.enabled = inventoryCapabilities.weapons.rarity.enabled and detected.rarity
        inventoryCapabilities.weapons.components.sizeModifier.enabled = inventoryCapabilities.weapons.components.sizeModifier.enabled and detected.sizeModifier
        inventoryCapabilities.backpacks.enabled = inventoryCapabilities.backpacks.enabled and detected.backpacks
        inventoryCapabilities.vehicles.enabled = inventoryCapabilities.vehicles.enabled and detected.vehiclesGrid
        inventoryCapabilities.searchable.enabled = inventoryCapabilities.searchable.enabled and detected.evidence

        inventoryCapabilities.meta = {
            profile = profile,
            detected = detected,
        }
    end

    local function hasAdminAccess(source)
        local configured = deps.config.adminGroups or { admin = true }
        local normalized = {}

        for groupName, requirement in pairs(configured) do
            if requirement == true then
                normalized[groupName] = 0
            elseif type(requirement) == 'number' then
                normalized[groupName] = requirement
            end
        end

        return framework.hasGroup(source, normalized)
    end

    local function validateWorkplace(payload)
        if type(payload) ~= 'table' then
            return false, 'invalid_payload'
        end

        if type(payload.id) ~= 'string' or payload.id == '' then
            return false, 'invalid_workplace_id'
        end

        if type(payload.group) ~= 'string' or payload.group == '' then
            return false, 'invalid_workplace_group'
        end

        if payload.features ~= nil and type(payload.features) ~= 'table' then
            return false, 'invalid_workplace_features'
        end

        return true
    end

    local function getWorkplace(workplaceId)
        return workplaces[workplaceId]
    end

    local function saveWorkplaces()
        deps.store.save(deps.resourceName, workplaces)
    end

    local function getTarget(key)
        local target = fileTargets[key]
        if not target then
            return nil, 'invalid_target'
        end

        return target
    end

    local function listTargets()
        local result = {}

        for id, target in pairs(fileTargets) do
            result[#result + 1] = {
                id = id,
                resource = target.resource,
                path = target.path,
                writable = target.writable == true,
            }
        end

        table.sort(result, function(a, b)
            return a.id < b.id
        end)

        return result
    end

    local ctx = {
        state = deps.state,
        logger = deps.logger,
        events = deps.events,
        callbacks = deps.callbacks,
        adapters = deps.adapters,
        getWorkplace = getWorkplace,
    }

    applyProfileCapabilities()
    local detectedCapabilities = detectInventoryFeatures()
    mergeDetectedCapabilities(detectedCapabilities)
    deps.logger.debug('workplace', 'inventory capabilities resolved', {
        profile = profile,
        detected = detectedCapabilities,
    })

    deps.callbacks.registerValidated('workplace:admin:list', function(source)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        return {
            ok = true,
            workplaces = workplaces,
        }
    end, {
        response = {
            ok = { type = 'boolean', required = true },
            workplaces = { type = 'table', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:upsert', function(source, payload)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        local valid, reason = validateWorkplace(payload)
        if not valid then
            return { ok = false, error = reason }
        end

        workplaces[payload.id] = payload
        saveWorkplaces()

        return {
            ok = true,
            workplaceId = payload.id,
        }
    end, {
        request = {
            id = { type = 'string', required = true },
            group = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            workplaceId = { type = 'string', required = false },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:delete', function(source, payload)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        if not workplaces[payload.id] then
            return { ok = false, error = 'workplace_not_found' }
        end

        workplaces[payload.id] = nil
        saveWorkplaces()

        return { ok = true }
    end, {
        request = {
            id = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:reload', function(source)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        workplaces = deps.store.load(deps.resourceName)
        return { ok = true }
    end, {
        response = {
            ok = { type = 'boolean', required = true },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:file:read', function(source, payload)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        local target, targetError = getTarget(payload.target)
        if not target then
            return { ok = false, error = targetError }
        end

        local ok, content, reason = resourcefs.readFile(target.resource, target.path)
        if not ok then
            return { ok = false, error = reason }
        end

        return {
            ok = true,
            target = payload.target,
            content = content,
        }
    end, {
        request = {
            target = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            target = { type = 'string', required = false },
            content = { type = 'string', required = false },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:file:targets', function(source)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        return {
            ok = true,
            targets = listTargets(),
        }
    end, {
        response = {
            ok = { type = 'boolean', required = true },
            targets = { type = 'table', required = false },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:inventory:capabilities', function(source)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        return {
            ok = true,
            capabilities = inventoryCapabilities,
        }
    end, {
        response = {
            ok = { type = 'boolean', required = true },
            capabilities = { type = 'table', required = false },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:file:write', function(source, payload)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        local target, targetError = getTarget(payload.target)
        if not target then
            return { ok = false, error = targetError }
        end

        if not target.writable then
            return { ok = false, error = 'target_read_only' }
        end

        local readOk, previousContent = resourcefs.readFile(target.resource, target.path)
        if readOk then
            local backupPath = ('data/backups/%s_%s.bak.lua'):format(payload.target, os.time())
            resourcefs.writeFile(deps.resourceName, backupPath, previousContent)
        end

        local ok, reason = resourcefs.writeFile(target.resource, target.path, payload.content)
        return {
            ok = ok == true,
            error = reason,
        }
    end, {
        request = {
            target = { type = 'string', required = true },
            content = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            error = { type = 'string', required = false },
        },
    })

    deps.callbacks.registerValidated('workplace:admin:image:write', function(source, payload)
        if not hasAdminAccess(source) then
            return { ok = false, error = 'no_access' }
        end

        if not payload.fileName or payload.fileName:find('%.%.', 1, true) then
            return { ok = false, error = 'invalid_file_name' }
        end

        local path = ('web/images/%s'):format(payload.fileName)
        local ok, reason = resourcefs.writeFile('ox_inventory', path, payload.content)
        return {
            ok = ok == true,
            error = reason,
        }
    end, {
        request = {
            fileName = { type = 'string', required = true },
            content = { type = 'string', required = true },
        },
        response = {
            ok = { type = 'boolean', required = true },
            error = { type = 'string', required = false },
        },
    })

    for workplaceId, workplace in pairs(workplaces) do
        deps.logger.info('workplace', ('registered workplace: %s (%s)'):format(workplaceId, workplace.group or 'no_group'))
    end

    for featureName, featureEnabled in pairs({ bossmenu = true, stashes = true, applications = true, board = true, clothing = true }) do
        if featureEnabled and features[featureName] then
            features[featureName].setup(ctx)
            deps.logger.info('workplace', ('feature loaded: %s'):format(featureName))
        end
    end
end

return WorkplaceModule

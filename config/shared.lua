return {
    debug = true,
    inventoryProfile = 'gridstyle',
    adminGroups = {
        admin = true,
        owner = true,
        dev = true,
    },

    adapters = {
        framework = 'qbx_core',
        banking = 'qbx_core',
        fuel = 'noop',
        phone = 'noop',
        inventory = 'ox_inventory',
        ui = 'ox_lib',
        clothing = 'illenium',
        resourcefs = 'cfx',
    },

    modules = {
        workplaces = true,
    },
}

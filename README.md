# oxe_advancedjobs

Extremely modular backend foundation for unified job systems in FiveM.

## Current backend foundation

- `server/core`: shared primitives (`state`, `events`, `logger`, `callbacks`)
- `server/contracts`: contracts/validators for module compatibility
- `server/adapters`: external script compatibility layer (framework, banking, fuel, phone, inventory, ui, clothing)
- `server/modules/workplace`: shared systems for all workplaces
- `server/modules/workplace/store.lua`: runtime JSON persistence
- `config/shared.lua`: selects adapters and module toggles
- `data/workplaces.json`: runtime source of workplaces edited by dashboard
- `config.inventoryProfile`: `default` or `gridstyle` capabilities baseline

## Included real adapters

- `framework/qbx_core`
- `banking/qbx_core`
- `inventory/ox_inventory`
- `ui/ox_lib` (notify + progressbar bridge)
- `clothing/illenium` (wardrobe bridge)

## Design rules

1. Workplace features never call external scripts directly.
2. All integrations go through adapters.
3. Core stays framework-agnostic and reusable.
4. Workplaces are managed at runtime via dashboard + JSON.
5. Shared workplace features are configured, not duplicated.

## Callback pattern

- Server callback name format: `oxe_advancedjobs:server:<name>`
- Client callback name format: `oxe_advancedjobs:client:<name>`
- Register in modules with `deps.callbacks.register(name, handler)`
- Register validated callbacks with `deps.callbacks.registerValidated(name, handler, options)`
- Client can call server with export `triggerServerCallback(name, payload)`
- Validation contract lives in `server/contracts/callback.lua`

## Dashboard workplace callbacks

- `workplace:admin:list`
- `workplace:admin:upsert`
- `workplace:admin:delete`
- `workplace:admin:reload`
- `workplace:admin:file:targets`
- `workplace:admin:file:read` (qbx jobs + ox data files)
- `workplace:admin:file:write` (qbx jobs/gangs/vehicles + ox stashes)
- `workplace:admin:image:write` (writes under `ox_inventory/web/images`)
- `workplace:admin:inventory:capabilities` (UI dynamic schema for gridstyle features)

`workplace:admin:inventory:capabilities` merges:
- profile baseline (`config.inventoryProfile`)
- auto-detection from `ox_inventory` files

## External file targets

- writable: `qbx_core/shared/jobs.lua`
- writable: `qbx_core/shared/gangs.lua`
- writable: `qbx_core/shared/vehicles.lua`
- writable: `ox_inventory/data/stashes.lua`
- read-only: `ox_inventory/data/items.lua`
- read-only: `ox_inventory/data/crafting.lua`
- read-only: `ox_inventory/data/evidence.lua`
- read-only: `ox_inventory/data/weapons.lua`

-- Another resource's '@qb-core/shared/locations.lua' include loads this file: kora_core has `provide 'qb-core'`,
-- and FXServer resolves @name/file includes through provide. There it runs kora_lib's qb-core
-- forwarder (compat/qb-core/shared/locations.lua) instead of kora_core's own data, then stops.
if type(GetCurrentResourceName) == 'function' and GetCurrentResourceName() ~= 'kora_core' then
    local chunk = LoadResourceFile('kora_lib', 'compat/qb-core/shared/locations.lua')
    assert(chunk, '[qb-core] could not read kora_lib/compat/qb-core/shared/locations.lua -- is kora_lib present?')
    assert(load(chunk, '@@kora_lib/compat/qb-core/shared/locations.lua'))()
    return
end

KoraCoreSeed = KoraCoreSeed or {}

KoraCoreSeed.locations = {
    { key = 'spawn_legion',  label = 'Legion Square', x = 195.17, y = -933.77, z = 30.69, h = 144.0 },
    { key = 'spawn_pillbox', label = 'Pillbox Hill',  x = 307.7,  y = -595.5,  z = 43.28, h = 90.0 },
    { key = 'garage_legion', label = 'Legion Garage', x = 215.9,  y = -810.1,  z = 30.7,  h = 160.0 },
}

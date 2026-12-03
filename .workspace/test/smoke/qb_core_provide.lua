-- kora_core has `provide 'qb-core'`, and FXServer resolves another resource's '@qb-core/<path>'
-- include by reading <path> from kora_core. config.lua and shared/{main,items,jobs,gangs,vehicles,
-- weapons,locations}.lua must therefore run kora_lib's compat/qb-core/ forwarder when another
-- resource loads them, and kora_core's own data when kora_core does.
local h = dofile('.workspace/test/harness.lua')
local mocks = dofile('.workspace/test/mocks.lua')
mocks.install()

local function read(path)
    local handle = assert(io.open(path, 'rb'))
    local data = handle:read('a')
    handle:close()
    return data
end

local GUARDED = {
    ['config.lua'] = 'compat/qb-core/config.lua',
    ['shared/items.lua'] = 'compat/qb-core/shared/items.lua',
    ['shared/jobs.lua'] = 'compat/qb-core/shared/jobs.lua',
    ['shared/gangs.lua'] = 'compat/qb-core/shared/gangs.lua',
    ['shared/vehicles.lua'] = 'compat/qb-core/shared/vehicles.lua',
    ['shared/weapons.lua'] = 'compat/qb-core/shared/weapons.lua',
    ['shared/locations.lua'] = 'compat/qb-core/shared/locations.lua',
    ['shared/main.lua'] = 'compat/qb-core/shared/main.lua',
}

local function run(path, resourceName)
    local loaded = {}
    local env
    env = setmetatable({
        -- In FiveM a chunk loaded by the file runs in the resource's globals; mirror that here.
        load = function(chunk, name)
            return load(chunk, name, 't', env)
        end,
        GetCurrentResourceName = function()
            return resourceName
        end,
        LoadResourceFile = function(resource, file)
            loaded[#loaded + 1] = resource .. '/' .. file
            return 'FORWARDED_FROM = debug.getinfo(1, "S").source'
        end,
    }, { __index = _G })
    assert(load(read(path), '@@qb-core/' .. path, 't', env))()
    return env, loaded
end

h.test('loaded by another resource, each @qb-core/ file runs only the kora_lib forwarder', function()
    for path, target in pairs(GUARDED) do
        local env, loaded = run(path, 'some_legacy_resource')
        h.assertEqual(table.concat(loaded, ','), 'kora_lib/' .. target, path .. ' reads the forwarder')
        h.assertEqual(rawget(env, 'FORWARDED_FROM'), '@@kora_lib/' .. target, path .. ' runs it')
        h.assertTrue(rawget(env, 'KoraCoreSeed') == nil, path .. ' leaves no kora_core seed data')
        h.assertTrue(rawget(env, 'Config') == nil, path .. " leaves the resource's Config alone")
    end
end)

h.test('loaded by kora_core, the files define kora_core data and read nothing', function()
    for path in pairs(GUARDED) do
        if path ~= 'shared/main.lua' then
            local env, loaded = run(path, 'kora_core')
            h.assertEqual(#loaded, 0, path .. ' reads no forwarder')
            h.assertTrue(
                rawget(env, 'KoraCoreSeed') ~= nil or rawget(env, 'Config') ~= nil,
                path .. ' defines its data'
            )
        end
    end
end)

h.test('the manifest provides qb-core and sends shared/main.lua to clients', function()
    local manifest = read('fxmanifest.lua')
    h.assertTrue(manifest:find("\nprovide 'qb-core'\n", 1, true) ~= nil, 'provide qb-core')
    h.assertTrue(manifest:find("'shared/main.lua'", 1, true) ~= nil, 'shared/main.lua listed')
    for path in pairs(GUARDED) do
        if path ~= 'shared/main.lua' then
            h.assertTrue(
                manifest:find("'" .. path .. "'", 1, true) ~= nil,
                path .. ' is a shared_script (sent to clients)'
            )
        end
    end
end)

h.report('qb-core provide')

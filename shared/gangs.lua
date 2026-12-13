-- Another resource's '@qb-core/shared/gangs.lua' include loads this file: kora_core has `provide 'qb-core'`,
-- and FXServer resolves @name/file includes through provide. There it runs kora_lib's qb-core
-- forwarder (compat/qb-core/shared/gangs.lua) instead of kora_core's own data, then stops.
if type(GetCurrentResourceName) == 'function' and GetCurrentResourceName() ~= 'kora_core' then
    local chunk = LoadResourceFile('kora_lib', 'compat/qb-core/shared/gangs.lua')
    assert(chunk, '[qb-core] could not read kora_lib/compat/qb-core/shared/gangs.lua -- is kora_lib present?')
    assert(load(chunk, '@@kora_lib/compat/qb-core/shared/gangs.lua'))()
    return
end

KoraCoreSeed = KoraCoreSeed or {}

KoraCoreSeed.gangs = {
    { name = 'none', label = 'No Gang', grades = { { name = 'None' } } },
    {
        name = 'ballas',
        label = 'Ballas',
        grades = { { name = 'Associate' }, { name = 'Soldier' }, { name = 'Boss', isboss = true } },
    },
    {
        name = 'vagos',
        label = 'Vagos',
        grades = { { name = 'Associate' }, { name = 'Soldier' }, { name = 'Boss', isboss = true } },
    },

    {
        name = 'cartel',
        label = 'Cartel',
        grades = {
            ['0'] = { name = 'Recruit' },
            ['1'] = { name = 'Enforcer' },
            ['2'] = { name = 'Shot Caller' },
            ['3'] = { name = 'Boss', isboss = true },
        },
    },
    {
        name = 'families',
        label = 'Families',
        grades = {
            ['0'] = { name = 'Recruit' },
            ['1'] = { name = 'Enforcer' },
            ['2'] = { name = 'Shot Caller' },
            ['3'] = { name = 'Boss', isboss = true },
        },
    },
    {
        name = 'lostmc',
        label = 'The Lost MC',
        grades = {
            ['0'] = { name = 'Recruit' },
            ['1'] = { name = 'Enforcer' },
            ['2'] = { name = 'Shot Caller' },
            ['3'] = { name = 'Boss', isboss = true },
        },
    },
    {
        name = 'triads',
        label = 'Triads',
        grades = {
            ['0'] = { name = 'Recruit' },
            ['1'] = { name = 'Enforcer' },
            ['2'] = { name = 'Shot Caller' },
            ['3'] = { name = 'Boss', isboss = true },
        },
    },
}

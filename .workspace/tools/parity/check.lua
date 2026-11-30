-- Static, name-level parity check: does Kora define every QBCore / Qbox name a script could call?
--   lua5.4 .workspace/tools/parity/check.lua [--bridge <kora_bridge dir>] [--markdown] [--strict]
-- Run from the kora_core root. Upstream name lists are pinned in .workspace/tools/parity/fixtures (regenerate with extract.lua).
-- This proves a name EXISTS in Kora's source, not that it behaves like upstream: behaviour parity needs a real
-- QB / Qbox script run on a server. Matching is alias-agnostic (`<anything>.Name(` / `<anything>.Name =`), so a
-- same-named field on an unrelated table can hide a gap; treat "present" as "worth testing", never as "verified".
local scriptDir = (debug.getinfo(1, 'S').source:match('^@(.*/)') or './')
local options = { bridge = nil, markdown = false, strict = false }
do
    local i = 1
    while arg[i] do
        if arg[i] == '--bridge' then
            options.bridge = arg[i + 1]
            i = i + 1
        elseif arg[i] == '--markdown' then
            options.markdown = true
        elseif arg[i] == '--strict' then
            options.strict = true
        else
            error('unknown argument ' .. arg[i])
        end
        i = i + 1
    end
end

local function readFiles(dir)
    local parts = {}
    local p = io.popen(('find %q -name "*.lua" -not -path "*/test/*" 2>/dev/null | sort'):format(dir))
    for path in p:lines() do
        local f = io.open(path, 'r')
        if f then
            parts[#parts + 1] = f:read('a')
            f:close()
        end
    end
    p:close()
    return table.concat(parts, '\n')
end

local function defines(source, name)
    local escaped = name:gsub('%p', '%%%0')
    return source:find('function%s+[%w_%.:]-[%.:]' .. escaped .. '%s*%(') ~= nil
        or source:find('[%w_%.]-%.' .. escaped .. '%s*=[^=]') ~= nil
        or source:find('%[%s*[\'"]' .. escaped .. '[\'"]%s*%]%s*=[^=]') ~= nil
end

local function provides(source, resource, name)
    local escaped = name:gsub('%p', '%%%0')
    return source:find("provideExport%(%s*['\"]" .. resource .. "['\"]%s*,%s*['\"]" .. escaped .. "['\"]") ~= nil
end

local function hasLiteral(source, name)
    return source:find("'" .. name .. "'", 1, true) ~= nil or source:find('"' .. name .. '"', 1, true) ~= nil
end

local core = {
    server = readFiles('compat/server'),
    client = readFiles('compat/client'),
    shared = readFiles('compat/shared'),
}
-- Native modules own some of the QBCore surface the compat layer re-exports.
core.all = core.server .. '\n' .. core.client .. '\n' .. core.shared .. '\n' .. readFiles('modules') .. '\n' .. readFiles('shared')

local qb = dofile(scriptDir .. 'fixtures/qb-core.lua')
local qbx = dofile(scriptDir .. 'fixtures/qbx_core.lua')
local bridge = options.bridge and readFiles(options.bridge .. '/qbx_core') or nil
local bridgeServer = options.bridge and readFiles(options.bridge .. '/qbx_core/server') or nil
local bridgeClient = options.bridge and readFiles(options.bridge .. '/qbx_core/client') or nil

-- Names exported in a loop (`for _, name in ipairs({ ... }) do exports(name, stub) end`) are unsupported stubs that
-- only log and return false. They exist, so scripts do not crash, but they do nothing: reported separately.
local stubs = {}
local function stubNames(source)
    for list in source:gmatch('for%s+_,%s*name%s+in%s+ipairs%(%{(.-)%}%)%s+do%s+exports%(name') do
        for name in list:gmatch("'([%w_]+)'") do stubs[name] = true end
    end
end

local function bridgeExports(source, name)
    return source:find("exports%(%s*['\"]" .. name .. "['\"]") ~= nil
end
if bridgeServer then stubNames(bridgeServer) end

local checks = {
    qb = {
        ['Functions (server)'] = function(n) return defines(core.server .. core.shared, n) end,
        ['Functions (client)'] = function(n) return defines(core.client .. core.shared, n) end,
        ['Player (server)'] = function(n) return defines(core.server .. core.shared, n) end,
        ['Player object methods'] = function(n) return defines(core.server .. core.shared, n) end,
        ['Commands'] = function(n) return defines(core.server .. core.shared, n) end,
        ['Exports (server)'] = function(n)
            return provides(core.server, 'qb-core', n) or defines(core.server .. core.shared, n)
        end,
        ['Events (QBCore:*)'] = function(n) return hasLiteral(core.all, n) end,
    },
    qbx = {
        ['Exports (server)'] = function(n)
            return provides(core.server, 'qbx_core', n) or (bridgeServer ~= nil and bridgeExports(bridgeServer, n))
                or stubs[n] == true
        end,
        ['Exports (client)'] = function(n)
            return bridgeClient ~= nil and bridgeExports(bridgeClient, n)
        end,
        ['Events (qbx_core:*)'] = function(n) return bridge ~= nil and hasLiteral(bridge, n) end,
    },
}

local totalMissing = 0
local out = {}
local function emit(line) out[#out + 1] = line end

local function run(title, fixture, group)
    emit(options.markdown and ('## %s %s (`%s`)'):format(title, fixture.version, fixture.commit:sub(1, 7)) or ('== %s %s (%s)'):format(title, fixture.version, fixture.commit:sub(1, 7)))
    if options.markdown then
        emit('')
        emit('| Surface | Upstream names | Found in Kora | Missing |')
        emit('|---|---|---|---|')
    end
    local missingBySection = {}
    for _, section in ipairs(fixture.sections) do
        local check = group[section.name]
        local missing = {}
        for _, name in ipairs(section.names) do
            if not check(name) then missing[#missing + 1] = name end
        end
        totalMissing = totalMissing + #missing
        local found = #section.names - #missing
        local stubbed = {}
        for _, name in ipairs(section.names) do
            if stubs[name] and group == checks.qbx then stubbed[#stubbed + 1] = name end
        end
        if options.markdown then
            emit(('| %s | %d | %d | %d |'):format(section.name, #section.names, found, #missing))
        else
            emit(('%-26s upstream %3d  found %3d  missing %3d'):format(section.name, #section.names, found, #missing))
        end
        if #stubbed > 0 and section.name == 'Exports (server)' then
            missingBySection[#missingBySection + 1] = { 'stub', stubbed }
        end
        if #missing > 0 then missingBySection[#missingBySection + 1] = { section.name, missing } end
    end
    for _, entry in ipairs(missingBySection) do
        local label = entry[1] == 'stub' and 'Exported but unsupported (return false)' or ('Missing, ' .. entry[1])
        if options.markdown then
            emit('')
            emit(('**%s:** `%s`'):format(label, table.concat(entry[2], '`, `')))
        else
            emit(('  %s: %s'):format(label, table.concat(entry[2], ', ')))
        end
    end
    emit('')
end

run('qb-core', qb, checks.qb)
if bridge then
    run('qbx_core', qbx, checks.qbx)
else
    emit('qbx_core skipped (pass --bridge <kora_bridge dir> to check it)')
end

print(table.concat(out, '\n'))
if options.strict and totalMissing > 0 then os.exit(1) end

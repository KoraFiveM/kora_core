-- Regenerates a pinned upstream name list. Run only on a reviewed upstream version bump:
--   lua5.4 .workspace/tools/parity/extract.lua qb  <qb-core checkout>  <tag> <commit> > .workspace/tools/parity/fixtures/qb-core.lua
--   lua5.4 .workspace/tools/parity/extract.lua qbx <qbx_core checkout> <tag> <commit> > .workspace/tools/parity/fixtures/qbx_core.lua
-- Regex extraction over upstream source: it records NAMES only and never copies upstream code.
local kind, root, tag, commit = arg[1], arg[2], arg[3] or '?', arg[4] or '?'
assert((kind == 'qb' or kind == 'qbx') and root, 'usage: extract.lua qb|qbx <dir> <tag> <commit>')

local function read(path)
    local f = io.open(root .. '/' .. path, 'r')
    if not f then return '' end
    local s = f:read('a')
    f:close()
    return s
end

local function listFiles(dir)
    local out = {}
    local p = io.popen(('cd %q && find %q -name "*.lua" 2>/dev/null | sort'):format(root, dir))
    for line in p:lines() do out[#out + 1] = line end
    p:close()
    return out
end

local function readAll(dirs)
    local parts = {}
    for _, dir in ipairs(dirs) do
        for _, path in ipairs(listFiles(dir)) do parts[#parts + 1] = read(path) end
    end
    return table.concat(parts, '\n')
end

local function collect(source, patterns)
    local set, list = {}, {}
    for _, pattern in ipairs(patterns) do
        for name in source:gmatch(pattern) do
            if not set[name] and name ~= 'new' then
                set[name] = true
                list[#list + 1] = name
            end
        end
    end
    table.sort(list)
    return list
end

local sections = {}
if kind == 'qb' then
    local server = readAll({ 'server' }) .. '\n' .. read('shared/functions.lua')
    local client = read('client/functions.lua') .. '\n' .. read('shared/functions.lua')
    local fn = { 'function%s+QBCore%.Functions%.([%w_]+)', 'QBCore%.Functions%.([%w_]+)%s*=' }
    sections = {
        { 'Functions (server)', collect(server, fn) },
        { 'Functions (client)', collect(client, fn) },
        { 'Player (server)', collect(read('server/player.lua'), { 'function%s+QBCore%.Player%.([%w_]+)', 'QBCore%.Player%.([%w_]+)%s*=' }) },
        { 'Player object methods', collect(read('server/player.lua'), { 'function%s+Player[:.]([%w_]+)', 'self%.Functions%.([%w_]+)%s*=' }) },
        { 'Commands', collect(server, { 'function%s+QBCore%.Commands%.([%w_]+)', 'QBCore%.Commands%.([%w_]+)%s*=' }) },
        { 'Exports (server)', collect(server, { "exports%('([%w_]+)'" }) },
        { 'Events (QBCore:*)', collect(readAll({ 'server', 'client', 'shared' }), { "'(QBCore:[%w_:]+)'" }) },
    }
else
    sections = {
        { 'Exports (server)', collect(readAll({ 'server', 'modules' }), { "exports%('([%w_]+)'", 'exports%("([%w_]+)"' }) },
        { 'Exports (client)', collect(readAll({ 'client' }), { "exports%('([%w_]+)'", 'exports%("([%w_]+)"' }) },
        { 'Events (qbx_core:*)', collect(readAll({ 'server', 'client', 'modules' }), { "'(qbx_core:[%w_:]+)'" }) },
    }
end

print(('-- Pinned upstream name list (names only). Source: %s %s @ %s'):format(kind == 'qb' and 'qbcore-framework/qb-core' or 'Qbox-project/qbx_core', tag, commit))
print('return {')
print(("    upstream = '%s', version = '%s', commit = '%s',"):format(kind == 'qb' and 'qbcore-framework/qb-core' or 'Qbox-project/qbx_core', tag, commit))
print('    sections = {')
for _, section in ipairs(sections) do
    print(("        { name = %q, names = {"):format(section[1]))
    for _, name in ipairs(section[2]) do print(('            %q,'):format(name)) end
    print('        } },')
end
print('    },')
print('}')

-- The static parity checker must keep finding every pinned QBCore function, player method, command and export.
-- (Events and the Qbox surface are reported, not asserted: see docs/api/parity.md in kora_docs_next.)
local h = dofile('.workspace/test/harness.lua')

local p = assert(io.popen('lua5.4 .workspace/tools/parity/check.lua 2>&1'))
local report = p:read('a')
p:close()

h.test('the checker runs against the pinned qb-core fixture', function()
    h.assertTrue(report:find('== qb-core v', 1, true) ~= nil, report)
end)

for _, section in ipairs({
    'Functions (server)', 'Functions (client)', 'Player (server)', 'Player object methods', 'Commands', 'Exports (server)',
}) do
    h.test(('every upstream %s name is defined in kora_core/compat'):format(section), function()
        local line = report:match(section:gsub('%p', '%%%0') .. '[^\n]*')
        h.assertTrue(line ~= nil, 'section missing from the report')
        h.assertTrue(line:find('missing   0', 1, true) ~= nil, line)
    end)
end

h.report('parity_tool')

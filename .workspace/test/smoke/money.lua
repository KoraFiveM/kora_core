local h = dofile('.workspace/test/harness.lua')
local mocks = dofile('.workspace/test/mocks.lua'); local handle = mocks.install()
dofile('config.lua')
dofile('shared/items.lua'); dofile('shared/jobs.lua'); dofile('shared/gangs.lua')
dofile('shared/vehicles.lua'); dofile('shared/weapons.lua'); dofile('shared/locations.lua')
dofile('modules/util/shared.lua')
dofile('modules/registry/shared.lua'); dofile('modules/registry/server.lua')
dofile('modules/player/shared.lua')
dofile('modules/replication/server.lua'); dofile('modules/persistence/server.lua')
dofile('modules/player/server.lua'); dofile('modules/money/server.lua')

local data = CoreInternal.player.freshData('CID1', 'license:abc', 1, { firstname='A', lastname='B' })
Core.player.login(1, 'CID1', data)

h.test('addMoney increases balance', function()
    local before = Core.money.getMoney(1, 'cash')
    h.assertTrue(Core.money.addMoney(1, 'cash', 250))
    h.assertEqual(Core.money.getMoney(1, 'cash'), before + 250)
end)
h.test('removeMoney rejects when insufficient (cash floor 0)', function()
    Core.money.setMoney(1, 'cash', 100)
    local ok, err = Core.money.removeMoney(1, 'cash', 500)
    h.assertFalse(ok); h.assertTrue(err ~= nil)
    h.assertEqual(Core.money.getMoney(1, 'cash'), 100, 'balance unchanged on rejection')
end)
h.test('bank refuses an overdraft by default', function()
    Core.money.setMoney(1, 'bank', 50)
    local ok, err = Core.money.removeMoney(1, 'bank', 100)
    h.assertFalse(ok, 'bank refuses to go negative')
    h.assertEqual(err, 'insufficient funds')
    h.assertEqual(Core.money.getMoney(1, 'bank'), 50, 'balance unchanged on rejection')
end)
h.test('bank may go negative to the minus limit when allowNegative.bank is set', function()
    local previous = Config.money.allowNegative
    Config.money.allowNegative = { bank = true }
    Core.money.setMoney(1, 'bank', 0)
    local ok = Core.money.removeMoney(1, 'bank', 100)
    Config.money.allowNegative = previous
    h.assertTrue(ok, 'bank allows negative')
    h.assertEqual(Core.money.getMoney(1, 'bank'), -100)
end)
h.test('invalid account rejected', function()
    local ok, err = Core.money.addMoney(1, 'doubloons', 5)
    h.assertFalse(ok); h.assertTrue(err ~= nil)
end)
h.test('negative amount rejected', function()
    local ok = Core.money.addMoney(1, 'cash', -5)
    h.assertFalse(ok)
end)
h.test('addMoney fires hud:client:OnMoneyChange(account, amount, isRemove=false)', function()
    Core.money.addMoney(1, 'cash', 50, 'test')
    local evt = handle.lastClient('hud:client:OnMoneyChange')
    h.assertTrue(evt ~= nil, 'hud:client:OnMoneyChange should have fired')
    h.assertEqual(evt.args[1], 'cash')
    h.assertEqual(evt.args[2], 50)
    h.assertEqual(evt.args[3], false, 'isRemove should be false on an add')
end)
h.test('removeMoney fires hud:client:OnMoneyChange(account, amount, isRemove=true)', function()
    Core.money.setMoney(1, 'cash', 100)
    Core.money.removeMoney(1, 'cash', 40, 'test')
    local evt = handle.lastClient('hud:client:OnMoneyChange')
    h.assertTrue(evt ~= nil, 'hud:client:OnMoneyChange should have fired')
    h.assertEqual(evt.args[1], 'cash')
    h.assertEqual(evt.args[2], 40)
    h.assertEqual(evt.args[3], true, 'isRemove should be true on a remove')
end)
h.test('qb-phone:client:RemoveBankMoney fires only on a bank removal', function()
    Core.money.setMoney(1, 'bank', 500)

    local function countSince(before)
        local n = 0
        for i = before + 1, #handle.clientEvents do
            if handle.clientEvents[i].name == 'qb-phone:client:RemoveBankMoney' then n = n + 1 end
        end
        return n
    end

    local before = #handle.clientEvents
    Core.money.removeMoney(1, 'cash', 10, 'test')
    h.assertEqual(countSince(before), 0, 'cash removal must not fire it')

    before = #handle.clientEvents
    Core.money.addMoney(1, 'bank', 10, 'test')
    h.assertEqual(countSince(before), 0, 'bank addition must not fire it')

    before = #handle.clientEvents
    Core.money.removeMoney(1, 'bank', 25, 'test')
    h.assertEqual(countSince(before), 1, 'bank removal should fire qb-phone:client:RemoveBankMoney exactly once')
    local evt = handle.lastClient('qb-phone:client:RemoveBankMoney')
    h.assertTrue(evt ~= nil, 'bank removal should fire qb-phone:client:RemoveBankMoney')
    h.assertEqual(evt.target, 1)
    h.assertEqual(evt.args[1], 25)
end)
h.report('money')

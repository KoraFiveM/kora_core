local RI = CoreInternal.registry

RI.create('items', 'name')
RI.create('vehicles', 'model')
RI.create('jobs', 'name')
RI.create('gangs', 'name')
RI.create('weapons', 'name')
RI.create('locations', 'key')

RegisterNetEvent('kora_core:registry:snapshotAll', function(all)
    for name, payload in pairs(all) do
        if RI.registries[name] then
            RI.reseed(name, payload.records, payload.epoch)
        end
    end
    TriggerEvent('kora_core:registry:synced')
end)

RegisterNetEvent('kora_core:registry:delta', function(name, action, key, record, epoch)
    local r = RI.registries[name]
    if not r then
        return
    end
    if epoch and epoch ~= r.epoch and action ~= 'remove' then
        TriggerServerEvent('kora_core:registry:requestSnapshot')
        return
    end
    local previous = Core.registry.getShared(name, key)
    if action == 'remove' then
        RI.remove(name, key)
    else
        RI.apply(name, key, record)
    end
    RI.dispatch(name, action, key, record, previous)
end)

function Core.registry.onSharedChange(name, handler)
    local r = RI.registries[name]
    if not r then
        return nil, 'no such registry'
    end
    local subId = r.nextSubId
    r.nextSubId = r.nextSubId + 1
    r.subscribers[subId] = { resource = GetInvokingResource() or GetCurrentResourceName(), handler = handler }
    return subId
end

function Core.registry.offSharedChange(name, subId)
    local r = RI.registries[name]
    if r then
        r.subscribers[subId] = nil
    end
end

function Core.registry.registerShared(name, key)
    Kora.logging.warn(
        'registry.client_register_refused',
        'Client-side registerShared refused; register on the server',
        { name = tostring(name), key = tostring(key) }
    )
    return false, 'client-side registration is not supported'
end

CreateThread(function()
    Wait(0)
    TriggerServerEvent('kora_core:registry:requestSnapshot')
end)

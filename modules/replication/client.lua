local mirror = nil
local expectedSeq = 0
local stats = { seq = 0, resyncs = 0, opsApplied = 0, lastDeltaAt = 0 }

local subscribers = {}
local nextSubId = 1

local isCallable = Kora.util.isCallable

local function pathGet(t, path)
    local node = t
    for i = 1, #path do
        if type(node) ~= 'table' then
            return nil
        end
        node = node[path[i]]
    end
    return node
end

local function pathSet(t, path, value)
    local node = t
    for i = 1, #path - 1 do
        local k = path[i]
        if type(node[k]) ~= 'table' then
            node[k] = {}
        end
        node = node[k]
    end
    node[path[#path]] = value
end

local function pathMatchesPrefix(path, prefix)
    if #prefix > #path then
        return false
    end
    for i = 1, #prefix do
        if path[i] ~= prefix[i] then
            return false
        end
    end
    return true
end

local function dispatch(path, value)
    for _, sub in pairs(subscribers) do
        if pathMatchesPrefix(path, sub.prefix) then
            local ok, err = pcall(sub.handler, path, value)
            if not ok then
                Kora.logging.warn(
                    'replication.on_change_errored',
                    'Replication onChange handler errored',
                    { error = tostring(err) }
                )
            end
        end
    end
end

local REFIRE_TOKEN = 'kora_core:rep:refire'
local pendingLegacy = nil

local function announceLegacyPlayerData(data, inventoryOnly)
    if not Config.compat.fireLegacyPlayerDataEvent then
        pendingLegacy = nil
        return
    end

    local interval = tonumber(Config.compat.inventoryPlayerDataEventInterval) or 0
    if inventoryOnly and interval > 0 then
        if pendingLegacy then
            return
        end
        local token = {}
        pendingLegacy = token
        SetTimeout(interval, function()
            if pendingLegacy ~= token then
                return
            end
            Core.replication.reannounceFull()
        end)
        return
    end

    pendingLegacy = nil
    local ok, err = pcall(TriggerEvent, 'QBCore:Player:SetPlayerData', data, REFIRE_TOKEN)
    if not ok then
        error(err, 0)
    end
end

local function publishLegacyPlayerData(legacyData)
    if not QBCore then
        return legacyData
    end
    local current = QBCore.PlayerData
    if type(current) ~= 'table' or current == legacyData then
        QBCore.PlayerData = legacyData
        return legacyData
    end
    for key in pairs(current) do
        if legacyData[key] == nil then
            current[key] = nil
        end
    end
    for key, value in pairs(legacyData) do
        current[key] = value
    end
    return current
end

local function fireLegacy(changedRoots, inventoryOnly)
    local legacyData =
        publishLegacyPlayerData(Core.compat.toLegacyPlayerData and Core.compat.toLegacyPlayerData(mirror) or mirror)

    announceLegacyPlayerData(legacyData, inventoryOnly)
    if changedRoots.job and (Config.compat.jobUpdateEventSource ~= 'server') then
        TriggerEvent('QBCore:Client:OnJobUpdate', legacyData.job)
    end
    if changedRoots.gang and (Config.compat.jobUpdateEventSource ~= 'server') then
        TriggerEvent('QBCore:Client:OnGangUpdate', legacyData.gang)
    end

    if changedRoots.job and (Config.compat.jobUpdateEventSource ~= 'server') then
        TriggerEvent('QBCore:Client:OnPlayerUpdated', 'job', legacyData.job, REFIRE_TOKEN)
    end
    if changedRoots.gang and (Config.compat.jobUpdateEventSource ~= 'server') then
        TriggerEvent('QBCore:Client:OnPlayerUpdated', 'gang', legacyData.gang, REFIRE_TOKEN)
    end
end

---Re-fire the full-blob legacy event from the mirror's CURRENT data, without touching the
---mirror. Callers must use this instead of a raw TriggerEvent('QBCore:Player:SetPlayerData'):
---without REFIRE_TOKEN the foreign-write acceptor below would merge the legacy-shaped
---(zero-based) payload into the one-based mirror.
---@return boolean  -- false if there is no mirror yet (nothing to announce)
function Core.replication.reannounceFull()
    pendingLegacy = nil
    if not mirror then
        return false
    end
    local legacyData =
        publishLegacyPlayerData(Core.compat.toLegacyPlayerData and Core.compat.toLegacyPlayerData(mirror) or mirror)
    announceLegacyPlayerData(legacyData)
    return true
end

RegisterNetEvent('kora_core:rep:snapshot', function(seq, data)
    mirror = data
    expectedSeq = seq
    stats.seq = seq
    TriggerEvent('kora_core:client:playerLoaded', mirror)
    fireLegacy({ job = true, gang = true })
end)

RegisterNetEvent('kora_core:rep:delta', function(seq, ops)
    if not mirror then
        TriggerServerEvent('kora_core:rep:resync')
        return
    end
    if seq ~= expectedSeq + 1 then
        stats.resyncs = stats.resyncs + 1
        TriggerServerEvent('kora_core:rep:resync')
        return
    end
    expectedSeq = seq
    stats.seq = seq
    stats.lastDeltaAt = GetGameTimer()

    local changedRoots = {}
    local inventoryOnly = #ops > 0
    for _, op in ipairs(ops) do
        if op.d then
            pathSet(mirror, op.p, nil)
        else
            pathSet(mirror, op.p, op.v)
        end
        changedRoots[op.p[1]] = true
        if op.p[1] ~= 'items' then
            inventoryOnly = false
        end
        stats.opsApplied = stats.opsApplied + 1
        dispatch(op.p, op.v)
    end
    fireLegacy(changedRoots, inventoryOnly)
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(data, token)
    if token == REFIRE_TOKEN then
        return
    end
    local writer = GetInvokingResource and GetInvokingResource() or nil
    if writer == GetCurrentResourceName() then
        return
    end
    if data == mirror or type(data) ~= 'table' then
        return
    end
    pendingLegacy = nil

    Kora.logging.warn(
        'replication.legacy_playerdata_write',
        'PlayerData was written directly via the legacy event; it bypassed the '
            .. 'delta stream and will be overwritten on the next server snapshot',
        { writer = writer or 'unknown' }
    )

    if not mirror then
        mirror = data
    else
        for k in pairs(mirror) do
            mirror[k] = nil
        end
        for k, v in pairs(data) do
            mirror[k] = v
        end
    end
end)

---Read the local mirror (a live reference with no path, or a value by path).
---@param path (string|integer)[]|nil
---@return any
function Core.replication.getData(path)
    if not mirror then
        return nil
    end
    if not path then
        return mirror
    end
    return pathGet(mirror, path)
end

---@param pathPrefix (string|integer)[]
---@param handler fun(path:table, value:any)
---@return integer|nil, string|nil
function Core.replication.onChange(pathPrefix, handler)
    if not isCallable(handler) then
        return nil, 'handler must be callable'
    end
    local id = nextSubId
    nextSubId = nextSubId + 1
    subscribers[id] = {
        resource = GetInvokingResource() or GetCurrentResourceName(),
        prefix = type(pathPrefix) == 'table' and pathPrefix or { pathPrefix },
        handler = handler,
    }
    return id
end

---@param id integer
function Core.replication.offChange(id)
    subscribers[id] = nil
end

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    pendingLegacy = nil
    if mirror then
        for key in pairs(mirror) do
            mirror[key] = nil
        end
    end
    mirror = nil
    expectedSeq = 0
    stats.seq = 0
    if QBCore and type(QBCore.PlayerData) == 'table' then
        for key in pairs(QBCore.PlayerData) do
            QBCore.PlayerData[key] = nil
        end
    end
    -- Native counterpart to kora_core:client:playerLoaded, raised once the mirror is cleared.
    TriggerEvent('kora_core:client:playerLoggedOut')
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        return
    end
    for id, subscriber in pairs(subscribers) do
        if subscriber.resource == resource then
            subscribers[id] = nil
        end
    end
end)

function Core.replication.requestResync()
    TriggerServerEvent('kora_core:rep:resync')
end

---@return table
function Core.replication.getStats()
    return { seq = stats.seq, resyncs = stats.resyncs, opsApplied = stats.opsApplied, lastDeltaAt = stats.lastDeltaAt }
end

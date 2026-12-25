-- The garages on the map, parking, and the page. The server decides everything; the client only asks.
local GENERIC = { ok = false, err = 'err_generic' }
local isOpen, opening, parking = false, false, false
local zones, blips = {}, {}

local function notify(key, kind, ...) exports['rsg-core']:Notify({ description = L(key, ...), type = kind, icon = 'car' }) end
local function pos3(v) return vector3(v.x, v.y, v.z) end
local function useTarget() return Config.UseTarget and GetResourceState('rsg-target') == 'started' end

local function request(name, ...)
    local res = Callback.await(name, ...)
    if not res or not res.ok then
        notify(res and res.err or 'err_generic', 'error', table.unpack(res and res.args or {}))
        return nil
    end
    return res
end

---------------------------------------------------------------- the page
local function closePage()
    if not isOpen then return end
    isOpen = false
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- view: 'garage' or 'impound'
local function openPage(view)
    if isOpen or opening or IsPauseMenuActive() or IsNuiFocused() or IsEntityDead(PlayerPedId()) then return end
    opening = true
    local data = request(view)
    opening = false
    if not data or isOpen or IsNuiFocused() then return end
    isOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    SendNUIMessage({ action = 'open', labels = LocaleTable(), view = view, data = data })
    CreateThread(function()
        while isOpen do
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true) -- push to talk
            if IsEntityDead(PlayerPedId()) then closePage() end
            Wait(0)
        end
    end)
end

RegisterNUICallback('close', function(_, cb) closePage() cb({ ok = true }) end)
for _, name in ipairs({ 'garage', 'impound', 'take', 'release', 'recover' }) do
    RegisterNUICallback(name, function(data, cb)
        if not isOpen or type(data) ~= 'table' then return cb(GENERIC) end
        local res = Callback.await(name, data.plate) or GENERIC
        cb(res)
        if res.ok and res.close then closePage() end
    end)
end

---------------------------------------------------------------- map and target
local places = {} -- every garage and the impound lot: { view, point, bays }
for _, g in pairs(Config.Garages) do places[#places + 1] = { view = 'garage', label = g.label, point = g.point, bays = g.bays } end
places[#places + 1] = { view = 'impound', label = Config.Impound.label, point = Config.Impound.point, bays = {} }

local function drawBlips()
    if not Config.Blips then return end
    for _, p in ipairs(places) do
        local look, b = Config.Blip[p.view], AddBlipForCoord(p.point.x, p.point.y, p.point.z)
        SetBlipSprite(b, look.sprite)
        SetBlipColour(b, look.colour)
        SetBlipScale(b, look.scale)
        SetBlipAsShortRange(b, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(L('blip_' .. p.view))
        EndTextCommandSetBlipName(b)
        blips[#blips + 1] = b
    end
end

local function removeZones()
    if GetResourceState('rsg-target') == 'started' then for _, z in ipairs(zones) do exports['rsg-target']:removeZone(z) end end
    zones = {}
end
local function registerTarget()
    if not useTarget() then return end
    removeZones()
    for i, p in ipairs(places) do
        zones[#zones + 1] = exports['rsg-target']:addSphereZone({ coords = p.point, radius = 1.5, name = 'rsg-garages:' .. i, options = {
            { name = 'garages_open', label = L('target_' .. p.view), icon = 'fa-solid fa-warehouse', distance = Config.PointDistance,
                canInteract = function() return not isOpen end, onSelect = function() openPage(p.view) end } } })
    end
end
AddEventHandler('onClientResourceStart', function(res) if res == 'rsg-target' then zones = {} registerTarget() end end)

---------------------------------------------------------------- markers and keys
local near -- the place close by
CreateThread(function()
    drawBlips()
    local tries = 0
    while Config.UseTarget and GetResourceState('rsg-target') ~= 'started' and tries < 100 do Wait(100) tries = tries + 1 end
    if #zones == 0 then registerTarget() end
    while true do
        local pos, best, gap = GetEntityCoords(PlayerPedId()), nil, 45.0
        for _, p in ipairs(places) do
            local d = #(pos - p.point)
            if d < gap then best, gap = p, d end
        end
        near = best
        Wait(700)
    end
end)

local function help(key)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(L(key))
    EndTextCommandDisplayHelp(0, false, true, -1)
end
local function marker(at, size)
    DrawMarker(1, at.x, at.y, at.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, 0.5, 96, 165, 250, 120, false, false, 2, false, nil, nil, false)
end

local function canPark(p, pos)
    if #(pos - p.point) <= Config.ParkDistance then return true end
    for _, b in ipairs(p.bays) do if #(pos - pos3(b)) <= Config.BayDistance then return true end end
    return false
end

CreateThread(function()
    while true do
        local wait = 500
        if near and not isOpen then
            local ped = PlayerPedId()
            local pos, veh = GetEntityCoords(ped), GetVehiclePedIsIn(ped, false)
            if veh == 0 then
                wait = 0
                marker(near.point, 1.0)
                if not useTarget() and #(pos - near.point) < Config.PointDistance and not IsNuiFocused() then
                    help('prompt_' .. near.view)
                    if IsControlJustPressed(0, 38) then
                        local view = near.view
                        CreateThread(function() openPage(view) end)
                    end
                end
            elseif near.view == 'garage' and Entity(veh).state.rsg_owner ~= nil and GetPedInVehicleSeat(veh, -1) == ped then
                wait = 0
                marker(near.point, 2.4)
                for _, b in ipairs(near.bays) do marker(b, 2.4) end
                if canPark(near, pos) and not IsNuiFocused() then
                    help('prompt_park')
                    if IsControlJustPressed(0, 38) and GetEntitySpeed(veh) < 2.0 and not parking then
                        parking = true
                        CreateThread(function() request('park') parking = false end)
                    end
                end
            end
        end
        Wait(wait)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, b in ipairs(blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    removeZones()
    if isOpen then
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
    end
end)

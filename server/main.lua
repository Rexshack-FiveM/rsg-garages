-- Public garages and the impound lot. The cars belong to rsg-dealership, which also keeps the place of each one ('garage:<id>' or
-- 'impound:<reason>'), so a car can only come out where it was parked. This resource checks who asks, where they stand and takes the fee.
local core = exports['rsg-core']
local busy = {}  -- [src] = true while a request is worked on. Cleared on drop: Enhanced reuses server IDs.
local taken = {} -- [bay] = GetGameTimer() until which it is kept for a car that is coming

local function fail(err, ...) return { ok = false, err = err, args = select('#', ...) > 0 and { ... } or nil } end
local function notify(src, key, ...) core:Notify(src, { description = L(key, ...), type = 'success', icon = 'car' }) end
local function log(on, event, src, title, fields)
    if on then core:Log('garages', event, { src = src, title = title, level = 'info', fields = fields }) end
end
local function pos3(v) return vector3(v.x, v.y, v.z) end

local function heldByPolice(src)
    if GetResourceState('rsg-police') ~= 'started' then return false end
    local ok, yes = pcall(function() return exports['rsg-police']:IsCuffed(src) or exports['rsg-police']:IsJailed(src) end)
    return ok and yes == true
end

-- The player's citizen id, ped and position when they can do something now, or nil and an error key.
local function who(src)
    local cid, ped = core:GetCitizenId(src), GetPlayerPed(src)
    if not cid or not ped or ped == 0 then return nil, 'err_generic' end
    if core:IsDead(src) ~= false or heldByPolice(src) then return nil, 'err_dead' end
    if GetPlayerRoutingBucket(src) ~= 0 then return nil, 'err_far' end
    return cid, ped, GetEntityCoords(ped)
end

local function guarded(name, fn)
    Callback.register(name, function(src, ...)
        if busy[src] then return fail('err_wait') end
        if GetResourceState('rsg-dealership') ~= 'started' then return fail('err_closed') end
        local cid, ped, pos = who(src)
        if not cid then return fail(ped) end
        busy[src] = true
        local ok, res = pcall(fn, src, cid, ped, pos, ...)
        busy[src] = nil
        if not ok then print(('^1[rsg-garages] %s failed: %s^0'):format(name, tostring(res))) return fail('err_generic') end
        return res
    end)
end

local function standsAt(place, ped, pos)
    return GetVehiclePedIsIn(ped, false) == 0 and #(pos - place.point) <= Config.PointDistance + 2.5
end
local function garageOnFoot(ped, pos)
    for id, g in pairs(Config.Garages) do if standsAt(g, ped, pos) then return id, g end end
end
local function garageInCar(pos)
    for id, g in pairs(Config.Garages) do
        if #(pos - g.point) <= Config.ParkDistance + 3.0 then return id, g end
        for _, b in ipairs(g.bays) do if #(pos - pos3(b)) <= Config.BayDistance + 3.0 then return id, g end end
    end
end

-- The character's cars at a kind of place, and at one garage when id is given.
local function carsAt(cid, kind, id)
    local list = {}
    for _, c in ipairs(exports['rsg-dealership']:GetCars(cid) or {}) do
        local w = c.where
        if w and w.kind == kind and (not id or w.id == id) then list[#list + 1] = c end
    end
    return list
end
local function find(list, plate)
    for _, c in ipairs(list) do if c.plate == plate then return c end end
end

local function price(base)
    if not base or base <= 0 then return 0 end
    return math.max(1, math.floor(tonumber(Economy.Price('service', base)) or base))
end
local function garageFee() return price(Config.Fee) end
local function impoundFee(reason) return price(Config.ImpoundFees[reason] or Config.ImpoundFees.lost) end

-- A bay without a vehicle in it, kept for this request for a moment.
local function freeBay(place)
    local now, all = GetGameTimer(), GetAllVehicles()
    for _, bay in ipairs(place.bays) do
        local free = not taken[bay] or taken[bay] < now
        if free then
            for _, v in ipairs(all) do
                if DoesEntityExist(v) and GetEntityRoutingBucket(v) == 0 and #(GetEntityCoords(v) - pos3(bay)) < Config.BayClear then free = false break end
            end
        end
        if free then
            taken[bay] = now + 5000
            return bay
        end
    end
end

local function pay(src, amount, reason)
    if amount <= 0 then return true end
    local d = core:GetPlayerData(src)
    for _, account in ipairs(Config.PayFrom) do
        if d and (d.money[account] or 0) >= amount and core:RemoveMoney(src, account, amount, reason) then return account end
    end
end

-- Takes the fee and brings the car out. The fee is given back when that does not work.
local function bringOut(src, place, car, from, fee, name)
    local bay = freeBay(place)
    if not bay then return fail('err_blocked') end
    local account = pay(src, fee, 'service:' .. name)
    if not account then return fail('err_funds', fee) end
    local called, ok, err = pcall(function() return exports['rsg-dealership']:SpawnCar(src, car.plate, bay, from) end)
    if not called or not ok then
        if fee > 0 then core:AddMoney(src, account, fee, 'refund:' .. name) end
        if not called then print(('^1[rsg-garages] car %s: %s^0'):format(car.plate, tostring(ok))) end
        return fail(err == 'err_out' and 'err_out' or err == 'err_elsewhere' and 'err_not_here' or 'err_generic')
    end
    if fee > 0 then Economy.Collect(fee, 'sales tax: ' .. name) end
end

---------------------------------------------------------------- public garages
local function row(c, extra)
    local r = { plate = c.plate, label = c.label, fuel = c.fuel, health = c.health }
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

guarded('garage', function(_, cid, ped, pos)
    local id, g = garageOnFoot(ped, pos)
    if not id then return fail('err_far') end
    local list, fee = {}, garageFee()
    for _, c in ipairs(carsAt(cid, 'garage', id)) do list[#list + 1] = row(c, { fee = fee }) end
    return { ok = true, label = g.label, cars = list, fee = fee, max = Config.MaxCars }
end)

guarded('park', function(src, cid, ped)
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then return fail('err_driver') end
    local id, g = garageInCar(GetEntityCoords(veh))
    if not id then return fail('err_far') end
    if #carsAt(cid, 'garage', id) >= Config.MaxCars then return fail('err_full', Config.MaxCars) end
    local plate, err = exports['rsg-dealership']:StoreCar(src, NetworkGetNetworkIdFromEntity(veh), 'garage:' .. id)
    if not plate then return fail((err == 'err_key' or err == 'err_vehicle') and 'err_not_your_car' or 'err_generic') end
    notify(src, 'parked', g.label)
    log(Config.LogParking, 'parked', src, 'Car parked', { { name = 'Plate', value = plate }, { name = 'Garage', value = g.label } })
    return { ok = true }
end)

guarded('take', function(src, cid, ped, pos, plate)
    local id, g = garageOnFoot(ped, pos)
    if not id then return fail('err_far') end
    local car = type(plate) == 'string' and find(carsAt(cid, 'garage', id), plate)
    if not car then return fail('err_not_here') end
    local fee = garageFee()
    local err = bringOut(src, g, car, 'garage:' .. id, fee, 'garage')
    if err then return err end
    notify(src, 'taken', car.label)
    log(Config.LogParking, 'taken', src, 'Car taken out', { { name = 'Plate', value = plate }, { name = 'Garage', value = g.label } })
    return { ok = true, close = true }
end)

---------------------------------------------------------------- the impound lot
guarded('impound', function(_, cid, ped, pos)
    if not standsAt(Config.Impound, ped, pos) then return fail('err_far') end
    local list, out = {}, {}
    for _, c in ipairs(carsAt(cid, 'impound')) do list[#list + 1] = row(c, { reason = c.where.id, fee = impoundFee(c.where.id) }) end
    for _, c in ipairs(carsAt(cid, 'out')) do out[#out + 1] = row(c, { fee = impoundFee('owner') }) end
    return { ok = true, label = Config.Impound.label, cars = list, outside = out }
end)

guarded('release', function(src, cid, ped, pos, plate)
    if not standsAt(Config.Impound, ped, pos) then return fail('err_far') end
    local car = type(plate) == 'string' and find(carsAt(cid, 'impound'), plate)
    if not car then return fail('err_not_here') end
    local fee = impoundFee(car.where.id)
    local err = bringOut(src, Config.Impound, car, 'impound', fee, 'impound')
    if err then return err end
    notify(src, 'taken', car.label)
    log(Config.LogImpound, 'released', src, 'Car collected at the impound lot', { { name = 'Car', value = car.label }, { name = 'Plate', value = plate },
        { name = 'Reason', value = car.where.id }, { name = 'Paid', value = '$' .. fee } })
    return { ok = true, close = true }
end)

guarded('recover', function(src, _, ped, pos, plate)
    if not standsAt(Config.Impound, ped, pos) then return fail('err_far') end
    if type(plate) ~= 'string' then return fail('err_generic') end
    local ok, err = exports['rsg-dealership']:RecoverCar(src, plate)
    if ok then return { ok = true } end
    return fail((err == 'err_occupied' or err == 'err_people') and err or err == 'err_vehicle' and 'err_not_here' or 'err_generic')
end)

---------------------------------------------------------------- other resources
-- For rsg-dealership, which tells the phone where a car is. kind: 'garage' or 'impound'.
exports('GetPlace', function(kind, id)
    local place
    if kind == 'impound' then place = Config.Impound else place = Config.Garages[id] end
    if place then return { label = place.label, x = place.point.x, y = place.point.y } end
end)

-- Cars in a garage that was taken out of the config go to the dealership.
local function closedGarages()
    if GetResourceState('rsg-dealership') ~= 'started' then return end
    local ok, list = pcall(function() return exports['rsg-dealership']:GetPlaced('garage') end)
    for _, c in ipairs(ok and list or {}) do
        if not Config.Garages[c.id] then exports['rsg-dealership']:SendToDealer(c.plate, c.place) end
    end
end
AddEventHandler('rsg-dealership:server:ready', closedGarages)
CreateThread(closedGarages)

AddEventHandler('playerDropped', function() busy[source] = nil end)
AddEventHandler('rsg-core:server:playerUnloaded', function(src) busy[src] = nil end)

local MENU = 'vvil_world'
local now = {}       -- current values
local pending = {}   -- changes not sent to the server yet
local sending = false

-- Police dispatch services (patrol cars, helicopters, bikes, SWAT, roadblocks, boats...)
local POLICE = { 1, 2, 4, 6, 7, 8, 9, 10, 12, 13 }

-- On Qbox, qbx_density sets the density every frame, so hand the values to it. Otherwise set them here.
local function useQbxDensity()
    return GetResourceState('qbx_density') == 'started'
end

local function density(kind, percent)
    pcall(function() exports.qbx_density:SetDensity(kind, percent / 100 + 0.0) end)
end

local function apply(v)
    if type(v) ~= 'table' then return end
    local before = now
    now = v
    if useQbxDensity() then
        density('peds', v.peds)
        density('scenario', v.scenario)
        density('vehicle', v.vehicle)
        density('randomvehicles', v.vehicle)
        density('parked', v.parked)
    end
    if v.cops ~= before.cops then
        SetCreateRandomCops(v.cops)
        SetCreateRandomCopsNotOnScenarios(v.cops)
        SetCreateRandomCopsOnScenarios(v.cops)
    end
    if v.wanted ~= before.wanted then
        SetMaxWantedLevel(v.wanted)
        for _, n in ipairs(POLICE) do EnableDispatchService(n, v.wanted > 0) end
        if v.wanted == 0 then ClearPlayerWantedLevel(PlayerId()) end
    end
end

AddStateBagChangeHandler('vvil_world', 'global', function(_, _, v) apply(v) end)

-- Wait a little so these values win over what other resources set while loading
CreateThread(function()
    Wait(2000)
    apply(GlobalState.vvil_world)
end)

AddEventHandler('onClientResourceStart', function(name)
    if name ~= 'qbx_density' and name ~= 'qbx_smallresources' then return end
    Wait(2000)
    now = {}
    apply(GlobalState.vvil_world)
end)

-- Without qbx_density, set the density multipliers every frame
CreateThread(function()
    while true do
        if useQbxDensity() or not now.peds then
            Wait(1000)
        else
            local peds, scenario = now.peds / 100 + 0.0, now.scenario / 100 + 0.0
            local vehicle, parked = now.vehicle / 100 + 0.0, now.parked / 100 + 0.0
            SetPedDensityMultiplierThisFrame(peds)
            SetScenarioPedDensityMultiplierThisFrame(scenario, scenario)
            SetVehicleDensityMultiplierThisFrame(vehicle)
            SetRandomVehicleDensityMultiplierThisFrame(vehicle)
            SetParkedVehicleDensityMultiplierThisFrame(parked)
            Wait(0)
        end
    end
end)

-- Holding left/right sends at most once every 0.3 s
local function change(changes)
    for key, value in pairs(changes) do pending[key] = value end
    if sending then return end
    sending = true
    SetTimeout(300, function()
        sending = false
        local out = pending
        pending = {}
        TriggerServerEvent('vvil_world:set', out)
    end)
end

-- Mark cars a player has been in, so "clear" keeps them
local function markUsed(veh)
    if veh and veh ~= 0 and NetworkGetEntityIsNetworked(veh) then Entity(veh).state:set('vvil_used', true, true) end
end
lib.onCache('vehicle', markUsed)
markUsed(cache.vehicle)

-- Delete nearby ambient people and cars. Keeps cars someone is in or has been in, and anything placed by scripts
local function clearNearby()
    local count, keep = 0, {}
    for _, player in ipairs(GetActivePlayers()) do keep[GetVehiclePedIsIn(GetPlayerPed(player), true)] = true end
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        local pop = GetEntityPopulationType(veh)
        if pop >= 1 and pop <= 5 and NetworkHasControlOfEntity(veh)
            and not keep[veh] and not Entity(veh).state.vvil_used then
            local used = false
            for seat = -1, GetVehicleMaxNumberOfPassengers(veh) - 1 do
                local ped = GetPedInVehicleSeat(veh, seat)
                if ped ~= 0 and IsPedAPlayer(ped) then used = true end
            end
            if not used then
                SetEntityAsMissionEntity(veh, true, true)
                DeleteEntity(veh)
                count = count + 1
            end
        end
    end
    for _, ped in ipairs(GetGamePool('CPed')) do
        local pop = GetEntityPopulationType(ped)
        if pop >= 1 and pop <= 5 and not IsPedAPlayer(ped) and NetworkHasControlOfEntity(ped) then
            SetEntityAsMissionEntity(ped, true, true)
            DeleteEntity(ped)
            count = count + 1
        end
    end
    lib.notify({ title = T('title'), description = T('cleared', count), type = 'success' })
end

local percents = {}
for i = 0, 10 do percents[#percents + 1] = (i * 10) .. '%' end
local function levels()
    return { T('level_none'), '★1', '★2', '★3', '★4', '★5' }
end

local function options(preset)
    local names = {}
    for i, p in ipairs(Config.Presets) do names[i] = T('preset_' .. p.id) end
    local list = { {
        label = T('preset'), icon = 'sliders', values = names, args = { preset = true }, close = false,
        defaultIndex = preset or 3, description = T('preset_help'),
    } }
    for _, item in ipairs(Config.Items) do
        local o = { label = T('item_' .. item.key), icon = item.icon, description = T('help_' .. item.key), args = { key = item.key }, close = false }
        local v = now[item.key]
        if item.kind == 'percent' then
            o.values, o.defaultIndex = percents, math.floor((v or item.default) / 10 + 0.5) + 1
        elseif item.kind == 'level' then
            o.values, o.defaultIndex = levels(), (v or item.default) + 1
        else
            o.checked = v and true or false
        end
        list[#list + 1] = o
    end
    list[#list + 1] = {
        label = T('clear'), icon = 'broom', args = { clear = true }, close = false, description = T('clear_help'),
    }
    return list
end

local function openMenu(index, preset)
    lib.registerMenu({
        id = MENU, title = T('title'), position = 'top-right', options = options(preset),
        onSideScroll = function(_, scroll, args)
            if args.preset then return end
            for _, item in ipairs(Config.Items) do
                if item.key == args.key then
                    change({ [item.key] = item.kind == 'percent' and (scroll - 1) * 10 or scroll - 1 })
                end
            end
        end,
        onCheck = function(_, checked, args) change({ [args.key] = checked }) end,
    }, function(selected, scroll, args)
        if args.clear then return clearNearby() end
        if not args.preset then return end
        local preset = Config.Presets[scroll or 1]
        change(preset.values)
        local shown = {}
        for k, v in pairs(now) do shown[k] = v end
        for k, v in pairs(preset.values) do shown[k] = v end
        now = shown                      -- update the numbers in the menu right away
        lib.hideMenu()
        Wait(50)
        openMenu(selected, scroll)
        lib.notify({ title = T('title'), description = T('preset_done', T('preset_' .. preset.id)), type = 'success' })
    end)
    lib.showMenu(MENU, index)
end

RegisterNetEvent('vvil_world:open', function() openMenu() end)

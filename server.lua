-- Keeps the current values, saves them, and shares them with everyone (GlobalState.vvil_world)
local SAVE = 'values'
local byKey, values = {}, {}

local saved = GetResourceKvpString(SAVE)
saved = saved and json.decode(saved) or {}
for _, item in ipairs(Config.Items) do
    byKey[item.key] = item
    values[item.key] = CheckValue(item, saved[item.key])
    if values[item.key] == nil then values[item.key] = item.default end
end
GlobalState.vvil_world = values

local function canEdit(src)
    return IsPlayerAceAllowed(src, 'command.world')
end

local function show(item, value)
    if item.kind == 'percent' then return value .. '%' end
    if item.kind == 'toggle' then return value and T('on') or T('off') end
    return tostring(value)
end

lib.addCommand('world', { help = T('command_help'), restricted = Config.AdminGroup }, function(src)
    TriggerClientEvent('vvil_world:open', src)
end)

RegisterNetEvent('vvil_world:set', function(changes)
    local src = source
    if type(changes) ~= 'table' or not canEdit(src) then return end
    local log = {}
    for key, value in pairs(changes) do
        local item = byKey[key]
        if item then
            local checked = CheckValue(item, value)
            if checked ~= nil and checked ~= values[key] then
                values[key] = checked
                log[#log + 1] = T('item_' .. key) .. ' ' .. show(item, checked)
            end
        end
    end
    if #log == 0 then return end
    SetResourceKvp(SAVE, json.encode(values))
    GlobalState.vvil_world = values
    print(('[vvil_world] ' .. T('changed_log')):format(GetPlayerName(src) or '?', table.concat(log, ', ')))
end)

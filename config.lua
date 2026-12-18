Config = {}

-- Language: 'ja' or 'en' (see locales.lua)
Config.Locale = 'en'

-- Who can open /world. ox_lib gives this group the ace "command.world"
Config.AdminGroup = 'group.admin'

--[[
Items in the menu. `default` is used until someone changes it (changes are saved on the server).
  percent: 0-100 (100 = same as GTA Online)
  toggle : on / off
  level  : 0-5
Labels come from locales.lua (item_<key> and help_<key>).
]]
Config.Items = {
    { key = 'peds',     kind = 'percent', default = 40,    icon = 'person-walking' },
    { key = 'scenario', kind = 'percent', default = 40,    icon = 'people-group' },
    { key = 'vehicle',  kind = 'percent', default = 50,    icon = 'car-side' },
    { key = 'parked',   kind = 'percent', default = 60,    icon = 'square-parking' },
    { key = 'cops',     kind = 'toggle',  default = false, icon = 'user-shield' },
    { key = 'wanted',   kind = 'level',   default = 0,     icon = 'star' },
}

-- Presets for "change all at once". Labels come from locales.lua (preset_<id>)
Config.Presets = {
    { id = 'empty',  values = { peds = 0,   scenario = 0,   vehicle = 0,   parked = 0 } },
    { id = 'few',    values = { peds = 20,  scenario = 20,  vehicle = 30,  parked = 40 } },
    { id = 'normal', values = { peds = 40,  scenario = 40,  vehicle = 50,  parked = 60 } },
    { id = 'busy',   values = { peds = 80,  scenario = 80,  vehicle = 80,  parked = 80 } },
    { id = 'max',    values = { peds = 100, scenario = 100, vehicle = 100, parked = 100 } },
}

-- Returns the value if it is valid for the item, otherwise nil
function CheckValue(item, value)
    if item.kind == 'toggle' then
        if type(value) == 'boolean' then return value end
        return nil
    end
    local top = item.kind == 'percent' and 100 or 5
    if math.type(value) ~= 'integer' or value < 0 or value > top then return nil end
    return value
end

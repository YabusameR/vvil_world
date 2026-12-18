-- Text shown to players. Pick the language with Config.Locale. Add a table to support another language.
Locales = {
    ja = {
        title = '街の調整',
        preset = 'まとめて変える', preset_help = '左右で選んで、Enterで決定',
        preset_empty = 'だれもいない', preset_few = '少なめ', preset_normal = 'ほどほど', preset_busy = '多め', preset_max = '最大',
        item_peds = '歩いている人', help_peds = '道を歩いている人の量',
        item_scenario = '立っている人', help_scenario = '立ち話、座っている、仕事をしている人などの量',
        item_vehicle = '走っている車', help_vehicle = '道を走っている車の量',
        item_parked = '停まっている車', help_parked = '駐車場や道ばたに停まっている車の量',
        item_cops = '街を歩く警察官', help_cops = 'NPCの警察官を街に出す',
        item_wanted = '手配度の上限', help_wanted = '0だと、何をしてもNPCの警察は来ない',
        level_none = 'なし', on = 'あり', off = 'なし',
        clear = '近くの人と車をいま消す', clear_help = '減らした量をすぐ見たいときに。乗ったことのある車は残る',
        cleared = '近くの人と車を %d 消しました',
        preset_done = '「%s」にしました',
        no_permission = '変えられるのは管理者だけです',
        keymap = '街の調整（人や車の量）',
        command_help = '街の人や車の量を変える',
        changed_log = '%s が変えました: %s',
    },
    en = {
        title = 'World Settings',
        preset = 'Change all at once', preset_help = 'Pick with left/right, press Enter',
        preset_empty = 'Empty', preset_few = 'Few', preset_normal = 'Normal', preset_busy = 'Busy', preset_max = 'Maximum',
        item_peds = 'Pedestrians', help_peds = 'People walking on the streets',
        item_scenario = 'Idle people', help_scenario = 'People chatting, sitting, working and so on',
        item_vehicle = 'Traffic', help_vehicle = 'Cars driving on the roads',
        item_parked = 'Parked cars', help_parked = 'Cars parked in lots and on the roadside',
        item_cops = 'Police on foot', help_cops = 'NPC police officers walking around',
        item_wanted = 'Max wanted level', help_wanted = '0 means NPC police never come',
        level_none = 'None', on = 'on', off = 'off',
        clear = 'Clear nearby people and cars now', clear_help = 'See the new amount right away. Cars someone has driven are kept',
        cleared = 'Removed %d nearby people and cars',
        preset_done = 'Changed to "%s"',
        no_permission = 'Only admins can change this',
        keymap = 'World settings (people and traffic)',
        command_help = 'Change the amount of people and traffic',
        changed_log = '%s changed: %s',
    },
}

function T(key, ...)
    local lang = Locales[Config.Locale] or Locales.en
    local text = lang[key] or Locales.en[key] or key
    if select('#', ...) > 0 then return text:format(...) end
    return text
end

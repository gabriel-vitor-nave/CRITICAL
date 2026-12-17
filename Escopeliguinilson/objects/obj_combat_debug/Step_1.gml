if (keyboard_check_pressed(vk_f1)) panel_open = !panel_open;
if (!panel_open) exit;
var _p = instance_find(obj_player, 0);
var _s = instance_find(obj_kuo_toa_spawner, 0);
if (_p == noone || _s == noone) exit;
notice_time = max(0, notice_time - min(0.05, delta_time * 0.000001));

var _kobolds = keyboard_check_pressed(vk_f2);
var _fish = keyboard_check_pressed(vk_f3);
if (keyboard_check_pressed(ord("B")) || (_kobolds && _fish)) {
    sandbox_spawn(_s, obj_kobold_melee, obj_kuo_toa);
} else if (_kobolds) {
    sandbox_spawn(_s, obj_kobold_melee, obj_kobold_melee);
} else if (_fish) {
    sandbox_spawn(_s, obj_kuo_toa, obj_kuo_toa);
}
if (keyboard_check_pressed(vk_f4)) show_boxes = !show_boxes;
if (keyboard_check_pressed(vk_f5)) show_ai = !show_ai;
if (keyboard_check_pressed(vk_f6)) _p.next_roll = { d20: 20, values: undefined };
if (keyboard_check_pressed(vk_f7)) _p.debug_invulnerable = !_p.debug_invulnerable;
if (keyboard_check_pressed(vk_f8)) _s.spawn_paused = !_s.spawn_paused;
if (keyboard_check_pressed(vk_f9)) {
    with (obj_enemy) instance_destroy();
    _s.spawn_pending = undefined;
    _s.spawn_cooldown = _s.spawn_cooldown_min;
}
if (keyboard_check_pressed(ord("C"))) {
    limit_index = (limit_index + 1) mod array_length(limits);
    _s.enemy_limit = limits[limit_index];
}
// One-shot presets cover both ends of the current weapons' damage ranges.
if (keyboard_check_pressed(ord("J"))) _p.next_roll = { d20: 1, values: [1] };
if (keyboard_check_pressed(ord("K"))) _p.next_roll = { d20: 19, values: [4] };
if (keyboard_check_pressed(ord("L"))) _p.next_roll = { d20: 20, values: [1, 1] };
if (keyboard_check_pressed(ord("M"))) _p.next_roll = { d20: 20, values: [4, 4] };
if (keyboard_check_pressed(ord("V"))) tune_open = !tune_open;
if (tune_open) {
    var _count = array_length(tune_fields);
    var _select = keyboard_check_pressed(ord("I")) - keyboard_check_pressed(ord("U"));
    tune_index = (tune_index + _select + _count) mod _count;
    var _delta = keyboard_check_pressed(ord("P")) - keyboard_check_pressed(ord("O"));
    if (_delta != 0) tune_kuo(_s.kuo_tuning, _delta);
}
if (keyboard_check_pressed(vk_f10)) {
    tune_open = false;
    tune_index = 0;
    if (tune_changed) {
        _s.kuo_tuning = kuo_defaults();
        with (obj_kuo_toa) {
            kuo_config = _s.kuo_tuning;
            kuo_normal();
        }
        tune_changed = false;
    }
    show_ai = false;
    show_boxes = false;
    _p.debug_invulnerable = false;
    _p.next_roll = undefined;
    _p.last_hit = undefined;
    _s.spawn_paused = false;
    limit_index = 0;
    _s.enemy_limit = limits[0];
    notice_time = 0;
}

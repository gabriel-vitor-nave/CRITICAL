// Times are in seconds. Distances are in room pixels.
spawn_cooldown_min = 9;
spawn_cooldown_max = 10;
spawn_min_distance = 240;
spawn_warning = 0.25;
// Each member of the pair gets an independent species roll.
kobold_chance = 0.40;
kuo_tuning = kuo_defaults();
spawn_scale = 4;
kobold_scale = 4;
spawn_pending = undefined;
spawn_paused = false;
enemy_limit = 0; // Zero keeps the normal generator uncapped.

if (!variable_global_exists("kuo_spawn_seeded")) {
    randomize();
    global.kuo_spawn_seeded = true;
}
spawn_cooldown = random_range(spawn_cooldown_min, spawn_cooldown_max);

spawn_left = 0;
spawn_right = 0;
spawn_top = 0;
spawn_bottom = 0;
var _poses = [spr_kuo_toa, spr_kobold_melee_side_idle, spr_kobold_melee_up_idle, spr_kobold_melee_down_idle];
for (var _i = 0; _i < array_length(_poses); _i++) {
    var _spr = _poses[_i];
    var _scale = _spr == spr_kuo_toa ? spawn_scale : kobold_scale;
    var _ox = sprite_get_xoffset(_spr);
    var _oy = sprite_get_yoffset(_spr);
    spawn_left = max(spawn_left, _ox * _scale);
    spawn_right = max(spawn_right, (sprite_get_width(_spr) - _ox) * _scale);
    spawn_top = max(spawn_top, _oy * _scale);
    spawn_bottom = max(spawn_bottom, (sprite_get_height(_spr) - _oy) * _scale);
}

spawn_position_clear = function(_x, _y) {
    var _player = instance_nearest(_x, _y, obj_player);
    if (_player == noone || point_distance(_x, _y, _player.x, _player.y) < spawn_min_distance) {
        return false;
    }

    var _left = _x - spawn_left;
    var _top = _y - spawn_top;
    var _right = _x + spawn_right - 1;
    var _bottom = _y + spawn_bottom - 1;
    return _left >= 0 && _top >= 0 && _right < room_width && _bottom < room_height
        && collision_rectangle(_left, _top, _right, _bottom, obj_collisor, false, true) == noone
        && collision_rectangle(_left, _top, _right, _bottom, obj_enemy, false, true) == noone;
};

spawn_available = function() {
    return enemy_limit <= 0 || instance_number(obj_enemy) + 2 <= enemy_limit;
};

spawn_find = function(_kind, _first = undefined) {
    var _max_x = room_width - spawn_right;
    var _max_y = room_height - spawn_bottom;
    if (_max_x < spawn_left || _max_y < spawn_top) return undefined;
    repeat (48) {
        var _x = irandom_range(spawn_left, _max_x);
        var _y = irandom_range(spawn_top, _max_y);
        if (!is_undefined(_first) && abs(_x - _first.px) < spawn_left + spawn_right
            && abs(_y - _first.py) < spawn_top + spawn_bottom) continue;
        if (spawn_position_clear(_x, _y)) {
            return { px: _x, py: _y, kind: _kind,
                scale: _kind == obj_kobold_melee ? kobold_scale : spawn_scale };
        }
    }
    return undefined;
};

spawn_pair = function(_kind_a = undefined, _kind_b = undefined) {
    if (!spawn_available()) return undefined;
    if (is_undefined(_kind_a)) _kind_a = random(1) < kobold_chance ? obj_kobold_melee : obj_kuo_toa;
    if (is_undefined(_kind_b)) _kind_b = random(1) < kobold_chance ? obj_kobold_melee : obj_kuo_toa;
    var _a = spawn_find(_kind_a);
    if (is_undefined(_a)) return undefined;
    var _b = spawn_find(_kind_b, _a);
    if (is_undefined(_b)) return undefined;
    return [_a, _b];
};

// Validate both positions before creating either enemy. A blocked warning retries as a pair.
spawn_commit = function(_pair) {
    if (is_undefined(_pair) || !spawn_available()) return false;
    if (!spawn_position_clear(_pair[0].px, _pair[0].py)
        || !spawn_position_clear(_pair[1].px, _pair[1].py)) return false;
    for (var _i = 0; _i < 2; _i++) {
        var _spot = _pair[_i];
        var _enemy = _spot.kind == obj_kuo_toa
            ? instance_create_layer(_spot.px, _spot.py, layer, _spot.kind, { kuo_config: kuo_tuning })
            : instance_create_layer(_spot.px, _spot.py, layer, _spot.kind);
        _enemy.image_xscale = _spot.scale;
        _enemy.image_yscale = _spot.scale;
    }
    return true;
};

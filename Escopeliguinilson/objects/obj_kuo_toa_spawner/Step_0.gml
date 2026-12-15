spawn_cooldown -= min(delta_time * 0.000001, 0.05);
if (spawn_cooldown > 0) {
    exit;
}

if (spawn_pending) {
    spawn_pending = false;
    // Once the smoke marks a clear spot, the enemy must emerge there.
    var _enemy = instance_create_layer(spawn_x, spawn_y, layer, spawn_kind);
    _enemy.image_xscale = pending_scale;
    _enemy.image_yscale = pending_scale;
    spawn_cooldown = random_range(spawn_cooldown_min, spawn_cooldown_max);
    exit;
}

var _max_x = room_width - spawn_right;
var _max_y = room_height - spawn_bottom;
if (_max_x >= spawn_left && _max_y >= spawn_top) {
    repeat (48) {
        var _x = irandom_range(spawn_left, _max_x);
        var _y = irandom_range(spawn_top, _max_y);
        if (!spawn_position_clear(_x, _y)) {
            continue;
        }

        spawn_x = _x;
        spawn_y = _y;
        spawn_kind = random(1) < kobold_chance ? obj_kobold_melee : obj_kuo_toa;
        pending_scale = spawn_kind == obj_kobold_melee ? kobold_scale : spawn_scale;
        spawn_pending = true;
        spawn_cooldown = spawn_warning;
        var _smoke = instance_create_depth(_x, _y, depth - 1, obj_kuo_toa_smoke);
        _smoke.image_xscale = pending_scale;
        _smoke.image_yscale = pending_scale;
        exit;
    }
}

// Retry later when no spot fits the player distance and collision checks.
spawn_cooldown = 0.4;

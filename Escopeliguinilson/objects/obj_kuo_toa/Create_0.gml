max_health = irandom_range(16, 20);
event_inherited();
image_xscale = 4;
image_yscale = 4;

// Spawns share the room's tuning, but never timers, heading, samples or speed rolls.
if (!variable_instance_exists(id, "kuo_config")) kuo_config = kuo_defaults();
charge_started = false;
charge_heading = 0;
charge_x = 1;
charge_y = 0;
charge_facing = 1;
image_speed = 1;

bar_height_offset = 11;
bite_remaining = 0;
mask_index = spr_kuo_toa;
poses = [
    [spr_kuo_idle_side, spr_kuo_toa, spr_kuo_bite_side],
    [spr_kuo_idle_down, spr_kuo_run_down, spr_kuo_bite_down],
    [spr_kuo_idle_up, spr_kuo_run_up, spr_kuo_bite_up]
];

charge_set_velocity = function(_dx, _dy) {
    charge_x = _dx;
    charge_y = _dy;
    charge_heading = point_direction(0, 0, _dx, _dy);
    charge_facing = abs(_dx) >= abs(_dy) && _dx < 0 ? -1 : 1;
};

charge_pose = function(_moving) {
    var _view = abs(charge_x) >= abs(charge_y) ? 0 : (charge_y > 0 ? 1 : 2);
    var _next = poses[_view][bite_remaining > 0 ? 2 : (_moving ? 1 : 0)];
    if (sprite_index != _next) {
        sprite_index = _next;
        image_index = 0;
    }
};

// A flat surface flips only its normal component. Speed is independent of heading.
charge_bounce = function(_part) {
    var _wall_x = !enemy_can_move(charge_x * _part, 0);
    var _wall_y = !enemy_can_move(0, charge_y * _part);
    var _dx = (_wall_x || !_wall_y) ? -charge_x : charge_x;
    var _dy = (_wall_y || !_wall_x) ? -charge_y : charge_y;
    // A diagonal-only collision or an inside corner reverses both axes.
    if (!enemy_can_move(_dx * _part, _dy * _part)) {
        _dx = -charge_x;
        _dy = -charge_y;
        if (!enemy_can_move(_dx * _part, _dy * _part)) return false;
    }
    charge_set_velocity(_dx, _dy);
    return true;
};

speed_trail = [];
trail_left = 0;
knocked = false;
kuo_normal();

kuo_contact = function() {
    var _body_x = 4 * abs(image_xscale);
    var _body_y = abs(image_yscale);
    var _player = collision_rectangle(x - _body_x, y - 5 * _body_y,
        x + _body_x, y + 6 * _body_y, obj_player, false, true);
    if (_player != noone && collision_line(x, y, _player.x, _player.y, obj_collisor, false, true) == noone) {
        if (bite_remaining <= 0) bite_remaining = sprite_get_number(spr_kuo_bite_side) / sprite_get_speed(spr_kuo_bite_side);
        _player.take_enemy_hit(charge_heading);
        return true;
    }
    return false;
};

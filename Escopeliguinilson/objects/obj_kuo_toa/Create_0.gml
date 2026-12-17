max_health = irandom_range(16, 20);
event_inherited();
image_xscale = 4;
image_yscale = 4;

enum KuoState { Wander, Windup, Burst, Recover }
wander_speed = random_range(180, 240);
burst_speed = 555;
notice_range = 390;
windup_time = 0.29;
burst_time = 0.62;
recover_time = 0.68;
wait_min = 1.5;
wait_max = 3.5;
kuo_state = KuoState.Wander;
state_left = random_range(wait_min, wait_max);
turn_left = 0;
charge_speed = wander_speed;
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

// Reflections change the trajectory, never the committed target.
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

begin_recovery = function() {
    kuo_state = KuoState.Recover;
    state_left = recover_time;
    charge_speed = 0;
};

kuo_contact = function() {
    var _body_x = 4 * abs(image_xscale);
    var _body_y = abs(image_yscale);
    var _player = collision_rectangle(x - _body_x, y - 5 * _body_y,
        x + _body_x, y + 6 * _body_y, obj_player, false, true);
    if (_player != noone && collision_line(x, y, _player.x, _player.y, obj_collisor, false, true) == noone) {
        if (bite_remaining <= 0) bite_remaining = sprite_get_number(spr_kuo_bite_side) / sprite_get_speed(spr_kuo_bite_side);
        _player.take_enemy_hit(charge_heading);
    }
};

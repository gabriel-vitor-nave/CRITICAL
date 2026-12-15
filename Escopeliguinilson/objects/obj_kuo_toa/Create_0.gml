max_health = irandom_range(16, 20);
event_inherited();
image_xscale = 4;
image_yscale = 4;

// Keep the first heading until a collision, then spend the rest of the step on a new charge.
charge_speed = 280;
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

// Only the first charge is aimed. A wall reflects the incoming direction.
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

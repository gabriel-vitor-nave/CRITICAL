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
charge_view = 0;
charge_facing = 1;
image_speed = 1;

bar_height_offset = 11;
bite_remaining = 0;
bite_pose = spr_kuo_bite_side;
bite_facing = 1;
mask_index = spr_kuo_toa;
poses = [
    [spr_kuo_idle_side, spr_kuo_toa, spr_kuo_bite_side],
    [spr_kuo_idle_down, spr_kuo_run_down, spr_kuo_bite_down],
    [spr_kuo_idle_up, spr_kuo_run_up, spr_kuo_bite_up]
];

charge_set_velocity = function(_dx, _dy, _wall_x = false, _wall_y = false) {
    charge_x = _dx;
    charge_y = _dy;
    charge_heading = point_direction(0, 0, _dx, _dy);
    // A reflection preserves both absolute components. On diagonals let the
    // reflected axis choose the pose, otherwise the same view lasts forever.
    var _side = abs(_dx) >= abs(_dy);
    if (_wall_x != _wall_y && min(abs(_dx), abs(_dy)) >= 0.5 * max(abs(_dx), abs(_dy))) {
        _side = _wall_x;
    }
    charge_view = _side ? 0 : (_dy > 0 ? 1 : 2);
};

charge_pose = function(_moving) {
    var _biting = bite_remaining > 0;
    var _cue = !_biting && _moving && kuo_state == KuoState.Normal && state_left < kuo_config.cue_time;
    var _running = _moving && !_cue && !_biting;
    var _next = _biting ? bite_pose : poses[charge_view][_running ? 1 : 0];
    charge_facing = _biting ? bite_facing : (charge_view == 0 && charge_x < 0 ? -1 : 1);
    if (sprite_index != _next) {
        sprite_index = _next;
        image_index = 0;
    }
    // The idle blink marks the speed change while the body keeps moving.
    if (_cue) {
        image_speed = 0;
        image_index = min(image_number - 1, floor((1 - state_left / kuo_config.cue_time) * image_number));
    } else {
        image_speed = _running ? charge_speed / kuo_config.normal_speed : 1;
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
    charge_set_velocity(_dx, _dy, _wall_x, _wall_y);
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
        if (bite_remaining <= 0) {
            bite_pose = poses[charge_view][2];
            bite_facing = charge_view == 0 && charge_x < 0 ? -1 : 1;
            bite_remaining = sprite_get_number(bite_pose) / sprite_get_speed(bite_pose);
            image_index = 0;
        }
        _player.take_enemy_hit(charge_heading);
        return true;
    }
    return false;
};

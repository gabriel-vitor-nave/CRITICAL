var _dt = enemy_recover(min(delta_time * 0.000001, 0.05) * world_rate());
if (_dt <= 0) exit;
image_speed = world_rate();
bite_remaining = max(0, bite_remaining - _dt);
if (!charge_started) {
    var _target = instance_find(obj_player, 0);
    var _angle = _target == noone ? random(360) : point_direction(x, y, _target.x, _target.y);
    charge_set_velocity(dcos(_angle), -dsin(_angle));
    charge_started = true;
}

var _distance = kuo_config.normal_speed * _dt;
if (_distance <= 0) {
    charge_pose(false);
    exit;
}

var _steps = ceil(_distance);
var _part = _distance / _steps;
var _start_x = x;
var _start_y = y;
// Test at most one pixel at a time so thin colliders still stop the charge.
repeat (_steps) {
    if (!enemy_can_move(charge_x * _part, charge_y * _part) && !charge_bounce(_part)) break;
    x += charge_x * _part;
    y += charge_y * _part;
}

// A Kuo-toa only deals contact hits while its charge is moving.
if (x != _start_x || y != _start_y) {
    var _body_x = 4 * abs(image_xscale);
    var _body_y = abs(image_yscale);
    var _player = collision_rectangle(x - _body_x, y - 5 * _body_y,
        x + _body_x, y + 6 * _body_y, obj_player, false, true);
    if (_player != noone && collision_line(x, y, _player.x, _player.y, obj_collisor, false, true) == noone) {
        if (bite_remaining <= 0) bite_remaining = sprite_get_number(spr_kuo_bite_side) / sprite_get_speed(spr_kuo_bite_side);
        _player.take_enemy_hit(charge_heading);
    }
}
charge_pose(x != _start_x || y != _start_y);

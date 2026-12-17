if (hurt_remaining > 0 && !knocked) {
    knocked = true;
    speed_trail = [];
    trail_left = 0;
    kuo_normal();
}
var _dt = enemy_recover(min(delta_time * 0.000001, 0.05));
if (_dt <= 0) exit;
knocked = false;
bite_remaining = max(0, bite_remaining - _dt);
if (!charge_started) {
    var _target = instance_find(obj_player, 0);
    var _angle = _target == noone ? random(360) : point_direction(x, y, _target.x, _target.y);
    charge_set_velocity(dcos(_angle), -dsin(_angle));
    charge_started = true;
}

kuo_speed_step(_dt);
kuo_trail_step(_dt);
var _distance = charge_speed * _dt;
if (_distance <= 0) {
    charge_pose(false);
    exit;
}

var _steps = ceil(_distance);
var _part = _distance / _steps;
var _moving = false;
var _contact = false;
// Only pay for swept contact checks when this step can actually reach the player.
var _margin = _distance + 6 * max(abs(image_xscale), abs(image_yscale));
var _near_player = collision_rectangle(x - _margin, y - _margin, x + _margin, y + _margin,
    obj_player, false, true) != noone;
// Test at most one pixel at a time so thin colliders still stop the charge.
repeat (_steps) {
    if (!enemy_can_move(charge_x * _part, charge_y * _part) && !charge_bounce(_part)) break;
    x += charge_x * _part;
    y += charge_y * _part;
    _moving = true;
    if (_near_player && !_contact) _contact = kuo_contact();
}
charge_pose(_moving);
image_speed = bite_remaining > 0 || !_moving ? 1 : charge_speed / kuo_config.normal_speed;

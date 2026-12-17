if (hurt_remaining > 0 && kuo_state != KuoState.Recover) begin_recovery();
var _dt = enemy_recover(min(delta_time * 0.000001, 0.05));
if (_dt <= 0) exit;
bite_remaining = max(0, bite_remaining - _dt);
kuo_think(_dt);
image_speed = bite_remaining > 0 ? 1 : clamp(charge_speed / wander_speed, 0.45, 1.65);

var _distance = charge_speed * _dt;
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

// Contact is still dangerous whenever the creature actually moves.
var _moving = x != _start_x || y != _start_y;
if (_moving) kuo_contact();
charge_pose(_moving);

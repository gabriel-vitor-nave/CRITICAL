// Runs in obj_kuo_toa. Timers are independent of animation speed.
function kuo_think(_dt) {
    state_left = max(0, state_left - _dt);
    switch (kuo_state) {
        case KuoState.Wander:
            charge_speed = wander_speed;
            turn_left -= _dt;
            if (turn_left > 0) break;
            turn_left = random_range(0.22, 0.44);
            var _p = instance_find(obj_player, 0);
            var _angle = charge_heading + random_range(-35, 35);
            if (_p != noone && _p.hearts > 0) {
                var _dist = point_distance(x, y, _p.x, _p.y);
                var _aim = point_direction(x, y, _p.x, _p.y);
                if (state_left <= 0 && _dist <= notice_range
                    && collision_line(x, y, _p.x, _p.y, obj_collisor, false, true) == noone) {
                    // Pick the line before telegraphing so a last-second sidestep works.
                    kuo_state = KuoState.Windup;
                    state_left = windup_time;
                    charge_speed = 0;
                    _angle = _aim;
                } else if (_dist > notice_range) {
                    _angle += clamp(angle_difference(_aim, _angle), -55, 55);
                }
            }
            charge_set_velocity(dcos(_angle), -dsin(_angle));
            break;

        case KuoState.Windup:
            if (state_left <= 0) {
                kuo_state = KuoState.Burst;
                state_left = burst_time;
                charge_speed = burst_speed;
            }
            break;

        case KuoState.Burst:
            if (state_left <= 0) begin_recovery();
            break;

        case KuoState.Recover:
            var _progress = 1 - state_left / recover_time;
            charge_speed = wander_speed * sqr(_progress);
            if (state_left <= 0) {
                kuo_state = KuoState.Wander;
                state_left = random_range(wait_min, wait_max);
                turn_left = 0;
            }
            break;
    }
}

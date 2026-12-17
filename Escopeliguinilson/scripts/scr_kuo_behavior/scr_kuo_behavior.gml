enum KuoState { Normal, Accelerate, Burst, Decelerate }

function kuo_defaults() {
    return { normal_speed: 280, burst_min: 480, burst_max: 600,
        wait_min: 2, wait_max: 5, duration_min: 0.6, duration_max: 1.2,
        cue_time: 0.19, rise_time: 0.13, fall_time: 0.32,
        trail_interval: 0.065, trail_alpha: 0.18, trail_time: 0.15 };
}

function kuo_normal() {
    kuo_state = KuoState.Normal;
    state_left = random_range(kuo_config.wait_min, kuo_config.wait_max);
    charge_speed = kuo_config.normal_speed;
    burst_speed = charge_speed;
}

// This clock changes only speed. Motion keeps the unit vector chosen at spawn or reflection.
function kuo_speed_step(_dt) {
    var _cfg = kuo_config;
    state_left -= _dt;
    switch (kuo_state) {
        case KuoState.Normal:
            charge_speed = _cfg.normal_speed;
            if (state_left <= 0) {
                kuo_state = KuoState.Accelerate;
                state_left = _cfg.rise_time;
                burst_speed = random_range(_cfg.burst_min, _cfg.burst_max);
            }
            break;

        case KuoState.Accelerate:
            var _rise = clamp(state_left / _cfg.rise_time, 0, 1);
            charge_speed = lerp(_cfg.normal_speed, burst_speed, 1 - sqr(_rise));
            if (state_left <= 0) {
                kuo_state = KuoState.Burst;
                state_left = random_range(_cfg.duration_min, _cfg.duration_max);
            }
            break;

        case KuoState.Burst:
            if (state_left <= 0) {
                kuo_state = KuoState.Decelerate;
                state_left = _cfg.fall_time;
            }
            break;

        case KuoState.Decelerate:
            var _fall = clamp(state_left / _cfg.fall_time, 0, 1);
            charge_speed = lerp(_cfg.normal_speed, burst_speed, sqr(_fall) * (3 - 2 * _fall));
            if (state_left <= 0) kuo_normal();
            break;
    }
}

function kuo_trail_step(_dt) {
    var _cfg = kuo_config;
    var _dust_fps = sprite_get_speed(spr_step_dust);
    var _life = max(_cfg.trail_time, sprite_get_number(spr_step_dust) / _dust_fps);
    for (var _i = array_length(speed_trail) - 1; _i >= 0; _i--) {
        speed_trail[_i].age += _dt;
        if (speed_trail[_i].age >= _life) array_delete(speed_trail, _i, 1);
    }
    trail_left = max(0, trail_left - _dt);
    if (kuo_state != KuoState.Burst || trail_left > 0 || array_length(speed_trail) >= 6) return;
    trail_left = _cfg.trail_interval;
    // Store the pose at the old position so ghosts follow corners without cutting across walls.
    array_push(speed_trail, { px: round(x), py: round(y), face: charge_facing,
        pose: sprite_index, frame: floor(image_index), age: 0 });
}

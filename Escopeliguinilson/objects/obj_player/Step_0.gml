var _real_dt = min(delta_time * 0.000001, 0.05);
var _dt = world_dt();
if (keyboard_check_pressed(ord("R"))) {
    room_restart();
    exit;
}

var _left_edge = min(7 * player_scale, room_width * 0.5);
var _right_edge = room_width - _left_edge;
var _scale_y = abs(image_yscale);
var _origin_y = sprite_get_yoffset(spr_player_idle);
var _top_edge = min(_origin_y * _scale_y, room_height * 0.5);
var _bottom_edge = room_height - min((sprite_get_height(spr_player_idle) - _origin_y) * _scale_y, room_height * 0.5);

// Queue a slot change until the active attack ends.
if (keyboard_check_pressed(ord("1")) || keyboard_check_pressed(vk_numpad1)) requested_weapon = PlayerWeapon.Dagger;
if (keyboard_check_pressed(ord("2")) || keyboard_check_pressed(vk_numpad2)) requested_weapon = PlayerWeapon.Magic;
if (keyboard_check_pressed(ord("3")) || keyboard_check_pressed(vk_numpad3)) requested_weapon = PlayerWeapon.Boots;
boot_effect_step(_real_dt, _dt);
boot_delay = max(0, boot_delay - _real_dt);
if (boot_delay < 0.000001) boot_delay = 0;
magic_cooldown = max(0, magic_cooldown - _dt);
heart_time += _dt;
for (var _i = array_length(foot_dust) - 1; _i >= 0; _i--) {
    var _puff = foot_dust[_i];
    _puff.frame += _dt * sprite_get_speed(spr_step_dust);
    if (_puff.frame >= sprite_get_number(spr_step_dust)) array_delete(foot_dust, _i, 1);
}
low_health_time = hearts == 1 ? low_health_time + _dt : 0;

// Let each lost heart finish emptying before the room restarts.
for (var _heart = hearts; _heart < max_hearts; _heart++) {
    heart_drain_remaining[_heart] = max(0, heart_drain_remaining[_heart] - _dt);
}
var _defeated = hearts == 0;
if (_defeated) {
    defeat_remaining -= _dt;
    if (defeat_remaining <= 0) {
        room_restart();
        exit;
    }
}

hurt_immunity = max(0, hurt_immunity - _dt);
hurt_flash = max(0, hurt_flash - _dt);
if (hurt_remaining > 0) {
    var _duration = _defeated ? defeat_knockback_duration : hit_knockback_duration;
    var _distance = _defeated ? defeat_knockback_distance : hit_knockback_distance;
    var _hurt_dt = min(hurt_remaining, _dt);
    var _before = hurt_remaining / _duration;
    hurt_remaining = max(0, hurt_remaining - _hurt_dt);
    var _after = hurt_remaining / _duration;
    var _push = _distance * (sqr(_before) - sqr(_after));

    var _push_x = clamp(x + hurt_push_x * _push, _left_edge, _right_edge) - x;
    var _push_y = clamp(y + hurt_push_y * _push, _top_edge, _bottom_edge) - y;
    var _push_steps = ceil(max(abs(_push_x), abs(_push_y)));
    if (_push_steps > 0) {
        var _step_x = _push_x / _push_steps;
        var _step_y = _push_y / _push_steps;
        repeat (_push_steps) {
            if (move_collision_step(_step_x, _step_y)) {
                break;
            }
        }
    }

    if (!_defeated && hurt_remaining <= 0) {
        image_speed = 1;
        _dt -= _hurt_dt;
    }
}

if (_defeated || hurt_remaining > 0) {
    exit;
}

// Commit the new slot only when the equip or removal animation has finished.
if (boot_mode == BootMode.Kick) {
    boot_dash(_real_dt, _left_edge, _top_edge, _right_edge, _bottom_edge);
    exit;
}
if (requested_weapon != weapon && boot_mode == BootMode.Focus) boot_unfocus();
if (!attacking && equipment_step(_real_dt)) exit;
var _pressed = keyboard_check_pressed(ord("X")) || mouse_check_button_pressed(mb_left);
var _boots = weapon == PlayerWeapon.Boots;
if (_boots && boot_controls(_real_dt, _pressed)) exit;
var _sprint = _boots && boot_delay <= 0;
var _dt_ms = _dt * 1000;
var _left = keyboard_check(vk_left) || keyboard_check(ord("A"));
var _right = keyboard_check(vk_right) || keyboard_check(ord("D"));
var _up = keyboard_check(vk_up) || keyboard_check(ord("W"));
var _down = keyboard_check(vk_down) || keyboard_check(ord("S"));

var _axis_x = _right - _left;
var _axis_y = _down - _up;
var _cancel_x = _left && _right;
var _cancel_y = _up && _down;
var _input_length = sqrt(_axis_x * _axis_x + _axis_y * _axis_y);
var _stop_now = _input_length == 0 && (_cancel_x || _cancel_y);
var _previous_facing = facing;
var _previous_sprites = facing_sprites[_previous_facing];
// When both axes are active, a newly pressed horizontal direction wins the tie.
if (!attacking) {
    var _pressed_horizontal = keyboard_check_pressed(vk_left) || keyboard_check_pressed(vk_right)
        || keyboard_check_pressed(ord("A")) || keyboard_check_pressed(ord("D"));
    if (_axis_x != 0 && _axis_y != 0 && _pressed_horizontal) {
        facing = _axis_x < 0 ? PlayerFacing.Left : PlayerFacing.Right;
    } else if (_axis_y != 0) {
        facing = _axis_y < 0 ? PlayerFacing.Up : PlayerFacing.Down;
    } else if (_axis_x != 0) {
        facing = _axis_x < 0 ? PlayerFacing.Left : PlayerFacing.Right;
    }
}
var _sprites = facing_sprites[facing];
image_xscale = facing == PlayerFacing.Left ? -player_scale : player_scale;

// Normalize the target before easing both components with the same blend.
var _target_speed = move_speed * (_sprint ? 2 : 1) / max(1, _input_length);
var _response = 19;
if (_input_length == 0) {
    _response = 32;
} else if (move_velocity_x * _axis_x + move_velocity_y * _axis_y < 0) {
    _response = 38;
}
var _blend = 1 - exp(-_response * _dt);
move_velocity_x = lerp(move_velocity_x, _axis_x * _target_speed, _blend);
move_velocity_y = lerp(move_velocity_y, _axis_y * _target_speed, _blend);

if (_stop_now || _cancel_x || (_axis_x == 0 && abs(move_velocity_x) < 5)) {
    move_velocity_x = 0;
}
if (_stop_now || _cancel_y || (_axis_y == 0 && abs(move_velocity_y) < 5)) {
    move_velocity_y = 0;
}

var _start_x = x, _start_y = y;
var _next_x = x + move_velocity_x * _dt;
var _next_y = y + move_velocity_y * _dt;
var _end_x = clamp(_next_x, _left_edge, _right_edge);
var _end_y = clamp(_next_y, _top_edge, _bottom_edge);
var _dx = _end_x - x;
var _dy = _end_y - y;
var _blocked_x = false;
var _blocked_y = false;

if (_dx != 0 || _dy != 0) {
    var _steps = max(1, ceil(max(abs(_dx), abs(_dy))));
    var _step_x = _dx / _steps;
    var _step_y = _dy / _steps;

    // Resolve each axis independently so the free component can slide along a wall.
    repeat (_steps) {
        _blocked_x = _step_x != 0 && move_collision_step(_step_x, 0);
        _blocked_y = _step_y != 0 && move_collision_step(0, _step_y);
    }
}

if (_blocked_x || _end_x != _next_x) {
    move_velocity_x = 0;
}
if (_blocked_y || _end_y != _next_y) {
    move_velocity_y = 0;
}

var _moving = move_velocity_x != 0 || move_velocity_y != 0;
// Measure actual walking distance so walls, recoil and idle frames never kick up dust.
var _travel = point_distance(_start_x, _start_y, x, y);
if (_sprint && _travel > 0) {
    boot_emit(_start_x, _start_y, _travel);
} else if (_travel > 0) {
    step_distance += _travel;
    if (step_distance >= 54) {
        step_distance -= 54;
        var _ux = (x - _start_x) / _travel;
        var _uy = (y - _start_y) / _travel;
        array_push(foot_dust, {
            px: round(x - 13 * _ux - 7 * step_side * _uy),
            py: round(y + 3 - 13 * _uy + 4 * step_side * _ux),
            flip: step_side, frame: 0
        });
        step_side = -step_side;
    }
}
if (_boots) {
    boot_walk(_moving, _dt);
    exit;
}
if (weapon == PlayerWeapon.Magic && cast_step(_dt, _pressed, _travel > 0)) exit;
if (weapon == PlayerWeapon.Dagger) {
    // A tap at the end of a stab can start the next one without a neutral frame.
    attack_buffer = max(0, attack_buffer - _dt_ms);
    if (_pressed && requested_weapon == weapon) {
        attack_buffer = loadout[PlayerWeapon.Dagger].buffer_ms;
    }
    if (!attacking && attack_buffer > 0) {
        attacking = true;
        attack_buffer = 0;
        attack_hit_targets = [];
    }
}

var _locomotion = _moving ? _sprites.run : _sprites.idle;
var _was_turning = sprite_index == _previous_sprites.turn;
var _changed_facing = facing != _previous_facing;
var _cancel_turn = _stop_now || (_sprites.vertical ? _cancel_y : _cancel_x);
var _can_turn = !attacking && !_cancel_turn;
var _start_turn = _can_turn && _changed_facing && _sprites.vertical == _previous_sprites.vertical;
var _turning = _start_turn || (_can_turn && !_changed_facing && _was_turning);
var _sprite = attacking ? _sprites.attack : (_turning ? _sprites.turn : _locomotion);

if (sprite_index != _sprite || _start_turn) {
    var _first_frame = 0;
    if (_start_turn && _was_turning) {
        // Match the opposite pose even if the turn sprites have different frame counts.
        var _old_progress = (floor(image_index) + 0.5) / max(1, image_number);
        var _new_count = max(1, sprite_get_number(_sprite));
        _first_frame = clamp(floor((1 - _old_progress) * _new_count), 0, _new_count - 1);
    }
    sprite_index = _sprite;
    image_index = _first_frame;
} else if ((attacking || _turning) && sprite_get_speed(_sprite) <= 0) {
    // A one-shot with a paused timeline still has to release control.
    event_perform(ev_other, ev_animation_end);
}


if (attacking && sprite_index == _sprites.attack) {
    attack_check_hits();
}

// All action timers are in seconds. Input and the dash keep real time during focus.
enum BootMode { Walk, Focus, Kick }
enum BootFrame { Equip = 0, Idle = 10, Run = 14, Spent = 22, Jog = 26, Ready = 34, Focus = 40, Kick = 42 }

function world_rate() {
    if (!instance_exists(obj_player)) return 1;
    if (obj_player.boot_pause > 0) return 0;
    if (obj_player.boot_mode == BootMode.Focus) return 0.12;
    if (obj_player.boot_mode == BootMode.Kick) return 0.30;
    return 1;
}

function world_dt() {
    return min(delta_time * 0.000001, 0.05) * world_rate();
}

function boot_init() {
    boot_sprites = [spr_boot_side, spr_boot_side, spr_boot_down, spr_boot_up];
    boot_progress = 0;
    boot_mode = BootMode.Walk;
    boot_clock = 0;
    boot_delay = 0;
    boot_pause = 0;
    boot_hit = 0;
    boot_hit_x = x;
    boot_hit_y = y;
    boot_range = 435;
    boot_reach = 32;
    boot_target = noone;
    boot_targets = [];
    boot_overlay = -1;
    boot_smoke = [];
    boot_trail = [];
    boot_stride = 0;
    boot_distance = 0;
    boot_next_trail = 0;
    boot_dx = 0;
    boot_dy = 0;
    boot_duration = 0;
    boot_length = 0;
    boot_contact = false;
}

function boot_pose(_frame) {
    sprite_index = boot_sprites[facing];
    image_speed = 0;
    image_xscale = facing == PlayerFacing.Left ? -player_scale : player_scale;
    image_index = _frame;
}

// Both accessories must pass through the bare pose. A new key reverses the
// current gesture from its existing frame without ever equipping both.
function equipment_step(_dt) {
    if (boot_progress > 0 && requested_weapon != PlayerWeapon.Boots) {
        move_velocity_x = 0;
        move_velocity_y = 0;
        boot_progress = max(0, boot_progress - _dt / 0.46);
        boot_pose(min(9, floor(boot_progress * 10)));
        if (boot_progress <= 0) {
            weapon = PlayerWeapon.Dagger;
            image_speed = 1;
            sprite_index = facing_sprites[facing].idle;
            image_index = 0;
        }
        return true;
    }
    if (hat_step(_dt)) return true;
    if (requested_weapon == PlayerWeapon.Boots && boot_progress < 1) {
        // The last hat frame has finished before either boot comes out.
        weapon = PlayerWeapon.Dagger;
        move_velocity_x = 0;
        move_velocity_y = 0;
        attack_buffer = 0;
        boot_progress = min(1, boot_progress + _dt / 0.46);
        boot_pose(min(9, floor(boot_progress * 10)));
        if (boot_progress < 1) return true;
    }
    if (weapon != requested_weapon) {
        weapon = requested_weapon;
        attack_buffer = 0;
        image_speed = 1;
        boot_clock = 0;
    }
    return false;
}

function boot_walk(_moving, _dt) {
    boot_clock += _dt;
    if (boot_delay > 0 && boot_delay <= 0.30) {
        boot_pose(BootFrame.Ready + clamp(floor((0.30 - boot_delay) * 20), 0, 5));
    } else if (boot_delay > 0) {
        boot_pose(_moving ? BootFrame.Jog + floor(boot_clock * 15) mod 8
            : BootFrame.Spent + floor(boot_clock * 5) mod 4);
    } else {
        boot_pose(_moving ? BootFrame.Run + floor(boot_clock * 25) mod 8
            : BootFrame.Idle + floor(boot_clock * 6) mod 4);
    }
}

function boot_face(_dx, _dy) {
    if (abs(_dx) >= abs(_dy)) facing = _dx < 0 ? PlayerFacing.Left : PlayerFacing.Right;
    else facing = _dy < 0 ? PlayerFacing.Up : PlayerFacing.Down;
}

function boot_unfocus() {
    boot_mode = BootMode.Walk;
    boot_target = noone;
    boot_targets = [];
    boot_clock = 0;
}

// Look for a free corridor wide enough for the player's foot mask.
function boot_acquire(_ax, _ay) {
    boot_targets = [];
    var _nearest = noone;
    var _best = infinity;
    with (obj_enemy) {
        if (hit_points <= 0) continue;
        var _dist = point_distance(other.x, other.y, x, y);
        if (_dist > other.boot_range) continue;
        if (collision_line(other.x, other.y, x, y, obj_collisor, false, true) != noone) continue;
        // Against an arena edge we only need space up to the kicking foot.
        var _part = max(0, 1 - (other.boot_reach - 1) / max(1, _dist));
        var _tx = lerp(other.x, x, _part), _ty = lerp(other.y, y, _part);
        var _blocked = false;
        with (other) {
            var _steps = max(1, ceil(_dist / 6));
            for (var _s = 1; _s <= _steps; _s++) {
                if (place_meeting(lerp(x, _tx, _s / _steps), lerp(y, _ty, _s / _steps), obj_collisor)) {
                    _blocked = true;
                    break;
                }
            }
        }
        if (_blocked) continue;
        array_push(other.boot_targets, id);
        if (_dist < _best) {
            _nearest = id;
            _best = _dist;
        }
    }
    if (!array_contains(boot_targets, boot_target)) boot_target = _nearest;
    if (boot_target == noone) return false;
    if (_ax != 0 || _ay != 0) {
        var _pick = boot_target;
        _best = infinity;
        for (var _i = 0; _i < array_length(boot_targets); _i++) {
            var _e = boot_targets[_i];
            if (_e == boot_target) continue;
            var _dx = _e.x - boot_target.x, _dy = _e.y - boot_target.y;
            var _along = _dx * _ax + _dy * _ay;
            if (_along <= 0) continue;
            var _score = _along + 2.1 * abs(_dx * _ay - _dy * _ax);
            if (_score < _best) {
                _best = _score;
                _pick = _e;
            }
        }
        boot_target = _pick;
    }
    boot_face(boot_target.x - x, boot_target.y - y);
    return true;
}

function boot_launch() {
    boot_mode = BootMode.Kick;
    boot_clock = 0;
    boot_next_trail = 1;
    var _distance = point_distance(x, y, boot_target.x, boot_target.y);
    boot_dx = _distance > 0 ? (boot_target.x - x) / _distance : 1;
    boot_dy = _distance > 0 ? (boot_target.y - y) / _distance : 0;
    boot_length = _distance + 108;
    boot_duration = clamp(boot_length / 2250, 0.16, 0.24);
    boot_distance = 0;
    boot_contact = false;
    boot_targets = [];
    boot_pose(BootFrame.Kick);
}

function boot_dash(_dt, _left, _top, _right, _bottom) {
    if (boot_pause > 0) return;
    boot_clock += _dt;
    boot_pose(BootFrame.Kick + floor(boot_clock / boot_duration * 8) mod 6);
    var _goal = boot_length * min(1, boot_clock / boot_duration);
    var _stop = false;
    // Sweep the entire segment, including the first pixel for point-blank hits.
    repeat (ceil(_goal - boot_distance) + 1) {
        if (!boot_contact && instance_exists(boot_target) && boot_target.hit_points > 0
            && point_distance(x, y, boot_target.x, boot_target.y) < boot_reach) {
            boot_contact = true;
            boot_hit_x = boot_target.x;
            boot_hit_y = boot_target.y;
            var _hit = { damage: irandom_range(3, 10), critical: false };
            boot_target.take_hit(_hit, point_direction(0, 0, boot_dx, boot_dy), 1.35);
            boot_pause = 0.064;
            boot_hit = 0.24;
            break;
        }
        if (boot_distance >= _goal) break;
        var _step = min(1, _goal - boot_distance);
        var _nx = x + boot_dx * _step, _ny = y + boot_dy * _step;
        if (_nx < _left || _nx > _right || _ny < _top || _ny > _bottom
            || move_collision_step(boot_dx * _step, boot_dy * _step)) {
            _stop = true;
            break;
        }
        boot_distance += _step;
        if (boot_distance >= boot_next_trail) {
            boot_next_trail += 22;
            array_push(boot_trail, {px:x, py:y, sprite:sprite_index, frame:image_index, sx:image_xscale, age:0});
        }
    }
    if (boot_pause <= 0 && (_stop || boot_distance >= boot_length - 0.001)) {
        boot_unfocus();
        boot_delay = 2;
        boot_pose(BootFrame.Spent);
    }
}

// True consumes movement and the normal attack input for this frame.
function boot_controls(_dt, _pressed) {
    var _first = boot_mode != BootMode.Focus;
    if (_first && (!_pressed || boot_delay > 0)) return false;
    var _ax = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
    var _ay = keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up);
    if (mouse_check_button_pressed(mb_right) || requested_weapon != weapon
        || !boot_acquire(_first ? 0 : _ax, _first ? 0 : _ay)) {
        boot_unfocus();
        return false;
    }
    if (_first) {
        boot_mode = BootMode.Focus;
        boot_clock = 0;
        move_velocity_x = 0;
        move_velocity_y = 0;
    }
    boot_clock += _dt;
    boot_pose(BootFrame.Focus + floor(boot_clock * 6) mod 2);
    if (!_first && _pressed) boot_launch();
    return true;
}

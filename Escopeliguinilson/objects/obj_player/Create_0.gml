// Movement is measured in room pixels per second.
move_speed = 405;
step_distance = 0;
step_side = 1;
foot_dust = [];
move_velocity_x = 0;
move_velocity_y = 0;
enum PlayerFacing {
    Right,
    Left,
    Down,
    Up
}

facing = PlayerFacing.Right;
var _side = { idle: spr_player_idle, run: spr_player_run,
    attack: spr_player_attack, turn: spr_player_turn, vertical: false };
facing_sprites = [
    _side,
    _side,
    { idle: spr_player_idle_down, run: spr_player_run_down,
        attack: spr_player_attack_down, turn: spr_player_turn_down, vertical: true },
    { idle: spr_player_idle_up, run: spr_player_run_up,
        attack: spr_player_attack_up, turn: spr_player_turn_up, vertical: true }
];
player_scale = abs(image_xscale);

attacking = false;
image_speed = 1;
attack_buffer = 0;
attack_hit_targets = [];
loadout = combat_loadout();
next_roll = undefined;
last_hit = undefined;
debug_invulnerable = false;

boot_init();
weapon = PlayerWeapon.Dagger;
requested_weapon = weapon;
hat_poses = [spr_magic_equip_side, spr_magic_equip_side, spr_magic_equip_down, spr_magic_equip_up];
cast_poses = [spr_magic_cast_side, spr_magic_cast_side, spr_magic_cast_down, spr_magic_cast_up];
moving_cast_poses = [spr_magic_move_side, spr_magic_move_side, spr_magic_move_down, spr_magic_move_up];
hat_progress = 0;
magic_cooldown = 0;
cast_elapsed = 0;
cast_released = false;

// Play the same poses backward to remove the hat. A changed selection can reverse mid-gesture.
hat_step = function(_dt) {
    var _target = requested_weapon == PlayerWeapon.Magic ? 1 : 0;
    if (hat_progress == _target) return false;
    move_velocity_x = 0;
    move_velocity_y = 0;
    image_speed = 0;
    attack_buffer = 0;
    sprite_index = hat_poses[facing];
    var _rate = max(1, sprite_get_speed(sprite_index)) / image_number;
    hat_progress = clamp(hat_progress + sign(_target - hat_progress) * _rate * _dt, 0, 1);
    image_index = min(image_number - 1, floor(hat_progress * image_number));
    if (hat_progress != _target) return true;
    sprite_index = facing_sprites[facing].idle;
    image_index = 0;
    image_speed = 1;
    return false;
};

cast_step = function(_dt, _pressed, _moving) {
    if (!attacking) {
        if (!_pressed || magic_cooldown > 0) return false;
        attacking = true;
        magic_cooldown = loadout[PlayerWeapon.Magic].cooldown;
        cast_elapsed = 0;
        cast_released = false;
        image_speed = 0;
        image_index = 0;
    }
    sprite_index = _moving ? moving_cast_poses[facing] : cast_poses[facing];
    cast_elapsed += _dt * max(1, sprite_get_speed(sprite_index));
    if (!cast_released && cast_elapsed >= min(3, image_number - 1)) {
        cast_released = true;
        static _angles = [0, 180, 270, 90];
        var _magic = loadout[PlayerWeapon.Magic];
        var _spread = _magic.spread;
        for (var _i = 0; _i < array_length(_spread); _i++) {
            var _shot = _spread[_i];
            var _offset = _shot.offset * (_shot.wild ? choose(-1, 1) : 1);
            var _angle = _angles[facing] + _offset;
            // The long trails pass behind the caster without covering the face.
            var _bolt = instance_create_depth(x, y - 6 * player_scale, depth + 1, obj_magic_bolt);
            _bolt.caster = id;
            _bolt.missile = _magic;
            _bolt.vx = dcos(_angle);
            _bolt.vy = -dsin(_angle);
            _bolt.random_bounce = _shot.wild;
            _bolt.bolt_speed = _magic.bolt_speed;
            _bolt.wall_limit = _magic.wall_limit;
            _bolt.blast_radius = _magic.blast_radius;
            // Trace from the body to the hands so close targets and nearby walls still count.
            if (_bolt.wall_at(_bolt.x, _bolt.y)) _bolt.y = y;
            _bolt.advance_bolt((facing == PlayerFacing.Down ? 6 : 12) * player_scale);
        }
    }
    if (cast_elapsed >= image_number) {
        attacking = false;
        sprite_index = _moving ? facing_sprites[facing].run : facing_sprites[facing].idle;
        image_index = 0;
        image_speed = 1;
    } else {
        image_index = floor(cast_elapsed);
    }
    return true;
};

// Match the brim to the head bob in the normal 16x16 sprites.
draw_magic_hat = function(_x, _y, _sx, _sy, _angle) {
    if (weapon != PlayerWeapon.Magic || hearts == 0
        || sprite_index == cast_poses[facing] || sprite_index == moving_cast_poses[facing] || sprite_index == hat_poses[facing]) return;
    static _run = [0,1,0,-1,0,1,0,-1];
    static _turn = [[0,1,1,0,-1,0], [0,1,1,0,-1,0], [0,-1,0,0,1,0], [0,1,0,0,-1,0]];
    var _pose = facing_sprites[facing];
    var _frame = floor(image_index);
    var _bob = 0;
    if (sprite_index == _pose.run) {
        _bob = _run[_frame mod 8];
        if (!_pose.vertical && _frame == 6) _bob = 1;
    } else if (sprite_index == _pose.turn) {
        _bob = _turn[facing][_frame mod 6];
    } else if (_frame == 2 || (!_pose.vertical && _frame == 3)) {
        _bob = -1;
    }
    var _rise = (11 - _bob) * _sy;
    var _hat = facing == PlayerFacing.Up ? spr_magic_hat_back : spr_magic_hat;
    var _glint = floor(heart_time * 9) mod sprite_get_number(_hat);
    draw_sprite_ext(_hat, _glint, round(_x - dsin(_angle) * _rise),
        round(_y - dcos(_angle) * _rise), _sx, _sy, _angle, c_white, image_alpha);
};

attack_check_hits = function() {
    var _player = id;
    var _frame = floor(image_index);
    var _side = facing == PlayerFacing.Right || facing == PlayerFacing.Left;
    if (_frame < 1 || _frame > (_side ? 5 : 4)) {
        return;
    }

    var _scale_x = abs(image_xscale);
    var _scale_y = abs(image_yscale);
    var _left;
    var _right;
    var _top;
    var _bottom;
    var _direction;

    if (_side) {
        var _forward = _player.facing == PlayerFacing.Right ? 1 : -1;
        var _dagger = _player.loadout[PlayerWeapon.Dagger];
        var _reach = _frame >= 4 ? _dagger.side.extended : _dagger.side.reach;
        var _inside = _player.x + _forward * _dagger.side.start * _scale_x;
        var _tip = _player.x + _forward * _reach * _scale_x;
        _left = min(_inside, _tip);
        _right = max(_inside, _tip);
        _top = _player.y + (_dagger.side.centre_y - _dagger.side.half_width) * _scale_y;
        _bottom = _player.y + (_dagger.side.centre_y + _dagger.side.half_width) * _scale_y;
        _direction = _forward == 1 ? 0 : 180;
    } else {
        var _up = _player.facing == PlayerFacing.Up;
        var _vertical = _player.loadout[PlayerWeapon.Dagger].vertical;
        _left = _player.x - _vertical.half_width * _scale_x;
        _right = _player.x + _vertical.half_width * _scale_x;
        _top = _player.y - (_up ? _vertical.up_end : -_vertical.down_start) * _scale_y;
        _bottom = _player.y + (_up ? -_vertical.up_start : _vertical.down_end) * _scale_y;
        _direction = _up ? 90 : 270;
    }

    var _forward_x = lengthdir_x(1, _direction);
    var _forward_y = lengthdir_y(1, _direction);
    with (obj_enemy) {
        if (hit_points <= 0 || array_contains(_player.attack_hit_targets, id)
                || (x - _player.x) * _forward_x + (y - _player.y) * _forward_y < -0.001) {
            continue;
        }

        // The running sprite uses a foot mask for walls. The dagger can hit the torso too.
        var _body_x = 4 * abs(image_xscale);
        var _contact_left = max(_left, x - _body_x);
        var _contact_right = min(_right, x + _body_x);
        var _contact_top = max(_top, y - 5 * abs(image_yscale));
        var _contact_bottom = min(_bottom, y + 6 * abs(image_yscale));
        if (_contact_left > _contact_right || _contact_top > _contact_bottom) {
            continue;
        }

        var _contact_x = clamp(_player.x, _contact_left, _contact_right);
        var _contact_y = clamp(_player.y - 4 * abs(_player.image_yscale), _contact_top, _contact_bottom);
        if (collision_line(_player.x, _player.y, _contact_x, _contact_y, obj_collisor, false, true) != noone) {
            continue;
        }

        _player.attack_hit_targets = array_concat(_player.attack_hit_targets, [id]);
        var _push = (x == _player.x && y == _player.y)
            ? _direction : point_direction(_player.x, _player.y, x, y);
        combat_player_hit(_player, id, _player.loadout[PlayerWeapon.Dagger], _push);
    }
};

// Each substep is at most one pixel. Keep the last safe fraction at contact.
move_collision_step = function(_dx, _dy) {
    if (!place_meeting(x + _dx, y + _dy, obj_collisor)) {
        x += _dx;
        y += _dy;
        return false;
    }

    var _free = 0;
    var _blocked = 1;
    repeat (4) {
        var _part = (_free + _blocked) * 0.5;
        if (place_meeting(x + _dx * _part, y + _dy * _part, obj_collisor)) {
            _blocked = _part;
        } else {
            _free = _part;
        }
    }
    x += _dx * _free;
    y += _dy * _free;
    return true;
};

// Hit reaction distances are in room pixels and times are in seconds.
hit_knockback_distance = 84;
hit_knockback_duration = 0.19;
defeat_knockback_distance = 108;
defeat_knockback_duration = 0.44;
hit_protection_duration = 0.65;
hurt_remaining = 0;
hurt_flash = 0;
hurt_immunity = 0;
hurt_push_x = 0;
hurt_push_y = 0;

max_hearts = 5;
hearts = max_hearts;
low_health_time = 0;
heart_time = 0;
var _drain_fps = sprite_get_speed(spr_heart_drain);
if (sprite_get_speed_type(spr_heart_drain) == spritespeed_framespergameframe) {
    _drain_fps *= game_get_speed(gamespeed_fps);
}
heart_drain_duration = _drain_fps > 0 ? sprite_get_number(spr_heart_drain) / _drain_fps : 0;
heart_drain_remaining = array_create(max_hearts, 0);
defeat_remaining = 0;

take_enemy_hit = function(_direction) {
    if (debug_invulnerable || boot_mode == BootMode.Kick || hearts <= 0
        || hurt_immunity > 0 || hurt_remaining > 0) {
        return;
    }

    if (boot_mode == BootMode.Focus) boot_unfocus();
    hearts--;
    heart_drain_remaining[hearts] = heart_drain_duration;
    hurt_remaining = hearts == 0 ? defeat_knockback_duration : hit_knockback_duration;
    hurt_flash = 0.085;
    hurt_immunity = hit_protection_duration;
    hurt_push_x = lengthdir_x(1, _direction);
    hurt_push_y = lengthdir_y(1, _direction);
    move_velocity_x = 0;
    move_velocity_y = 0;
    attacking = false;
    attack_buffer = 0;
    attack_hit_targets = [];

    if (sprite_index == cast_poses[facing] || sprite_index == moving_cast_poses[facing]) {
        sprite_index = facing_sprites[facing].idle;
        image_index = 0;
    }
    if (hearts == 0) {
        defeat_remaining = max(heart_drain_duration, defeat_knockback_duration) + 0.22;
        sprite_index = spr_player_death;
        image_index = 0;
        image_speed = 1;
    } else {
        image_speed = 0;
    }
};

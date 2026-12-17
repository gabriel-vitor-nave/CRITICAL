enemy_can_move = function(_dx, _dy) {
    var _next_x = x + _dx;
    var _next_y = y + _dy;
    return _next_x >= 0 && _next_x < room_width
        && _next_y >= 0 && _next_y < room_height
        && !place_meeting(_next_x, _next_y, obj_collisor);
};

hit_points = max_health;
health_trail = hit_points;
bar_height_offset = 8;

// The digit frames are 0..9 and slash. Centre by glyph advance, including narrow ones.
refresh_health_label = function() {
    static _advance = [10,8,10,10,10,10,10,10,10,10,8];
    var _text = string(hit_points) + "/" + string(max_health);
    var _count = string_length(_text);
    health_digits = array_create(_count);
    health_width = 0;
    for (var _i = 0; _i < _count; _i++) {
        var _glyph = string_byte_at(_text, _i + 1) - 48;
        if (_glyph == -1) _glyph = 10;
        var _width = _advance[_glyph];
        health_digits[_i] = { frame: _glyph, centre: health_width + round(_width / 2) };
        health_width += _width;
    }
};
refresh_health_label();
hurt_remaining = 0;
hurt_duration = 0;
hurt_flash = 0;
hurt_push_x = 0;
hurt_push_y = 0;
hurt_at_wall = false;

recent_popup = noone;
hurt_distance = 0;
take_hit = function(_hit, _direction, _push_scale = 1) {
    var _damage = _hit.damage;
    if (hit_points <= 0 || _damage <= 0) {
        return;
    }

    var _popup = instance_create_depth(x, y - bar_height_offset * abs(image_yscale), -100, obj_damage_number);
    _popup.amount = _damage;
    _popup.is_critical = _hit.critical;
    // Spread near-simultaneous impacts on this target without a global popup search.
    if (instance_exists(recent_popup) && recent_popup.age < 0.18) {
        _popup.lane = (recent_popup.lane + 1) mod 5;
    }
    recent_popup = _popup;
    if (_hit.critical || _push_scale > 1) {
        _popup.impact_y = y;
        _popup.impact_angle = _direction;
    }
    hurt_distance = max(0, knockback_distance) * _push_scale;
    hit_points = max(0, hit_points - _damage);
    refresh_health_label();
    hurt_duration = max(0.06, knockback_duration);
    hurt_remaining = hurt_duration;
    hurt_flash = 0.085;
    hurt_push_x = lengthdir_x(1, _direction);
    hurt_push_y = lengthdir_y(1, _direction);
    hurt_at_wall = false;
    image_speed = 0;
};

// Return the time left for this enemy after recoil. Both deaths use the spawn smoke.
enemy_recover = function(_dt) {
    hurt_flash = max(0, hurt_flash - _dt);
    // The red fill follows HP immediately. The lighter strip marks the last hit.
    if (hurt_flash <= 0) health_trail = max(hit_points, health_trail - 19 * _dt);

    if (hurt_remaining > 0) {
        var _hurt_dt = min(hurt_remaining, _dt);
        var _before = hurt_remaining / hurt_duration;
        hurt_remaining = max(0, hurt_remaining - _hurt_dt);
        var _after = hurt_remaining / hurt_duration;

        // Use an ease-out curve so the configured distance is reached smoothly.
        var _push = hurt_distance * (sqr(_before) - sqr(_after));
        if (!hurt_at_wall && _push > 0) {
            var _push_steps = ceil(_push);
            var _push_x = hurt_push_x * _push / _push_steps;
            var _push_y = hurt_push_y * _push / _push_steps;
            repeat (_push_steps) {
                if (!enemy_can_move(_push_x, _push_y)) {
                    hurt_at_wall = true;
                    break;
                }
                x += _push_x;
                y += _push_y;
            }
        }

        if (hurt_remaining > 0) {
            return 0;
        }
        if (hit_points <= 0) {
            var _smoke = instance_create_depth(x, y, depth - 1, obj_kuo_toa_smoke);
            _smoke.image_xscale = abs(image_xscale);
            _smoke.image_yscale = abs(image_yscale);
            _smoke.image_index = 2;
            instance_destroy();
            return 0;
        }

        _dt -= _hurt_dt;
    }
    return _dt;
};

// Use the body sprite for the pivot so extended attack canvases don't shift the feet.
draw_enemy = function(_x, _y, _body, _facing, _stretch_x = 1, _stretch_y = 1) {
    var _angle = image_angle;

    if (hurt_remaining > 0) {
        var _impact = hurt_remaining / hurt_duration;
        var _recoil = _impact * dcos(250 * (1 - _impact));
        _stretch_x += 0.24 * _recoil;
        _stretch_y -= 0.27 * _recoil;
        _angle -= 18 * hurt_push_x * _impact;
    }

    // Pin the feet while the visible body recoils. Keep the wall mask unchanged.
    var _feet = (sprite_get_height(_body) - sprite_get_yoffset(_body)) * image_yscale;
    var _draw_x = _x + lengthdir_x(_feet, image_angle - 90)
        - lengthdir_x(_feet * _stretch_y, _angle - 90);
    var _draw_y = _y + lengthdir_y(_feet, image_angle - 90)
        - lengthdir_y(_feet * _stretch_y, _angle - 90);

    // Outline the exact animated pose, including recoil and mirrored attacks.
    if (instance_exists(obj_player) && obj_player.boot_mode == BootMode.Focus
        && obj_player.boot_target == id) {
        var _prev_fog = gpu_get_fog();
        gpu_set_fog(true, #FFDE42, 0, 1);
        for (var _i = 0; _i < 8; _i++) {
            draw_sprite_ext(sprite_index, image_index,
                _draw_x + round(3 * dcos(_i * 45)), _draw_y + round(3 * dsin(_i * 45)),
                image_xscale * _facing * _stretch_x, image_yscale * _stretch_y,
                _angle, c_white, image_alpha);
        }
        gpu_set_fog(_prev_fog);
    }

    var _fog;
    if (hurt_flash > 0) {
        _fog = gpu_get_fog();
        gpu_set_fog(true, c_white, 0, 1);
    }

    draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y,
        image_xscale * _facing * _stretch_x, image_yscale * _stretch_y,
        _angle, image_blend, image_alpha);

    if (hurt_flash > 0) {
        gpu_set_fog(_fog);
    }
};

// Interpolate between the two sloped edges so both halves show the same HP fraction.
draw_health_band = function(_cx, _top, _wide, _narrow, _height, _ratio, _colour, _alpha = 1) {
    if (_ratio <= 0) return;
    var _end = 2 * _ratio - 1;
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_colour(_cx - _narrow, _top, _colour, _alpha);
    draw_vertex_colour(_cx - _wide, _top + _height, _colour, _alpha);
    draw_vertex_colour(_cx + _narrow * _end, _top, _colour, _alpha);
    draw_vertex_colour(_cx + _wide * _end, _top + _height, _colour, _alpha);
    draw_primitive_end();
};

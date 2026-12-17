function boot_effect_step(_real_dt, _dt) {
    boot_hit = max(0, boot_hit - _real_dt);
    boot_pause = max(0, boot_pause - _real_dt);
    var _rate = world_rate();
    with (obj_magic_burst) image_speed = base_rate * _rate;
    with (obj_kuo_toa_smoke) image_speed = _rate;
    for (var _i = array_length(boot_smoke) - 1; _i >= 0; _i--) {
        var _p = boot_smoke[_i];
        _p.age += _dt;
        if (_p.age >= _p.life) array_delete(boot_smoke, _i, 1);
    }
    for (var _i = array_length(boot_trail) - 1; _i >= 0; _i--) {
        var _p = boot_trail[_i];
        if (boot_pause <= 0) _p.age += _real_dt;
        if (_p.age >= 0.13) array_delete(boot_trail, _i, 1);
    }
}

// Keep the core continuous. Every other footfall also fills the sides of the cone.
function boot_emit(_from_x, _from_y, _travel) {
    var _ux = (x - _from_x) / _travel;
    var _uy = (y - _from_y) / _travel;
    boot_stride += _travel;
    while (boot_stride >= 16) {
        boot_stride -= 16;
        var _px = x - (boot_stride + 10) * _ux;
        var _py = y - (boot_stride + 10) * _uy;
        var _sides = step_side < 0 ? 1 : 0;
        for (var _j = -_sides; _j <= _sides; _j++) {
            var _spread = _j * 185 + step_side * 10;
            array_push(boot_smoke, {
                px:_px, py:_py, vx:-_ux * 70 - _uy * _spread, vy:-_uy * 70 + _ux * _spread - 30,
                age:0, life:_j == 0 ? 0.215 : 0.18, flip:step_side, edge:_j != 0
            });
        }
        step_side = -step_side;
    }
}

function boot_draw_trail() {
    if (array_length(boot_smoke) == 0 && array_length(boot_trail) == 0) return;
    gpu_push_state();
    gpu_set_texfilter(false);
    for (var _i = 0; _i < array_length(boot_smoke); _i++) {
        var _p = boot_smoke[_i];
        var _t = _p.age / _p.life;
        var _size = (2.4 + 4.8 * _t) * (_p.edge ? 0.79 : 1);
        var _px = round(_p.px + _p.vx * _p.age);
        var _py = round(_p.py + _p.vy * _p.age);
        draw_sprite_ext(spr_boot_smoke, floor(_t * sprite_get_number(spr_boot_smoke)),
            _px, _py, _p.flip * _size, _size, 0, _p.edge ? #FFF0D5 : c_white, (1 - sqr(_t)) * 0.8);
    }
    for (var _i = 0; _i < array_length(boot_trail); _i++) {
        var _p = boot_trail[_i];
        var _fade = 1 - _p.age / 0.13;
        draw_sprite_ext(_p.sprite, _p.frame, _p.px, _p.py, _p.sx, player_scale, 0, #FFDC82, _fade * 0.56);
        for (var _j = -1; _j <= 1; _j++) {
            var _px = _p.px - _j * boot_dy * 18;
            var _py = _p.py - 24 + _j * boot_dx * 18;
            draw_line_width_colour(_px, _py, _px + boot_dx * 24, _py + boot_dy * 24,
                max(1, _fade * (_j == 0 ? 7 : 3)), #E79932, #FFF9B4);
        }
    }
    gpu_pop_state();
}

// Erase only alpha from the darkened copy. Overlapping circles can never
// darken each other and the full-resolution world underneath stays sharp.
function boot_window(_cx, _cy, _radius) {
    draw_circle(_cx, _cy, _radius, false);
    draw_primitive_begin(pr_trianglestrip);
    for (var _n = 0; _n <= 32; _n++) {
        var _dx = dcos(_n * 11.25) * _radius;
        var _dy = dsin(_n * 11.25) * _radius;
        draw_vertex_colour(_cx + _dx * 0.97, _cy + _dy * 0.97, c_white, 1);
        draw_vertex_colour(_cx + _dx * 1.56, _cy + _dy * 1.56, c_white, 0);
    }
    draw_primitive_end();
}

function boot_focus_draw(_gw, _gh, _ox, _oy, _sx, _sy) {
    if (!instance_exists(boot_target)) return;
    var _w = ceil(_gw / 4), _h = ceil(_gh / 4);
    if (!surface_exists(boot_overlay)) boot_overlay = surface_create(_w, _h);
    if (surface_exists(boot_overlay)) {
        if (surface_get_width(boot_overlay) != _w || surface_get_height(boot_overlay) != _h) {
            surface_resize(boot_overlay, _w, _h);
        }
        surface_set_target(boot_overlay);
        draw_clear_alpha(#0C0B20, 1);
        gpu_set_texfilter(true);
        // A four-tap box filter at quarter resolution keeps the blur inexpensive.
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_zero, bm_one);
        for (var _i = 0; _i < 4; _i++) {
            var _dx = (_i mod 2) * 0.8 - 0.4;
            var _dy = (_i div 2) * 0.8 - 0.4;
            draw_surface_stretched_ext(application_surface, _dx - 1, _dy - 1, _w + 2, _h + 2,
                #464057, 1 / (_i + 1));
        }
        gpu_set_blendmode_ext_sepalpha(bm_zero, bm_one, bm_zero, bm_inv_src_alpha);
        for (var _i = 0; _i < array_length(boot_targets); _i++) {
            var _e = boot_targets[_i];
            if (!instance_exists(_e)) continue;
            boot_window((_e.x - _ox) * _sx * _w / _gw, (_e.y - _oy) * _sy * _h / _gh,
                51 * _sx * _w / _gw);
        }
        surface_reset_target();
        gpu_set_blendmode(bm_normal);
        draw_surface_stretched(boot_overlay, 0, 0, _gw, _gh);
    }
    var _cx = round((boot_target.x - _ox) * _sx);
    var _cy = round((boot_target.y - _oy) * _sy);
    var _radius = (49 + 1.5 * sin(boot_clock * 8)) * _sx;
    for (var _pass = 0; _pass < 2; _pass++) {
        var _width = _pass == 0 ? 7 : 4;
        draw_set_colour(_pass == 0 ? #41253B : #FFE04D);
        draw_primitive_begin(pr_trianglestrip);
        for (var _j = 0; _j <= 64; _j++) {
            var _u = dcos(_j * 5.625), _v = dsin(_j * 5.625);
            draw_vertex(_cx + _u * (_radius - _width * 0.5), _cy + _v * (_radius - _width * 0.5));
            draw_vertex(_cx + _u * (_radius + _width * 0.5), _cy + _v * (_radius + _width * 0.5));
        }
        draw_primitive_end();
        for (var _j = 0; _j < 4; _j++) {
            var _u = dcos(_j * 90), _v = dsin(_j * 90);
            draw_line_width(_cx + _u * (_radius - 12), _cy + _v * (_radius - 12),
                _cx + _u * (_radius + 6), _cy + _v * (_radius + 6), _width);
        }
    }
    draw_set_colour(#FFF7BA);
    draw_rectangle(_cx - 2, _cy - 2, _cx + 2, _cy + 2, false);
}

function boot_impact_draw(_gw, _gh, _cx, _cy) {
    var _t = 1 - boot_hit / 0.24;
    var _shake = sqr(1 - _t) * 14;
    // The room fills the camera. Overscan the world copy to shake even at its limits.
    draw_surface_stretched(application_surface, -15 + round(_shake * cos(_t * 53)),
        -15 + round(_shake * sin(_t * 72)), _gw + 30, _gh + 30);
    if (_t < 0.30) {
        draw_set_colour(_t < 0.105 ? c_white : c_black);
        draw_set_alpha(_t < 0.105 ? 0.88 : 0.78);
        draw_rectangle(0, 0, _gw, _gh, false);
    }
    draw_set_alpha(1 - _t);
    draw_set_colour(_t < 0.105 ? c_black : #FFF4A3);
    for (var _i = 0; _i < 14; _i++) {
        var _angle = _i * 360 / 14 + 11;
        var _near = 125 * _t;
        var _far = _near + (_i mod 2 == 0 ? 105 : 55) * (1 - _t);
        var _u = dcos(_angle), _v = dsin(_angle);
        var _px = _cx + _near * _u, _py = _cy + _near * _v;
        draw_triangle(_px - 5 * _v, _py + 5 * _u, _px + 5 * _v, _py - 5 * _u,
            _cx + _far * _u, _cy + _far * _v, false);
    }
}

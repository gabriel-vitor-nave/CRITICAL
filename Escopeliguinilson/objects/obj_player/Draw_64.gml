if (hearts == 1) {
    var _opacity = 0.18 * (0.5 - 0.5 * dcos(360 * low_health_time / 1.4));
    var _half_width = display_get_gui_width() * 0.5;
    var _half_height = display_get_gui_height() * 0.5;
    var _red = make_colour_rgb(255, 24, 56);
    var _feather_start = 0.65;
    var _feather_bands = 6;
    var _segments = 40;

    // Feather toward the center and extend the outer ring past the screen corners.
    for (var _band = 0; _band <= _feather_bands; _band++) {
        var _from = _band / _feather_bands;
        var _to = min(1, (_band + 1) / _feather_bands);
        var _inner_radius = lerp(_feather_start, 1, _from);
        var _outer_radius = _band < _feather_bands ? lerp(_feather_start, 1, _to) : 1.45;
        var _inner_alpha = _opacity * sqr(_from) * (3 - 2 * _from);
        var _outer_alpha = _opacity * sqr(_to) * (3 - 2 * _to);

        draw_primitive_begin(pr_trianglestrip);
        for (var _segment = 0; _segment <= _segments; _segment++) {
            var _angle = 360 * _segment / _segments;
            var _dx = dcos(_angle);
            var _dy = dsin(_angle);
            draw_vertex_colour(_half_width * (1 + _inner_radius * _dx),
                _half_height * (1 + _inner_radius * _dy), _red, _inner_alpha);
            draw_vertex_colour(_half_width * (1 + _outer_radius * _dx),
                _half_height * (1 + _outer_radius * _dy), _red, _outer_alpha);
        }
        draw_primitive_end();
    }
}

var _heart_alpha = boot_mode == BootMode.Focus ? 0.38 : 1;
var _scale = 4;
var _width = sprite_get_width(spr_heart_ui) * _scale;
var _margin = 20;
var _spacing = 14;
var _drain_frames = sprite_get_number(spr_heart_drain);

for (var _i = 0; _i < max_hearts; _i++) {
    var _heart_x = _margin + _i * (_width + _spacing);
    var _heart_y = _margin + round(4 * sin(heart_time * (2.6 + _i * 0.22) + _i * 2.1));
    if (_i < hearts) {
        draw_sprite_ext(spr_heart_ui, 0, _heart_x, _heart_y, _scale, _scale, 0, c_white, _heart_alpha);
    } else {
        var _progress = heart_drain_duration > 0 ? 1 - heart_drain_remaining[_i] / heart_drain_duration : 1;
        var _frame = min(_drain_frames - 1, floor(_progress * _drain_frames));
        draw_sprite_ext(spr_heart_drain, _frame, _heart_x, _heart_y, _scale, _scale, 0, c_white, _heart_alpha);
    }
}

var _cam = view_camera[0];
if (_cam == -1) exit;
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _t = age / lifetime;
var _fade = clamp((1 - _t) * 3, 0, 1);
var _x = (x - camera_get_view_x(_cam)) * _gw / camera_get_view_width(_cam);
var _y = (y - camera_get_view_y(_cam)) * _gh / camera_get_view_height(_cam);
if (lane > 0) {
    _x += (lane mod 2 == 0 ? 1 : -1) * (lane <= 2 ? 30 : 57);
    _y += lane <= 2 ? -14 : 10;
}
var _rise = 50 * _t * (2 - _t);
if (_y < 74) {
    _x += _x < _gw / 2 ? 61 : -61;
    _y += 45 - _rise;
} else {
    _y -= 54 + _rise;
}
_x = clamp(round(_x + drift * _t), 24, _gw - 24);
_y = clamp(round(_y), 16, _gh - 16);
if (_x < 458 && _y < 118) _y = 118;
var _filter = gpu_get_texfilter();
if (is_critical) {
    // Keep the accent local and readable even above a group of enemies.
    var _pop = clamp(age / 0.16, 0, 1);
    var _size = 1.22 + 0.34 * sqr(1 - _pop);
    var _space = round(9 * _size);
    gpu_set_texfilter(false);
    for (var _i = amount >= 10 ? 1 : 0; _i >= 0; _i--) {
        var _digit = _i == 1 ? amount div 10 : amount mod 10;
        var _cx = _x + (amount < 10 ? 0 : (_i == 1 ? -_space : _space));
        for (var _a = 0; _a < 360; _a += 90) {
            draw_sprite_ext(sprite_index, _digit, _cx + 2 * dcos(_a), _y + 2 * dsin(_a),
                _size, _size, 0, #512638, _fade);
        }
        draw_sprite_ext(sprite_index, _digit, _cx, _y, _size, _size, 0, #FFD351, _fade);
    }
    gpu_set_texfilter(_filter);
    exit;
}
var _gap = amount >= 10 ? (amount == 11 ? 8 : 9) : 0;
gpu_set_texfilter(true);
if (_gap > 0) {
    draw_sprite_ext(spr_digit_shadow, 0, _x - _gap, _y + 2, 1, 1, 0, c_white, _fade);
}
draw_sprite_ext(spr_digit_shadow, 0, _x + _gap, _y + 2, 1, 1, 0, c_white, _fade);
gpu_set_texfilter(false);
if (_gap > 0) {
    draw_sprite_ext(sprite_index, amount div 10, _x - _gap, _y, 1, 1, 0, c_white, _fade);
}
draw_sprite_ext(sprite_index, amount mod 10, _x + _gap, _y, 1, 1, 0, c_white, _fade);
gpu_set_texfilter(_filter);

var _cam = view_camera[0];
if (_cam == -1) exit;
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _t = age / lifetime;
var _fade = clamp((1 - _t) * 3, 0, 1);
var _x = (x - camera_get_view_x(_cam)) * _gw / camera_get_view_width(_cam);
var _y = (y - camera_get_view_y(_cam)) * _gh / camera_get_view_height(_cam);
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

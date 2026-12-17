if (world_rate() < 1 && instance_exists(obj_player) && obj_player.boot_mode == BootMode.Focus
    && !array_contains(obj_player.boot_targets, id)) exit;
// One GUI pixel per glyph pixel, independent of camera zoom and sprite scaling.
var _cam = view_camera[0];
if (_cam == -1) exit;
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _x = round((x - camera_get_view_x(_cam)) * _gw / camera_get_view_width(_cam));
var _y = round((y - camera_get_view_y(_cam)) * _gh / camera_get_view_height(_cam));
if (_x < 0 || _x >= _gw || _y < 0 || _y >= _gh) exit;

var _half = 46;
var _height = 4;
var _inset = 4;
_x = clamp(_x, _half + 4, _gw - _half - 4);
var _clearance = round(bar_height_offset * abs(image_yscale) * _gh / camera_get_view_height(_cam)) + 10;
var _top = _y - _clearance - _height;
var _label_gap = 11;
// Move the whole group under the enemy near the upper edge or the row of hearts.
var _min_top = (_x < 490 ? 104 : 0) + _label_gap + 10;
if (_top < _min_top) _top = _y + _clearance + _label_gap + 6;
_top = clamp(_top, _min_top, _gh - _height - 4);
var _label_y = _top - _label_gap;

// Draw every shadow first so adjacent digits stay white.
var _filter = gpu_get_texfilter();
var _tx = _x - round(health_width / 2);
gpu_set_texfilter(true);
for (var _i = 0; _i < array_length(health_digits); _i++) {
    var _digit = health_digits[_i];
    draw_sprite_ext(spr_digit_shadow, 0, _tx + _digit.centre, _label_y + 1, 0.5, 0.5, 0, c_white, 1);
}
gpu_set_texfilter(false);
for (var _i = 0; _i < array_length(health_digits); _i++) {
    var _digit = health_digits[_i];
    draw_sprite(spr_pixel_hp, _digit.frame, _tx + _digit.centre, _label_y);
}
gpu_set_texfilter(_filter);

var _top_half = _half - _inset;
draw_health_band(_x, _top, _half, _top_half, _height, 1, #542434);
if (health_trail > hit_points) {
    draw_health_band(_x, _top, _half, _top_half, _height, health_trail / max_health, #E4766D);
}
draw_health_band(_x, _top, _half, _top_half, _height, hit_points / max_health, #D52C40);
// Shade the lower half of the fill, last hit and empty track together.
draw_health_band(_x, _top + _height / 2, _half, _half - _inset / 2, _height / 2, 1, c_black, 0.27);

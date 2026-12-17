if (boot_mode != BootMode.Focus && boot_hit <= 0) exit;
var _cam = view_camera[0];
if (_cam == -1 || !surface_exists(application_surface)) exit;
var _gw = display_get_gui_width(), _gh = display_get_gui_height();
var _sx = _gw / camera_get_view_width(_cam), _sy = _gh / camera_get_view_height(_cam);
var _ox = camera_get_view_x(_cam), _oy = camera_get_view_y(_cam);
var _colour = draw_get_colour(), _alpha = draw_get_alpha();
gpu_push_state();
draw_set_colour(c_white);
draw_set_alpha(1);
if (boot_mode == BootMode.Focus) {
    boot_focus_draw(_gw, _gh, _ox, _oy, _sx, _sy);
} else {
    boot_impact_draw(_gw, _gh, (boot_hit_x - _ox) * _sx, (boot_hit_y - _oy) * _sy);
}
gpu_pop_state();
draw_set_colour(_colour);
draw_set_alpha(_alpha);

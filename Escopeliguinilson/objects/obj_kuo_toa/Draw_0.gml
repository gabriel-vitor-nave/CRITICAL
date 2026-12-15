// Two stretch peaks per animation cycle, one for each footfall.
var _stride = dcos(720 * image_index / max(1, image_number));
var _stretch_x = 1 - 0.02 * _stride;
var _stretch_y = 1 + 0.025 * _stride;
draw_enemy(x, y, sprite_index, charge_facing, _stretch_x, _stretch_y);

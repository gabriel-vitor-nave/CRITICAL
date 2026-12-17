// Two stretch peaks per animation cycle, one for each footfall.
var _stride = dcos(720 * image_index / max(1, image_number));
var _stretch_x = 1 - 0.02 * _stride;
var _stretch_y = 1 + 0.025 * _stride;
if (hurt_remaining <= 0) {
    if (kuo_state == KuoState.Windup) {
        var _load = 1 - state_left / windup_time;
        _stretch_x += 0.18 * _load;
        _stretch_y -= 0.23 * _load;
    } else if (kuo_state == KuoState.Burst) {
        _stretch_x += 0.08;
        _stretch_y -= 0.05;
    }
}
draw_enemy(x, y, sprite_index, charge_facing, _stretch_x, _stretch_y);

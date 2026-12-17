// Two stretch peaks per animation cycle, one for each footfall.
var _stride = dcos(720 * image_index / max(1, image_number));
var _stretch_x = 1 - 0.02 * _stride;
var _stretch_y = 1 + 0.025 * _stride;
if (hurt_remaining <= 0 && bite_remaining <= 0 && kuo_state == KuoState.Normal && state_left < kuo_config.cue_time) {
    // Anticipation changes only the drawing, never the collision mask or speed.
    var _load = 1 - state_left / kuo_config.cue_time;
    _stretch_x += 0.15 * _load;
    _stretch_y -= 0.17 * _load;
}
for (var _i = 0; _i < array_length(speed_trail); _i++) {
    var _sample = speed_trail[_i];
    var _fade = 1 - _sample.age / kuo_config.trail_time;
    if (_fade > 0) {
        draw_sprite_ext(_sample.pose, _sample.frame, _sample.px, _sample.py,
            image_xscale * _sample.face, image_yscale, 0, c_white, kuo_config.trail_alpha * _fade);
    }
    var _frame = floor(_sample.age * sprite_get_speed(spr_step_dust));
    if (_frame < sprite_get_number(spr_step_dust)) {
        draw_sprite_ext(spr_step_dust, _frame, _sample.px, _sample.py + 5 * image_yscale,
            _sample.face * 2, 2, 0, c_white, 0.56);
    }
}
draw_enemy(x, y, sprite_index, charge_facing, _stretch_x, _stretch_y);

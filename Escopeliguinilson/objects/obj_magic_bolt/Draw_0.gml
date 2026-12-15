// Draw solid grid cells so reflected trails stay connected without texture filtering.
var _color = draw_get_color();
var _len = array_length(trail_x);
var _alpha = draw_get_alpha();
// The tip stays bright. Older cells fade along the actual path, including bounces.
for (var _i = beam_cells; _i < trail_count; _i++) {
    var _idx = (trail_head - _i + _len) mod _len;
    var _px = trail_x[_idx], _py = trail_y[_idx];
    var _intensity = 1 - (_i - beam_cells) / fade_cells;
    draw_set_color($DF54AC);
    draw_set_alpha(0.55 * _intensity);
    draw_rectangle(_px - 2, _py - 2, _px + 3, _py + 3, false);
    draw_set_color($FCDBCB);
    draw_set_alpha(0.75 * _intensity);
    draw_rectangle(_px - 1, _py - 1, _px + 2, _py + 2, false);
}
draw_set_alpha(_alpha);
for (var _pass = 0; _pass < 2; _pass++) {
    for (var _i = 0; _i < min(beam_cells, trail_count); _i++) {
        var _idx = (trail_head - _i + _len) mod _len;
        var _px = trail_x[_idx];
        var _py = trail_y[_idx];
        var _r = _pass == 0 ? (_i < 2 ? 5 : 3) : 1;
        if (_pass == 0) draw_set_color(_i < beam_cells * 0.75 ? $DF54AC : $8A4276);
        else draw_set_color(_i < beam_cells * 0.5 ? c_white : $FCDBCB);
        draw_rectangle(_px - _r, _py - _r, _px + _r + 1, _py + _r + 1, false);
    }
}
// A tiny spark breaks away from each side of the beam.
for (var _j = 0; _j < 2; _j++) {
    var _offset = 9 + 28 * _j;
    if (trail_count <= _offset) break;
    var _idx = (trail_head - _offset + _len) mod _len;
    var _side = _j == 0 ? 1 : -1;
    var _gap = 6 + (floor((abs(xstart - x) + abs(ystart - y)) / 32) mod 3) * 2;
    var _px = trail_x[_idx] + round(_side * _gap * vy);
    var _py = trail_y[_idx] - round(_side * _gap * vx);
    draw_set_color(_j == 0 ? $FCDBCB : $DF54AC);
    draw_rectangle(_px, _py, _px + 3, _py + 3, false);
}
draw_set_color(_color);

// Stagger the shimmer by flight direction. Only this light uses additive blending.
if (trail_count > 0) {
    var _phase = floor(current_time * 0.001 * sprite_get_speed(spr_magic_light));
    var _frame = (_phase + round(6 + 3 * vx + 4 * vy)) mod sprite_get_number(spr_magic_light);
    gpu_push_state();
    gpu_set_texfilter(false);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_magic_light, _frame, trail_x[trail_head], trail_y[trail_head],
        cell, cell, 0, c_white, 1);
    gpu_pop_state();
}

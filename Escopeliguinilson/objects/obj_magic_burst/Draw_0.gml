// A short, harmless afterimage fades with the impact animation.
if (variable_instance_exists(id, "afterglow")) {
    var _old = draw_get_color(), _alpha = draw_get_alpha();
    var _len = array_length(afterglow.xs);
    var _fade = 1 - image_index / image_number;
    draw_set_color($F499CF);
    for (var _i = 0; _i < afterglow.count; _i++) {
        var _idx = (afterglow.head - _i + _len) mod _len;
        var _px = afterglow.xs[_idx], _py = afterglow.ys[_idx];
        draw_set_alpha(0.78 * _fade * (1 - _i / _len));
        draw_rectangle(_px - 1, _py - 1, _px - 1 + afterglow.size, _py - 1 + afterglow.size, false);
    }
    draw_set_color(_old);
    draw_set_alpha(_alpha);
}
var _filter = gpu_get_texfilter();
gpu_set_texfilter(false);
draw_self();
gpu_set_texfilter(_filter);

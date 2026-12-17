// Short pixel sparks at the original point of contact, independent of the floating text.
if (impact_angle < 0 || age >= 0.12) exit;
var _progress = age / 0.12;
var _old_color = draw_get_color();
var _step = is_critical ? 5 : 4;
for (var _i = 0; _i < 6; _i++) {
    var _angle = impact_angle + 25 + _i * 60;
    var _distance = (1 + 10 * _progress) * (1 + 0.3 * (_i mod 2));
    var _count = ceil((1 - _progress) * (4 + (_i mod 2)));
    for (var _j = 0; _j < _count; _j++) {
        var _px = round(x) + _step * round(lengthdir_x(_distance + _j, _angle));
        var _py = round(impact_y) + _step * round(lengthdir_y(_distance + _j, _angle));
        draw_set_color(_j == _count - 1 ? $24C4E6 : (is_critical ? #FFE88B : c_white));
        draw_rectangle(_px, _py, _px + _step - 1, _py + _step - 1, false);
    }
}
draw_set_color(_old_color);

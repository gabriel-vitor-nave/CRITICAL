var _camera = view_camera[0];
if (_camera == -1) {
    exit;
}

var _target = follow_target;
if (!instance_exists(_target)) {
    _target = instance_find(obj_player, 0);
    if (_target == noone) {
        follow_target = noone;
        exit;
    }
}

var _half_width = camera_get_view_width(_camera) * 0.5;
var _half_height = camera_get_view_height(_camera) * 0.5;
var _max_x = max(0, room_width - _half_width * 2);
var _max_y = max(0, room_height - _half_height * 2);
var _target_x = clamp(_target.x - _half_width, 0, _max_x);
var _target_y = clamp(_target.y - focus_offset_y - _half_height, 0, _max_y);

// Snap on the first frame. After that, apply the same easing at different frame rates.
var _dt = min(delta_time * 0.000001, 0.05);
var _blend = _target != follow_target ? 1 : 1 - exp(-follow_rate * _dt);
follow_target = _target;
follow_x = clamp(lerp(follow_x, _target_x, _blend), 0, _max_x);
follow_y = clamp(lerp(follow_y, _target_y, _blend), 0, _max_y);

// Keep the interpolation subpixel and align only the rendered view.
camera_set_view_pos(_camera, round(follow_x), round(follow_y));


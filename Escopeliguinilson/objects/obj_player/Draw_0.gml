boot_draw_trail();
if (array_length(foot_dust) > 0) {
    var _dust_filter = gpu_get_texfilter();
    gpu_set_texfilter(false);
    for (var _i = 0; _i < array_length(foot_dust); _i++) {
        var _puff = foot_dust[_i];
        var _opacity = 0.86 * (1 - sqr(_puff.frame / sprite_get_number(spr_step_dust)));
        draw_sprite_ext(spr_step_dust, floor(_puff.frame), _puff.px, _puff.py,
            3 * _puff.flip, 3, 0, c_white, _opacity);
    }
    gpu_set_texfilter(_dust_filter);
}

if (hearts > 0 && hurt_remaining <= 0) {
    if (boot_progress > 0 || weapon == PlayerWeapon.Magic || sprite_index == hat_poses[facing]) {
        var _filter = gpu_get_texfilter();
        gpu_set_texfilter(false);
        draw_self();
        draw_magic_hat(x, y, image_xscale, image_yscale, image_angle);
        gpu_set_texfilter(_filter);
    } else {
        draw_self();
    }
    exit;
}

var _scale_x = image_xscale;
var _scale_y = image_yscale;
var _angle;
var _draw_x;
var _draw_y;

if (hearts == 0) {
    // Simulate height in the draw event while the knockback moves along the floor.
    var _progress = 1 - hurt_remaining / defeat_knockback_duration;
    var _first_landing = 0.6;
    var _rebound = _progress >= _first_landing;
    var _arc_progress = _rebound
        ? (_progress - _first_landing) / (1 - _first_landing)
        : _progress / _first_landing;
    var _arc = 4 * _arc_progress * (1 - _arc_progress);
    var _lift = _arc * (_rebound ? 2 : 6) * abs(image_yscale);
    var _roll_direction = abs(hurt_push_x) < 0.1 ? sign(image_xscale) : sign(hurt_push_x);
    _angle = _arc * (_rebound ? -12 : 26) * _roll_direction;

    // Draw around the bottom center of the body so the sprite rests at the player's feet.
    var _offset_x = (sprite_get_xoffset(sprite_index) - sprite_get_width(sprite_index) * 0.5) * image_xscale;
    var _offset_y = (sprite_get_yoffset(sprite_index) - sprite_get_bbox_bottom(sprite_index) - 1) * image_yscale;
    var _cos = dcos(_angle);
    var _sin = dsin(_angle);
    _draw_x = x + _offset_x * _cos + _offset_y * _sin;
    _draw_y = y - _lift - _offset_x * _sin + _offset_y * _cos;
} else {
    var _impact = hurt_remaining / hit_knockback_duration;
    var _recoil = _impact * dcos(250 * (1 - _impact));
    var _recoil_x = 1 + 0.24 * _recoil;
    var _recoil_y = 1 - 0.27 * _recoil;
    _angle = image_angle - 18 * hurt_push_x * _impact;

    // Draw the recoil around the feet, keeping the same collision mask.
    var _feet = (sprite_get_height(spr_player_idle) - sprite_get_yoffset(spr_player_idle)) * image_yscale;
    _draw_x = x + lengthdir_x(_feet, image_angle - 90) - lengthdir_x(_feet * _recoil_y, _angle - 90);
    _draw_y = y + lengthdir_y(_feet, image_angle - 90) - lengthdir_y(_feet * _recoil_y, _angle - 90);
    _scale_x *= _recoil_x;
    _scale_y *= _recoil_y;
}

var _hurt_filter = gpu_get_texfilter();
gpu_set_texfilter(false);
var _fog;
if (hurt_flash > 0) {
    _fog = gpu_get_fog();
    gpu_set_fog(true, c_white, 0, 1);
}

draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y,
    _scale_x, _scale_y, _angle, image_blend, image_alpha);
draw_magic_hat(_draw_x, _draw_y, _scale_x, _scale_y, _angle);

if (hurt_flash > 0) {
    gpu_set_fog(_fog);
}
gpu_set_texfilter(_hurt_filter);

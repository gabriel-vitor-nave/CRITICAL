if (spawn_paused) exit;

spawn_cooldown -= world_dt();
if (spawn_cooldown > 0) exit;

if (!is_undefined(spawn_pending)) {
    if (spawn_commit(spawn_pending)) {
        spawn_pending = undefined;
        spawn_cooldown = random_range(spawn_cooldown_min, spawn_cooldown_max);
    } else {
        // Re-pick both positions together if either became blocked during the warning.
        spawn_pending = undefined;
        spawn_cooldown = 0.4;
    }
    exit;
}

var _pair = spawn_pair();
if (is_undefined(_pair)) {
    spawn_cooldown = 0.4;
    exit;
}

spawn_pending = _pair;
spawn_cooldown = spawn_warning;
for (var _i = 0; _i < array_length(_pair); _i++) {
    var _spot = _pair[_i];
    var _smoke = instance_create_depth(_spot.px, _spot.py, depth - 1, obj_kuo_toa_smoke);
    _smoke.image_xscale = _spot.scale;
    _smoke.image_yscale = _spot.scale;
}

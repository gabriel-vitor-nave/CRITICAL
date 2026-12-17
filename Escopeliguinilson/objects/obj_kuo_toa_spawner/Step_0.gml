if (spawn_paused) exit;
spawn_cooldown -= min(delta_time * 0.000001, 0.05);
if (spawn_cooldown > 0) exit;

if (!is_undefined(spawn_pending)) {
    var _created = spawn_commit(spawn_pending);
    spawn_pending = undefined;
    spawn_cooldown = _created ? random_range(spawn_cooldown_min, spawn_cooldown_max) : 0.4;
    exit;
}

spawn_pending = spawn_pair();
if (is_undefined(spawn_pending)) {
    spawn_cooldown = 0.4;
    exit;
}
spawn_cooldown = spawn_warning;
for (var _i = 0; _i < 2; _i++) {
    var _spot = spawn_pending[_i];
    var _smoke = instance_create_depth(_spot.px, _spot.py, depth - 1, obj_kuo_toa_smoke);
    _smoke.image_xscale = _spot.scale;
    _smoke.image_yscale = _spot.scale;
}

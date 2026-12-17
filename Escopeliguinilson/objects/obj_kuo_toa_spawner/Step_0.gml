if (spawn_paused) exit;
spawn_cooldown -= min(delta_time * 0.000001, 0.05);
if (spawn_cooldown > 0) exit;

if (!is_undefined(spawn_pending)) {
    var _created = spawn_commit(spawn_pending);
    spawn_pending = undefined;
    spawn_cooldown = _created ? random_range(spawn_cooldown_min, spawn_cooldown_max) : 0.4;
    exit;
}

spawn_pending = spawn_find(random(1) < kobold_chance ? obj_kobold_melee : obj_kuo_toa);
if (is_undefined(spawn_pending)) {
    spawn_cooldown = 0.4;
    exit;
}
spawn_cooldown = spawn_warning;
var _smoke = instance_create_depth(spawn_pending.px, spawn_pending.py, depth - 1, obj_kuo_toa_smoke);
_smoke.image_xscale = spawn_pending.scale;
_smoke.image_yscale = spawn_pending.scale;

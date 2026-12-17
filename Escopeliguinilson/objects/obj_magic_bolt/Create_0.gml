// Direction is supplied by the caster. The visible beam follows the route of its tip.
bolt_speed = missile.bolt_speed;
wall_hits = 0;
wall_limit = missile.wall_limit;
random_bounce = false;
beam_cells = 64;
fade_cells = 40;
trail_x = array_create(beam_cells + fade_cells, 0);
trail_y = array_create(beam_cells + fade_cells, 0);
trail_count = 0;
trail_head = -1;
cell = 3;
candidates = [];

wall_at = function(_x, _y) {
    return _x < 0 || _y < 0 || _x >= room_width || _y >= room_height
        || collision_point(_x, _y, obj_collisor, false, true) != noone;
};

spark = function(_final) {
    var _fx = instance_create_depth(round(x), round(y), depth - 1, obj_magic_burst);
    _fx.image_xscale = _final ? 4 : 2;
    _fx.image_yscale = _fx.image_xscale;
    _fx.image_speed = _final ? 1 : 1.6;
    if (!_final) return;
    // Only the visual trace lingers. The bolt and its collision end immediately.
    _fx.blast_radius = missile.blast_radius;
    _fx.afterglow = { xs: trail_x, ys: trail_y, count: trail_count, head: trail_head, size: cell };

    with (obj_enemy) {
        if (hit_points <= 0 || sqr(x - other.x) + sqr(y - other.y) > sqr(other.missile.blast_radius)) continue;
        if (collision_line(other.x, other.y, x, y, obj_collisor, false, true) != noone) continue;
        var _push = point_direction(other.x, other.y, x, y);
        combat_player_hit(other.caster, id, other.missile, _push, other.missile.push_scale);
    }
};

advance_bolt = function(_travel) {
    // Even after a bounce, the tip cannot travel farther than this step's path length.
    // Reuse the array and test only reachable bodies in the inner pixel loop.
    var _count = 0;
    with (obj_enemy) {
        if (hit_points > 0 && sqr(x - other.x) + sqr(y - other.y) <= sqr(_travel + 5 * abs(image_xscale) + 2)) {
            other.candidates[_count++] = id;
        }
    }
    // Sample at room-pixel intervals so the tip cannot skip a thin obstacle.
    var _steps = max(1, ceil(_travel));
    var _step = _travel / _steps;
    repeat (_steps) {
        var _nx = x + vx * _step;
        var _ny = y + vy * _step;
        if (wall_at(_nx, _ny)) {
            wall_hits++;
            spark(wall_hits >= wall_limit);
            if (wall_hits >= wall_limit) {
                instance_destroy();
                return;
            }

            // At a corner both axes reflect, but the contact counts only once.
            var _hit_x = wall_at(_nx, y);
            var _hit_y = wall_at(x, _ny);
            if (_hit_x || !_hit_y) vx = -vx;
            if (_hit_y || !_hit_x) vy = -vy;

            // Straight launches scatter on every bounce. At corners keep both exit signs.
            if (random_bounce) {
                var _angle = random_range(20, 60);
                var _normal = dcos(_angle);
                var _side = dsin(_angle);
                if (_hit_x == _hit_y) {
                    vx = sign(vx) * _normal;
                    vy = sign(vy) * _side;
                } else if (_hit_x) {
                    vx = sign(vx) * _normal;
                    vy = choose(-_side, _side);
                } else {
                    vx = choose(-_side, _side);
                    vy = sign(vy) * _normal;
                }
            }
            continue;
        }
        x = _nx;
        y = _ny;
        var _gx = round(x / cell) * cell;
        var _gy = round(y / cell) * cell;
        if (trail_count == 0 || trail_x[trail_head] != _gx || trail_y[trail_head] != _gy) {
            trail_head = (trail_head + 1) mod array_length(trail_x);
            trail_x[trail_head] = _gx;
            trail_y[trail_head] = _gy;
            trail_count = min(trail_count + 1, array_length(trail_x));
        }

        for (var _i = 0; _i < _count; _i++) {
            var _enemy = candidates[_i];
            if (sqr(x - _enemy.x) + sqr(y - _enemy.y) <= sqr(5 * abs(_enemy.image_xscale) + 2)
                && collision_line(x, y, _enemy.x, _enemy.y, obj_collisor, false, true) == noone) {
                spark(true);
                instance_destroy();
                return;
            }
        }
    }
};

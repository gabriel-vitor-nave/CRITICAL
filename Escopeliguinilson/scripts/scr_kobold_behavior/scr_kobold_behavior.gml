// Sense locally on staggered ticks. The list belongs to this instance until Clean Up.
function kobold_sense(_player, _range) {
    sense_left = random_range(0.16, 0.27);
    if (companion != noone && (!instance_exists(companion) || companion.hit_points <= 0)) {
        loss_left = 1.4;
    }
    ds_list_clear(nearby);
    var _count = collision_circle_list(x, y, sense_radius, obj_kobold_melee, false, true, nearby, false);
    separation_x = 0;
    separation_y = 0;
    ally_count = 0;
    companion = noone;
    var _closest = sense_radius;
    var _taken = 0, _direct = 0;
    for (var _i = 0; _i < _count; _i++) {
        var _a = nearby[| _i];
        if (_a.hit_points <= 0) continue;
        var _dist = point_distance(x, y, _a.x, _a.y);
        if (_dist > _closest && _dist > coordination_radius) continue;
        if (collision_line(x, y, _a.x, _a.y, obj_collisor, false, true) != noone) continue;
        if (_dist <= coordination_radius && _a.hurt_remaining <= 0) {
            if (_a.attacking || _a.press_left > 0) _direct++;
            if (_a.slot_left > 0 && _a.flank_slot >= 0) _taken |= 1 << _a.flank_slot;
        }
        if (_dist <= group_radius) {
            ally_count++;
            if (_dist < spacing) {
                var _away = _dist > 0 ? point_direction(_a.x, _a.y, x, y) : (id < _a ? 0 : 180);
                var _strength = 1 - _dist / spacing;
                separation_x += lengthdir_x(_strength, _away);
                separation_y += lengthdir_y(_strength, _away);
            }
            // Only a nearby witness can pass the alert on.
            if (_a.pursuing && point_distance(_a.x, _a.y, _player.x, _player.y) < group_radius) pursuing = true;
        }
        if (_dist < _closest) {
            _closest = _dist;
            companion = _a;
        }
    }
    if (!pursuing && _range < alert_range + (_player.attacking ? 55 : 0)
        && collision_line(x, y, _player.x, _player.y, obj_collisor, false, true) == noone) pursuing = true;

    var _length = max(1, point_distance(0, 0, separation_x, separation_y));
    separation_x /= _length;
    separation_y /= _length;
    courage = clamp(0.08 + 0.36 * boldness + 0.22 * hit_points / max_health
        + 0.19 * min(2, ally_count) - (loss_left > 0 ? 0.22 : 0), 0, 1);
    if (courage < 0.46) cautious = true;
    if (courage > 0.57) cautious = false;
    kobold_coordinate(_player, _range, _taken, _direct);
}

function kobold_decide(_range) {
    // A retreat, search or diversion is bounded. Keep closing until an attack is possible.
    if (pressure_time >= commit_after || tactic != KoboldMove.Approach) {
        tactic = KoboldMove.Approach;
        tactic_time = random_range(0.65, 1.25);
        return;
    }
    var _roll = random(1);
    circle_side = choose(-1, 1);
    if (ally_count == 0 && instance_exists(companion) && companion.hit_points > 0
        && (cautious || _range > 145)) {
        tactic = KoboldMove.Regroup;
        tactic_time = random_range(0.65, 1.05);
    } else if (_range > 390) {
        tactic_time = 0.65;
    } else if (_range < 130 && _roll < (cautious ? 0.58 : 0.36 - 0.21 * courage)) {
        tactic = KoboldMove.Retreat;
        tactic_time = random_range(0.22, 0.45);
    } else if (_roll < 0.77 - 0.30 * courage) {
        tactic = KoboldMove.Circle;
        tactic_time = random_range(0.35, 0.75);
    } else if (_roll < 0.92 - 0.26 * courage) {
        tactic = KoboldMove.Pause;
        tactic_time = random_range(0.17, 0.42);
    } else {
        tactic_time = random_range(0.55, 1.05);
    }
}

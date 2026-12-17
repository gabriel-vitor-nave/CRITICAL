// Leases live on the owner. Death, interruption and expiry leave no shared records.
function kobold_release() {
    flank_slot = -1;
    slot_left = 0;
    press_left = 0;
}

function kobold_pick_slot(_p, _taken) {
    static _directions = [0, 180, 270, 90];
    var _look = _directions[_p.facing];
    var _py = _p.y - 5 * abs(_p.image_yscale);
    var _best = -1;
    var _cost = infinity;
    for (var _i = 0; _i < 8; _i++) {
        if ((_taken & (1 << _i)) != 0) continue;
        var _angle = _i * 45;
        var _tx = _p.x + lengthdir_x(flank_radius, _angle);
        var _ty = _py + lengthdir_y(flank_radius, _angle);
        if (!enemy_can_move(_tx - x, _ty - y)
            || collision_line(x, y, _tx, _ty, obj_collisor, false, true) != noone
            || collision_line(_tx, _ty, _p.x, _p.y, obj_collisor, false, true) != noone) continue;
        // Prefer the sides and back. A modest bias keeps a good destination stable.
        var _score = point_distance(x, y, _tx, _ty) + 130 * dcos(_angle - _look)
            - (_i == flank_slot ? 62 : 0);
        if (_score < _cost) {
            _cost = _score;
            _best = _i;
            goal_x = _tx;
            goal_y = _ty;
        }
    }
    flank_slot = _best;
    slot_left = _best >= 0 ? 0.36 : 0;
    return _best >= 0;
}

// Called only on perception ticks. Allies further away can regroup but cannot reserve here.
function kobold_coordinate(_p, _range) {
    if (!pursuing || ally_count == 0 || _range > 390) {
        if (tactic == KoboldMove.Flank) tactic_time = 0;
        kobold_release();
        return;
    }
    var _taken = 0, _direct = 0;
    for (var _i = 0; _i < ds_list_size(nearby); _i++) {
        var _a = nearby[| _i];
        if (!instance_exists(_a) || _a.hit_points <= 0 || _a.hurt_remaining > 0
            || point_distance(x, y, _a.x, _a.y) > 320
            || collision_line(x, y, _a.x, _a.y, obj_collisor, false, true) != noone) continue;
        if (_a.attacking || _a.press_left > 0) _direct++;
        if (_a.slot_left > 0 && _a.flank_slot >= 0) _taken |= 1 << _a.flank_slot;
    }
    var _ready = pressure_time >= commit_after || (flank_slot >= 0
        && point_distance(x, y, goal_x, goal_y) < 26);
    var _capacity = ally_count == 1 && !_ready ? 1 : press_limit;
    if (attack_cooldown <= 0 && _direct < _capacity
        && (!cautious || _ready || _direct == 0 || press_left > 0)) {
        if (press_left <= 0) press_left = 1.15;
        flank_slot = -1;
        slot_left = 0;
        tactic = KoboldMove.Approach;
    } else {
        press_left = 0;
        if (kobold_pick_slot(_p, _taken)) {
            tactic = KoboldMove.Flank;
        } else {
            // No reachable free slot. Keep moving but do not queue inside the player.
            tactic = _direct >= press_limit ? KoboldMove.Circle : KoboldMove.Approach;
        }
    }
    tactic_time = sense_left + 0.05;
}

// Check again at commitment, since separate packs may have just met at the player.
function kobold_can_strike() {
    ds_list_clear(nearby);
    var _n = collision_circle_list(x, y, group_radius, obj_kobold_melee, false, true, nearby, false);
    var _active = 0;
    for (var _i = 0; _i < _n; _i++) {
        var _a = nearby[| _i];
        if (_a.hit_points > 0 && _a.hurt_remaining <= 0 && _a.attacking) _active++;
    }
    return _active < press_limit;
}

function kobold_flank_step(_px, _py, _range, _dt) {
    var _tx = goal_x;
    var _ty = goal_y;
    var _angle = point_direction(_px, _py, x, y);
    var _turn = angle_difference(flank_slot * 45, _angle);
    // Walk a short arc first when a straight chord would cross the player.
    if (abs(_turn) > 55 && _range < 215) {
        _tx = _px + lengthdir_x(flank_radius, _angle + sign(_turn) * 45);
        _ty = _py + lengthdir_y(flank_radius, _angle + sign(_turn) * 45);
    }
    var _moved = walk_toward(_tx, _ty, chase_speed * 0.90 * _dt);
    if (!_moved && point_distance(x, y, goal_x, goal_y) > 8) {
        kobold_release();
        tactic = KoboldMove.Circle;
    }
    return _moved;
}

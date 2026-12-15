max_health = irandom_range(18, 23);
event_inherited();
image_xscale = 4;
image_yscale = 4;
image_speed = 0;

// The foot mask stays fixed even when the attack sprite doubles in size.
var _side = { idle: spr_kobold_melee_side_idle, walk: spr_kobold_melee_side_run,
    attack: spr_kobold_melee_side_attack };
poses = [_side,
    { idle: spr_kobold_melee_up_idle, walk: spr_kobold_melee_up_run,
        attack: spr_kobold_melee_up_attack },
    _side,
    { idle: spr_kobold_melee_down_idle, walk: spr_kobold_melee_down_run,
        attack: spr_kobold_melee_down_attacking }];
// Frame durations in ms from the Aseprite timelines. Up starts on pose 3.
idle_ms = [170,125,155,140,110,180,130,110,150,110,65,80,90];
walk_ms = [95,85,100,90,95,85,100,90];
attack_ms = [55,85,155,45,45,85,65,80,80,95];
up_ms = [295,45,45,85,65,80,80,95];
frame_ms = 0;
// Transverse offsets in sprite pixels, in right/up/left/down order.
blade_offset = [4, 6, -4, 4];
heading = 0;
attacking = false;
attack_cooldown = 0;
pursuing = irandom(1) == 1;
patrol_wait = 0;
patrol_x = x;
patrol_y = y;
// Stable traits for this kobold. New decisions are made on a timer, never every step.
enum KoboldMove { Approach, Circle, Pause, Retreat }
boldness = random(1);
chase_speed = random_range(200, 280);
patrol_speed = random_range(68, 119);
alert_range = random_range(98, 150);
stab_range = random_range(68, 84);
tactic = KoboldMove.Approach;
tactic_time = random_range(0.05, 0.55);
circle_side = choose(-1, 1);
bar_height_offset = 10;
up_lift = [0, 3, 12, 11, 7, 2, 0, 0];

choose_tactic = function(_range) {
    // Always close in again after a diversion, so cautious enemies still engage.
    if (tactic != KoboldMove.Approach || _range > 390) {
        tactic = KoboldMove.Approach;
        tactic_time = random_range(0.65, 1.25);
        return;
    }

    var _roll = random(1);
    circle_side = choose(-1, 1);
    if (_range < 120 && _roll < 0.36 - 0.21 * boldness) {
        tactic = KoboldMove.Retreat;
        tactic_time = random_range(0.22, 0.48);
    } else if (_roll < 0.77 - 0.30 * boldness) {
        tactic = KoboldMove.Circle;
        tactic_time = random_range(0.35, 0.85);
    } else if (_roll < 0.92 - 0.26 * boldness) {
        tactic = KoboldMove.Pause;
        tactic_time = random_range(0.17, 0.48);
    } else {
        tactic = KoboldMove.Approach;
        tactic_time = random_range(0.55, 1.05);
    }
};

play_pose = function(_sprite) {
    if (sprite_index != _sprite) {
        sprite_index = _sprite;
        image_index = 0;
        frame_ms = 0;
    }
};

walk_toward = function(_tx, _ty, _distance) {
    var _dx = _tx - x;
    var _dy = _ty - y;
    var _len = point_distance(0, 0, _dx, _dy);
    if (_len < 0.01) return false;
    var _travel = min(_distance, _len);
    var _count = max(1, ceil(_travel));
    var _sx = _dx * _travel / (_len * _count);
    var _sy = _dy * _travel / (_len * _count);
    var _start_x = x;
    var _start_y = y;
    repeat (_count) {
        if (enemy_can_move(_sx, 0)) x += _sx;
        if (enemy_can_move(0, _sy)) y += _sy;
    }
    return x != _start_x || y != _start_y;
};

// One check at full extension. A sidestep or a wall can make the stab miss.
strike = function(_target) {
    if (!instance_exists(_target) || _target.hearts <= 0) return;
    var _dx = _target.x - x;
    var _dy = _target.y - 5 * abs(_target.image_yscale) - y;
    var _forward = _dx * dcos(heading) - _dy * dsin(heading);
    var _across = _dx * dsin(heading) + _dy * dcos(heading);
    if (_forward >= 0 && _forward <= 23 * image_xscale + 10
            && abs(_across - blade_offset[heading div 90] * image_xscale) <= 36
            && collision_line(x, y, _target.x, _target.y, obj_collisor, false, true) == noone) {
        _target.take_enemy_hit(heading);
    }
};

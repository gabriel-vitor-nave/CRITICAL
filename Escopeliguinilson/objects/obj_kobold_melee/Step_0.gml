if (hurt_remaining > 0) {
    kobold_release();
    pursuing = true;
    tactic = KoboldMove.Approach;
    tactic_time = 0;
    bar_height_offset = 10;
    attacking = false;
    play_pose(poses[heading div 90].idle);
}
var _dt = enemy_recover(min(delta_time * 0.000001, 0.05));
if (_dt <= 0) exit;
attack_cooldown = max(0, attack_cooldown - _dt);
var _player = instance_find(obj_player, 0);
loss_left = max(0, loss_left - _dt);
sense_left -= _dt;
slot_left = max(0, slot_left - _dt);
press_left = max(0, press_left - _dt);
var _walking = false;

if (!attacking && _player != noone && _player.hearts > 0) {
    var _px = _player.x;
    var _py = _player.y - 5 * abs(_player.image_yscale);
    var _dx = _px - x;
    var _dy = _py - y;
    var _range = point_distance(x, y, _px, _py);
    if (sense_left <= 0) kobold_sense(_player, _range);

    if (pursuing) {
        pressure_time += _dt;
        tactic_time -= _dt;
        if (tactic_time <= 0) kobold_decide(_range);

        // Face the target even when strafing. Lock the heading for the entire stab.
        heading = abs(_dx) >= abs(_dy) ? (_dx < 0 ? 180 : 0) : (_dy < 0 ? 90 : 270);
        var _cross = _dx * dsin(heading) + _dy * dcos(heading);
        var _offset = blade_offset[heading div 90] * image_xscale;
        if (tactic == KoboldMove.Approach) {
            if (_range <= stab_range && abs(_cross - _offset) <= 30
                && collision_line(x, y, _player.x, _player.y, obj_collisor, false, true) == noone) {
                if (attack_cooldown <= 0) {
                    kobold_release();
                    if (kobold_can_strike()) {
                        attacking = true;
                        pressure_time = 0;
                    } else {
                        // Let the next perception tick reassign this waiting attacker.
                        tactic = KoboldMove.Pause;
                        tactic_time = sense_left + 0.05;
                    }
                }
            } else {
                goal_x = _px - dsin(heading) * _offset;
                goal_y = _py - dcos(heading) * _offset;
                _walking = walk_toward(goal_x, goal_y, chase_speed * _dt);
            }
        } else if (tactic == KoboldMove.Flank) {
            _walking = kobold_flank_step(_px, _py, _range, _dt);
        } else if (tactic == KoboldMove.Regroup) {
            if (!instance_exists(companion) || companion.hit_points <= 0 || ally_count > 0
                || point_distance(x, y, companion.x, companion.y) <= 90) {
                tactic_time = 0;
            } else {
                goal_x = companion.x;
                goal_y = companion.y;
                _walking = walk_toward(goal_x, goal_y, chase_speed * 0.87 * _dt);
                if (!_walking) tactic_time = 0;
            }
        } else if (tactic != KoboldMove.Pause) {
            var _angle_to_player = point_direction(x, y, _px, _py);
            // A wide arc closes distance. At close range it opens a little space.
            var _turn = tactic == KoboldMove.Retreat ? 160 : clamp(90 + (105 - _range) * 0.32, 40, 115);
            var _dir = _angle_to_player + circle_side * _turn;
            goal_x = x + lengthdir_x(32, _dir);
            goal_y = y + lengthdir_y(32, _dir);
            _walking = walk_toward(goal_x, goal_y, chase_speed * 0.82 * _dt);
            if (!_walking) tactic_time = 0;
        }
    } else {
        // Short walks and pauses around the spawn point, never across the entire room.
        patrol_wait -= _dt;
        if (patrol_wait <= 0) {
            if (point_distance(x, y, patrol_x, patrol_y) < 3) {
                var _angle = random(360);
                var _radius = random_range(55, 145);
                patrol_x = clamp(xstart + lengthdir_x(_radius, _angle), 80, room_width - 80);
                patrol_y = clamp(ystart + lengthdir_y(_radius, _angle), 80, room_height - 80);
                patrol_wait = random_range(0.35, 1.25);
            } else {
                heading = (round(point_direction(x, y, patrol_x, patrol_y) / 90) * 90) mod 360;
                _walking = walk_toward(patrol_x, patrol_y, patrol_speed * _dt);
                if (!_walking) {
                    patrol_x = x;
                    patrol_y = y;
                }
            }
        }
    }
}

var _pose = poses[heading div 90];
play_pose(attacking ? _pose.attack : (_walking ? _pose.walk : _pose.idle));
var _timing = attacking ? (heading == 90 ? up_ms : attack_ms) : (_walking ? walk_ms : idle_ms);
var _pace = _walking ? (pursuing ? chase_speed / 179 : patrol_speed / 83) : 1;
frame_ms += 1000 * _dt * _pace;
while (frame_ms >= _timing[image_index]) {
    frame_ms -= _timing[image_index];
    image_index++;
    if (image_index >= array_length(_timing)) {
        image_index = 0;
        if (attacking) {
            attacking = false;
            sense_left = 0;
            attack_cooldown = random_range(0.45, 1.1) - 0.18 * boldness;
            tactic_time = 0;
            play_pose(_pose.idle);
            break;
        }
    } else if (attacking && image_index == (heading == 90 ? 2 : 4)) {
        strike(_player);
    }
}

// Lift the bar clear of the extended arm during the upward stab.
bar_height_offset = 10 + ((attacking && heading == 90) ? up_lift[image_index] : 0);

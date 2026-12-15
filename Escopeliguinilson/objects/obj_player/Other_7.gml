if (hearts == 0 || hurt_remaining > 0) {
    exit;
}

var _sprites = facing_sprites[facing];
var _finished_attack = sprite_index == _sprites.attack;
if (!_finished_attack && sprite_index != _sprites.turn) {
    exit;
}

if (_finished_attack && attack_buffer > 0 && requested_weapon == weapon) {
    attack_buffer = 0;
    attack_hit_targets = [];
    image_index = 0;
    exit;
}

attacking = false;
var _moving = move_velocity_x != 0 || move_velocity_y != 0;
sprite_index = _moving ? _sprites.run : _sprites.idle;
image_index = 0;

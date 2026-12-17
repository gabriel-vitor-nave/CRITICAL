# PowerShell 7, GameMaker Windows VM. Only the temporary copy gets test inputs.
[CmdletBinding()]
param(
    [string]$Runtime,
    [string]$UserDirectory = "$env:APPDATA\GameMakerStudio2-LTS2026\unknownUser_unknownUserID",
    [switch]$Stress
)
$ErrorActionPreference = 'Stop'
if (!$Runtime) {
    $Runtime = (Get-ChildItem "$env:ProgramData\GameMakerStudio2-LTS2026\Cache\runtimes" -Directory -Filter 'runtime-*' |
        Sort-Object { [version]$_.Name.Substring(8) } -Descending | Select-Object -First 1).FullName
}
$igor = Join-Path $Runtime 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $Runtime 'windows\x64\Runner.exe'
foreach ($path in $igor, $runner, $UserDirectory) {
    if (!(Test-Path -LiteralPath $path)) { throw "GameMaker path missing: $path" }
}
$temp = Join-Path ([IO.Path]::GetTempPath()) ("critical-vm-" + [guid]::NewGuid())
$source = Join-Path (Split-Path $PSScriptRoot) 'Escopeliguinilson'
$copy = Join-Path $temp 'Escopeliguinilson'
New-Item -ItemType Directory -Path $temp, "$temp\cache", "$temp\build" | Out-Null
Write-Output "Test files and logs in $temp"
# Only copy resources used by the VM. Leave local caches and exports alone.
New-Item -ItemType Directory -Path $copy | Out-Null
foreach ($entry in 'objects','scripts','sprites','rooms','options','Escopeliguinilson.yyp') {
    Copy-Item -LiteralPath (Join-Path $source $entry) -Destination $copy -Recurse
}
$project = Join-Path $copy 'Escopeliguinilson.yyp'
$create = Join-Path $copy 'objects\obj_camera\Create_0.gml'
$step = Join-Path $copy 'objects\obj_camera\Step_2.gml'
if (!$Stress) {
    # Use the real Step events with synthetic inputs and a fixed simulation step.
    foreach ($entry in 'objects\obj_player\Step_0.gml','objects\obj_combat_debug\Step_1.gml') {
        $path = Join-Path $copy $entry
        $body = [IO.File]::ReadAllText($path).Replace('keyboard_check_pressed(', 'array_contains(global.pressed, ').
            Replace('keyboard_check(', 'array_contains(global.held, ').Replace('delta_time', '16667')
        [IO.File]::WriteAllText($path, $body)
    }
    foreach ($ai in 'obj_kobold_melee','obj_kuo_toa') {
        $path = Join-Path $copy "objects\$ai\Step_0.gml"
        [IO.File]::WriteAllText($path, [IO.File]::ReadAllText($path).Replace('delta_time', '16667'))
    }
    Add-Content -LiteralPath $create -Value @'

global.pressed = [];
global.held = [];
if (!variable_global_exists("test_run")) {
    global.test_run = 0;
    global.failed = 0;
} else global.test_run++;
test_frame = 0;
verify = function(_ok, _label) {
    if (!_ok) global.failed++;
    show_debug_message((_ok ? "PASS " : "FAIL ") + _label);
};
'@
    Add-Content -LiteralPath $step -Value @'

test_frame++;
global.pressed = [];
global.held = [];
var _p = instance_find(obj_player, 0);
var _s = instance_find(obj_kuo_toa_spawner, 0);
var _d = instance_find(obj_combat_debug, 0);
if (global.test_run == 1) {
    if (test_frame == 1) {
        verify(_p.hearts == 5 && _p.weapon == PlayerWeapon.Dagger, "automatic restart");
        global.pressed = [ord("R")];
    }
    exit;
}
if (global.test_run == 2) {
    verify(!_d.panel_open && !_p.debug_invulnerable && !_s.spawn_paused, "manual restart");
    show_debug_message("TEST failures=" + string(global.failed));
    game_end();
    exit;
}

switch (test_frame) {
    case 1:
        random_set_seed(173);
        var _roll = dice_roll(3, 6, 0, [6, 2, 5]);
        verify(_roll.sum == 13 && _roll.values[1] == 2 && array_length(dice_roll(15, 6).values) == 15,
            "individual dice and arbitrary count");
        verify(is_undefined(dice_roll(0, 6)) && is_undefined(dice_roll(1.5, 4))
            && is_undefined(dice_roll(1, 0)) && is_undefined(dice_roll(1, 4, 0, [5]))
            && is_undefined(dice_roll(2, 6, 0, [3])), "invalid parameters");
        var _ok = true;
        for (var _i = 0; _i < 2; _i++) {
            var _w = _p.loadout[_i];
            for (var _n = 1; _n <= 4; _n += 3) {
                var _a = combat_resolve(id, id, _w, { d20: 19, values: [_n] });
                var _b = combat_resolve(id, id, _w, { d20: 20, values: [_n, _n] });
                _ok = _ok && !_a.critical && _a.damage == _n + _i && _b.critical && _b.damage == 2 * _n + _i;
            }
        }
        verify(_ok, "damage limits including flat bonus");
        var _crits = 0, _different = 0;
        repeat (100000) {
            var _r = combat_resolve(id, id, _p.loadout[irandom(1)]);
            var _dice = _r.critical ? 2 : 1;
            if (_r.roll.sum < _dice || _r.roll.sum > 4 * _dice || _r.damage != _r.roll.sum + _r.kind) _ok = false;
            if (_r.critical) {
                _crits++;
                if (_r.roll.values[0] != _r.roll.values[1]) _different++;
            }
        }
        verify(_ok && abs(_crits - 5000) < 400 && _different > 3000, "100k rolls, crits=" + string(_crits));
        verify(!_d.panel_open && !_p.debug_invulnerable, "clean defaults");
        var _pair = _s.spawn_pair();
        var _px = _p.x, _py = _p.y;
        _p.x = _pair[1].px;
        _p.y = _pair[1].py;
        verify(!_s.spawn_commit(_pair) && instance_number(obj_enemy) == 0, "blocked second spot cancels both");
        _p.x = _px;
        _p.y = _py;
        _s.enemy_limit = 1;
        verify(is_undefined(_s.spawn_pair()) && !_s.spawn_commit(_pair), "pair needs two free slots");
        _s.enemy_limit = 0;
        var _combos = 0;
        var _valid = true;
        repeat (100) {
            var _wave = _s.spawn_pair();
            var _a = _wave[0], _b = _wave[1];
            var _kobolds = (_a.kind == obj_kobold_melee) + (_b.kind == obj_kobold_melee);
            _combos |= 1 << _kobolds;
            if (abs(_a.px - _b.px) < _s.spawn_left + _s.spawn_right
                && abs(_a.py - _b.py) < _s.spawn_top + _s.spawn_bottom) _valid = false;
        }
        verify(_combos == 7 && _valid, "three pair types and separate locations");
        _s.spawn_cooldown = 0;
        global.pressed = [vk_f1];
        break;
    case 2:
        verify(instance_number(obj_kuo_toa_smoke) == 2 && !instance_number(obj_enemy), "two spawn warnings");
        _s.spawn_cooldown = 0;
        with (_s) event_perform(ev_step, ev_step_normal);
        verify(instance_number(obj_enemy) == 2 && is_undefined(_s.spawn_pending), "one automatic wave spawns exactly two");
        with (obj_enemy) instance_destroy();
        global.pressed = [ord("B"), vk_f4, vk_f5, vk_f7, vk_f8, ord("M"), ord("V"), ord("P")];
        break;
    case 3:
        verify(_d.panel_open && _d.show_boxes && _d.show_ai && _p.debug_invulnerable
            && _s.spawn_paused && instance_number(obj_kobold_melee) == 1 && instance_number(obj_kuo_toa) == 1, "manual mixed pair");
        verify(_d.tune_open && obj_kuo_toa.kuo_config.normal_speed == 290, "live Kuo tuning");
        _p.image_index = 2;
        _p.attack_check_hits();
        verify(!is_undefined(_p.next_roll) && is_undefined(_p.last_hit), "miss preserves forced roll");
        combat_player_hit(_p, instance_find(obj_enemy, 0), _p.loadout[1], 180);
        verify(_p.last_hit.damage == 9 && is_undefined(_p.next_roll), "single-use forced critical");
        global.pressed = [vk_f9, vk_f10];
        break;
    case 4:
        verify(!_p.debug_invulnerable && !_s.spawn_paused && is_undefined(_p.last_hit)
            && !instance_number(obj_enemy) && _s.kuo_tuning.normal_speed == 280, "clear and reset");
        _p.debug_invulnerable = true;
        var _fish = instance_create_depth(_p.x, _p.y, 100, obj_kuo_toa);
        var _views = [[1, 0, spr_kuo_idle_side, spr_kuo_toa, spr_kuo_bite_side],
            [0, 1, spr_kuo_idle_down, spr_kuo_run_down, spr_kuo_bite_down],
            [0, -1, spr_kuo_idle_up, spr_kuo_run_up, spr_kuo_bite_up]];
        for (var _j = 0; _j < 3; _j++) {
            var _row = _views[_j];
            _fish.bite_remaining = 0;
            _fish.charge_set_velocity(_row[0], _row[1]);
            _fish.charge_pose(false);
            var _idle = _fish.sprite_index == _row[2];
            _fish.charge_pose(true);
            var _run = _fish.sprite_index == _row[3];
            _fish.kuo_contact();
            _fish.charge_pose(true);
            verify(_idle && _run && _fish.sprite_index == _row[4]
                && _fish.bite_remaining == sprite_get_number(_row[4]) / sprite_get_speed(_row[4]),
                "directional Kuo poses and bite duration " + string(_j));
        }
        _fish.bite_remaining = 0;
        _fish.charge_set_velocity(-0.8, 0.6, true, false);
        _fish.charge_pose(true);
        verify(_fish.sprite_index == spr_kuo_toa && _fish.charge_facing == -1, "left mirror");
        _fish.charge_set_velocity(-0.8, -0.6, false, true);
        _fish.charge_pose(true);
        verify(_fish.sprite_index == spr_kuo_run_up && _fish.charge_facing == 1, "diagonal wall turn");
        instance_destroy(_fish);
        _p.debug_invulnerable = false;
        var _points = [[55,-60], [-55,-60], [50,42], [50,-65]];
        for (var _j = 0; _j < 4; _j++) {
            _p.facing = _j;
            _p.image_index = 2;
            var _pos = _points[_j];
            var _t = instance_create_depth(_p.x + _pos[0], _p.y + _pos[1], 100, obj_kobold_melee);
            var _back = instance_create_depth(_p.x - _pos[0], _p.y - _pos[1], 100, obj_kobold_melee);
            _p.attack_hit_targets = [];
            _p.attack_check_hits();
            _p.attack_check_hits();
            verify(_t.hit_points < _t.max_health && _back.hit_points == _back.max_health
                && array_length(_p.attack_hit_targets) == 1, "melee direction " + string(_j));
            with (obj_enemy) instance_destroy();
        }
        _p.facing = PlayerFacing.Right;
        var _wall = instance_create_depth(_p.x + 28, _p.y - 67, 100, obj_collisor);
        _wall.image_xscale = 0.3;
        _wall.image_yscale = 4;
        var _k = instance_create_depth(_p.x + 63, _p.y - 20, 100, obj_kobold_melee);
        _p.attack_check_hits();
        verify(_k.hit_points == _k.max_health, "melee blocked by wall");
        instance_destroy(_wall);
        instance_create_depth(_p.x + 58, _p.y - 28, 100, obj_kuo_toa);
        _p.attack_hit_targets = [];
        _p.attack_check_hits();
        _p.attack_check_hits();
        verify(array_length(_p.attack_hit_targets) == 2, "two targets once each");
        with (obj_damage_number) instance_destroy();
        repeat (2) {
            var _m = instance_create_depth(_k.x, _k.y, 1, obj_magic_bolt, {caster: _p.id, missile: _p.loadout[1]});
            _m.vx = 1;
            _m.vy = 0;
            _m.advance_bolt(2);
        }
        verify(instance_number(obj_damage_number) == 4 && !instance_number(obj_magic_bolt), "two bursts on two targets");
        with (obj_enemy) instance_destroy();
        var _b = instance_create_depth(540, 300, 1, obj_magic_bolt, {caster: _p.id, missile: _p.loadout[1]});
        _b.vx = 1;
        _b.vy = 0;
        _b.advance_bolt(2750);
        verify(_b.wall_hits == 3 && _b.vx < 0, "three reflections");
        _b.advance_bolt(1100);
        verify(!instance_exists(_b), "fourth contact ends missile");
        _p.image_index = 0;
        global.held = [ord("W")];
        global.pressed = global.held;
        break;
    case 5:
        global.held = [ord("W"), ord("D")];
        global.pressed = [ord("D")];
        break;
    case 6:
        verify(_p.facing == PlayerFacing.Right, "W then D");
        global.held = [ord("W"), ord("D"), ord("A")];
        global.pressed = [ord("A")];
        break;
    case 7:
        verify(_p.facing == PlayerFacing.Up, "opposite keys cancel");
        global.held = [ord("S"), ord("A")];
        global.pressed = [ord("S")];
        break;
    case 8:
        global.held = [ord("S"), ord("A")];
        global.pressed = [ord("A"), ord("X")];
        break;
    case 9:
        global.held = [ord("W")];
        global.pressed = [ord("W"), ord("X")];
        break;
    case 10:
        verify(_p.facing == PlayerFacing.Left && _p.attacking && _p.attack_buffer == 120, "attack lock and buffer");
        _p.take_enemy_hit(0);
        _p.take_enemy_hit(0);
        verify(!_p.attacking && _p.hearts == 4 && _p.attack_buffer == 0, "fixed hit, immunity and interruption");
        break;
    case 30: global.pressed = [ord("2")]; break;
    case 65:
        verify(_p.weapon == PlayerWeapon.Magic && _p.hat_progress == 1, "equip");
        global.pressed = [ord("X")];
        break;
    case 80:
        verify(instance_number(obj_magic_bolt) == 3 && _p.magic_cooldown > 0, "three missiles and cooldown");
        with (obj_magic_bolt) instance_destroy();
        // Cast from the centre of the arena. A target on the aim axis should fit in the gap.
        var _aims = [0, 180, 270, 90];
        var _previous = _p.facing;
        var _wild_sides = 0;
        for (var _f = 0; _f < 4; _f++) {
            var _aim = _aims[_f];
            var _ok = true;
            repeat (8) {
                _p.facing = _f;
                _p.attacking = false;
                _p.magic_cooldown = 0;
                var _dummy = instance_create_depth(_p.x + lengthdir_x(150, _aim),
                    _p.y - 6 * _p.player_scale + lengthdir_y(150, _aim), 100, obj_kuo_toa);
                _p.cast_step(0.18, true, _f mod 2 == 1);
                var _seen = 0;
                _ok = _ok && instance_number(obj_magic_bolt) == 3;
                for (var _j = 0; _j < instance_number(obj_magic_bolt); _j++) {
                    var _m = instance_find(obj_magic_bolt, _j);
                    var _angle = angle_difference(point_direction(0, 0, _m.vx, _m.vy), _aim);
                    if (_m.random_bounce && abs(abs(_angle) - 54) < 0.01) {
                        _seen |= 4;
                        _wild_sides |= (_angle < 0 ? 1 : 2);
                    } else if (!_m.random_bounce && abs(abs(_angle) - 18) < 0.01) {
                        _seen |= (_angle < 0 ? 1 : 2);
                    }
                    _m.advance_bolt(160);
                }
                _ok = _ok && _seen == 7 && _dummy.hit_points == _dummy.max_health;
                instance_destroy(_dummy);
                with (obj_magic_bolt) {
                    repeat (24) {
                        if (wall_hits > 0) break;
                        advance_bolt(64);
                    }
                    if (wall_hits == 0 || abs(vx) < 0.001 || abs(vy) < 0.001) _ok = false;
                    instance_destroy();
                }
            }
            verify(_ok, "Peteco misses centre and ricochets, facing " + string(_f));
        }
        verify(_wild_sides == 3, "wild missile can veer to either side");
        // The upper shot misses the aim line, hits the top wall halfway and comes back on target.
        var _start_x = _p.x, _start_y = _p.y;
        var _axis_y = 32 + 120 * dtan(18);
        _p.x = 300;
        _p.y = _axis_y + 6 * _p.player_scale;
        _p.facing = PlayerFacing.Right;
        _p.attacking = false;
        _p.magic_cooldown = 0;
        var _fish = instance_create_depth(540, _axis_y, 100, obj_kuo_toa);
        _p.cast_step(0.18, true, false);
        var _returned = false;
        with (obj_magic_bolt) {
            if (!random_bounce && vy < 0) {
                advance_bolt(100);
                _returned = wall_hits == 1 && vy > 0 && _fish.hit_points == _fish.max_health;
                advance_bolt(120);
            } else instance_destroy();
        }
        verify(_returned && _fish.hit_points < _fish.max_health && instance_number(obj_magic_bolt) == 0,
            "Peteco hits the aim line on the rebound");
        instance_destroy(_fish);
        _p.x = _start_x;
        _p.y = _start_y;
        _p.facing = _previous;
        break;
    case 90: global.pressed = [ord("1")]; break;
    case 125:
        verify(_p.weapon == PlayerWeapon.Dagger && _p.hat_progress == 0, "unequip");
        with (obj_magic_bolt) instance_destroy();
        _p.debug_invulnerable = true;
        _s.spawn_paused = true;
        fish = instance_create_depth(290, 310, 100, obj_kuo_toa);
        corner = instance_create_depth(110, 100, 100, obj_kuo_toa);
        corner.charge_started = true;
        corner.charge_set_velocity(-dcos(45), -dsin(45));
        last_x = corner.x;
        last_y = corner.y;
        steady = true;
        correct_bounce = true;
        straight = true;
        solo = instance_create_depth(360, 327, 100, obj_kobold_melee);
        var _ally = instance_create_depth(110, 325, 100, obj_kobold_melee);
        with (solo) {
            boldness = 0.1;
            hit_points = 4;
            pursuing = true;
            kobold_sense(_p, 152);
            kobold_decide(152);
            other.verify(tactic == KoboldMove.Regroup && companion == _ally && cautious, "regroup");
            _ally.x = 250;
            kobold_sense(_p, 152);
            other.verify(ally_count == 1, "nearby ally");
            _ally.hit_points = 0;
            kobold_sense(_p, 152);
            other.verify(ally_count == 0 && loss_left > 0 && companion == noone, "ally loss");
        }
        instance_destroy(_ally);
        solo_attack = false;
        break;
    case 375:
        verify(solo_attack, "lone kobold eventually attacks");
        with (obj_enemy) instance_destroy();
        for (var _i = 0; _i < 4; _i++) {
            var _e = instance_create_depth(685, 225 + _i * 61, 100, obj_kobold_melee);
            _e.pursuing = true;
            _e.sense_left = 0;
        }
        peak = 0;
        flanked = false;
        lost_attacker = false;
        replacement = false;
        break;
    case 600:
        verify(peak <= 2 && flanked && replacement, "flanking, attack limit and replacement");
        _p.debug_invulnerable = false;
        with (obj_enemy) instance_destroy();
        _p.hearts = 1;
        _p.take_enemy_hit(90);
        verify(_p.hearts == 0 && _p.sprite_index == spr_player_death, "defeat");
        break;
}
if (test_frame > 125 && test_frame < 375) {
    if (solo.attacking) solo_attack = true;
    // A wall can shorten net displacement, but never increase the distance travelled.
    var _travel = point_distance(last_x, last_y, corner.x, corner.y);
    var _expected = 280 * 0.016667;
    if (_travel > _expected + 0.001 || corner.kuo_config.normal_speed != 280 || corner.image_speed != 1) steady = false;
    last_x = corner.x;
    last_y = corner.y;
    with (corner) {
        if (place_meeting(x, y, obj_collisor) || abs(abs(charge_x) - dcos(45)) > 0.001
            || abs(abs(charge_y) - dsin(45)) > 0.001) other.correct_bounce = false;
    }
    if (test_frame == 126) {
        vx_initial = fish.charge_x;
        vy_initial = fish.charge_y;
        verify(abs(point_distance(290, 310, fish.x, fish.y) - _expected) < 0.001, "normal speed on spawn");
    }
    if (test_frame <= 149 && (fish.charge_x != vx_initial || fish.charge_y != vy_initial)) straight = false;
    if (test_frame == 149) {
        verify(straight && abs(point_distance(290, 310, fish.x, fish.y) - 24 * _expected) < 0.01, "straight constant motion");
        verify(corner.charge_x > 0 && corner.charge_y > 0, "corner reflection");
        combat_player_hit(_p, fish, _p.loadout[0], 180);
    }
    if (test_frame == 151) verify(fish.hurt_remaining > 0 && fish.image_speed == 0, "hit recoil");
    if (test_frame == 209) {
        before_x = fish.x;
        before_y = fish.y;
    }
    if (test_frame == 210) verify(abs(point_distance(before_x, before_y, fish.x, fish.y) - _expected) < 0.001, "normal speed after recoil");
    if (test_frame == 374) verify(steady && correct_bounce, "constant speed across reflections");
}
if (test_frame > 375 && test_frame < 600) {
    var _active = 0;
    with (obj_kobold_melee) {
        if (flank_slot >= 0) other.flanked = true;
        if (attacking) {
            _active++;
            if (!other.lost_attacker) {
                other.lost_attacker = true;
                instance_destroy();
            } else other.replacement = true;
        }
    }
    peak = max(peak, _active);
}
'@
} else {
    # Profile only the projectile Step. Measure frame time separately, including drawing.
    Add-Content -LiteralPath $create -Value "`nglobal.bolt_time=0;"
    $bolt = Join-Path $copy 'objects\obj_magic_bolt\Step_0.gml'
    [IO.File]::WriteAllText($bolt, "var _start=get_timer();`n" + [IO.File]::ReadAllText($bolt) +
        "`nglobal.bolt_time+=get_timer()-_start;")
    Add-Content -LiteralPath $step -Value @'

if (!variable_instance_exists(id, "it")) {
    it = 0;
    sizes = [10, 25, 50, 100];
    pass = 0;
    obj_player.debug_invulnerable = true;
    obj_kuo_toa_spawner.spawn_paused = true;
    random_set_seed(4321);
}
var _p = instance_find(obj_player, 0);
var _n = sizes[pass];
var _frame = it mod 96;
if (_frame == 0) {
    with (obj_enemy) instance_destroy();
    with (obj_magic_bolt) instance_destroy();
    for (var _i = 0; _i < _n; _i++) {
        var _type = _i mod 2 == 0 ? obj_kobold_melee : obj_kuo_toa;
        var _e = instance_create_depth(86 + (_i mod 10) * 99, 95 + (_i div 10) * 51, 100, _type);
        // Keep the population stable for the entire sample.
        _e.hit_points = 900;
        _e.max_health = 900;
        _e.health_trail = 900;
        _e.refresh_health_label();
        if (_type == obj_kobold_melee) _e.pursuing = true;
    }
    sum_us = 0;
    max_us = 0;
    peak = 0;
    sum_bolt = 0;
}
var _cap = ceil(_n / 4);
if (_frame mod 6 == 0) {
    for (var _i = instance_number(obj_magic_bolt); _i < _cap; _i++) {
        var _b = instance_create_depth(_p.x, _p.y - 25, 1, obj_magic_bolt,
            { caster: _p.id, missile: _p.loadout[PlayerWeapon.Magic] });
        var _angle = 360 * _i / _cap + _frame;
        _b.vx = dcos(_angle);
        _b.vy = -dsin(_angle);
    }
}
if (_frame >= 6) {
    peak = max(peak, instance_number(obj_magic_bolt));
    sum_us += delta_time;
    max_us = max(max_us, delta_time);
    sum_bolt += global.bolt_time;
}
global.bolt_time = 0;
if (_frame == 95) {
    show_debug_message("STRESS n=" + string(instance_number(obj_enemy)) + " bolts=" + string(peak)
        + " mean_ms=" + string(sum_us / 90000) + " max_ms=" + string(max_us / 1000)
        + " bolt_us=" + string(sum_bolt / 90));
    pass++;
    if (pass == 4) game_end();
}
it++;
'@
}

& $igor "--project=$project" --runtime=VM "--rp=$Runtime" "--user=$UserDirectory" --config=Default `
    "--cache=$temp\cache" "--temp=$temp\build" "--of=$temp\game.win" "--tf=$temp\game.win" -j=4 windows Compile *> "$temp\build.log"
if ($LASTEXITCODE -ne 0) {
    Select-String -Path "$temp\build.log" -Pattern 'error|warning|failed'
    throw 'Compile failed'
}
$process = Start-Process -FilePath $runner -WorkingDirectory $temp -WindowStyle Hidden -PassThru `
    -ArgumentList @('-game', ('"{0}\Escopeliguinilson.win"' -f $temp)) `
    -RedirectStandardOutput "$temp\output.log" -RedirectStandardError "$temp\errors.log"
if (!$process.WaitForExit(90000)) {
    if (!$process.CloseMainWindow() -or !$process.WaitForExit(2000)) { $process.Kill() }
    throw "Test timeout. See $temp"
}
$log = Get-Content -LiteralPath "$temp\output.log"
$log | Where-Object { $_ -match '^(TEST|PASS|FAIL|STRESS)' }
$done = if ($Stress) { '^STRESS n=100 ' } else { '^TEST failures=0$' }
if ($process.ExitCode -ne 0 -or !($log -match $done)) { throw "Tests incomplete or failed. See $temp" }

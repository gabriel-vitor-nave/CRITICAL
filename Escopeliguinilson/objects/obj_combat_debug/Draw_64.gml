if (!panel_open) exit;
var _p = instance_find(obj_player, 0);
var _s = instance_find(obj_kuo_toa_spawner, 0);
if (_p == noone || _s == noone) exit;
var _spec = _p.loadout[_p.weapon];
var _state = _p.hearts <= 0 ? "derrota" : (_p.hurt_remaining > 0 ? "recuo"
    : (_p.attacking ? "ataque" : (_p.weapon != _p.requested_weapon ? "troca"
    : (_p.move_velocity_x != 0 || _p.move_velocity_y != 0 ? "corrida" : "parado"))));
var _dirs = ["direita", "esquerda", "baixo", "cima"];
var _expr = string(_spec.dice) + "d" + string(_spec.faces) + " +" + string(_spec.bonus);
var _hit = _p.last_hit;
var _last = "Sem acertos";
if (!is_undefined(_hit)) {
    _last = (_hit.critical ? "CRIT " : "") + (_hit.kind == PlayerWeapon.Dagger ? "Adaga" : "Magia")
        + "   d20=" + string(_hit.d20) + "   " + string(_hit.roll.values) + " + "
        + string(_hit.roll.bonus) + " = " + string(_hit.damage);
}
var _next = is_undefined(_p.next_roll) ? "aleatorio" : "d20=" + string(_p.next_roll.d20)
    + (is_undefined(_p.next_roll.values) ? "" : "  " + string(_p.next_roll.values));
var _lines = [
    "COMBAT   /   F1 ocultar    " + string(fps) + " FPS",
    string(instance_number(obj_enemy)) + " inimigos    " + string(instance_number(obj_magic_bolt)) + " projeteis",
    _state + "   /   " + _dirs[_p.facing] + (_p.debug_invulnerable ? "   /   IMUNE" : ""),
    _spec.label + "    " + _expr + "    " + string(5 * (21 - _spec.critical_min)) + "% crit",
    _last, "Proximo   " + _next,
    "F2 2 Kobolds    F3 2 Kuo-toas",
    "B Dupla mista     F9 Limpar",
    "F4 Caixas " + string(show_boxes) + "       F5 IA " + string(show_ai),
    "F6 Critico     F7 Invulneravel",
    "F8 Gerador " + (_s.spawn_paused ? "pausado" : "ativo") + "    C Limite " + (_s.enemy_limit == 0 ? "livre" : string(_s.enemy_limit)),
    "J/K min/max    L/M crit min/max",
    "F10 Restaurar     R Reiniciar",
    "V  Ajustes do Kuo-toa"
];
if (tune_open) {
    var _cfg = _s.kuo_tuning;
    var _field = tune_fields[tune_index];
    array_push(_lines, _field[1] + "   " + string_format(_cfg[$ _field[0]], 0, 3));
    array_push(_lines, "U/I selecionar     O/P ajustar");
}
if (notice_time > 0) array_push(_lines, notice);
var _x = display_get_gui_width() - 380;
var _color = draw_get_color(), _alpha = draw_get_alpha();
draw_set_color(#171629);
draw_set_alpha(0.9);
draw_rectangle(_x, 12, _x + 368, 32 + array_length(_lines) * 20, false);
draw_set_alpha(1);
for (var _i = 0; _i < array_length(_lines); _i++) {
    draw_set_color(_i == 0 || _i == 4 ? #FFDA75 : (_i < 6 ? c_white : #BBDAEB));
    draw_text(_x + 12, 21 + _i * 20, _lines[_i]);
}
draw_set_color(_color);
draw_set_alpha(_alpha);

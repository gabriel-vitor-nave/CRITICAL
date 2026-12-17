if (!panel_open || (!show_boxes && !show_ai)) exit;
var _prior = draw_get_color();
if (show_boxes) {
    draw_set_color(#48FFD2);
    with (obj_player) {
        draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, true);
        if (attacking && weapon == PlayerWeapon.Dagger) {
            var _b = melee_bounds();
            if (!is_undefined(_b)) draw_rectangle(_b.x1, _b.y1, _b.x2, _b.y2, true);
        }
    }
    draw_set_color(#FF8675);
    with (obj_enemy) {
        var _w = 4 * abs(image_xscale);
        draw_rectangle(x - _w, y - 5 * abs(image_yscale), x + _w, y + 6 * abs(image_yscale), true);
    }
    draw_set_color(#FFE36D);
    with (obj_magic_burst) {
        if (variable_instance_exists(id, "blast_radius")) draw_circle(x, y, blast_radius, true);
    }
}
if (show_ai) {
    draw_set_color(#FFEB94);
    var _kuo_labels = ["Vagar", "Preparar", "Investida", "Recuperar"];
    with (obj_kuo_toa) {
        draw_line(x, y, x + charge_x * 70, y + charge_y * 70);
        draw_text(x - 40, y + 36, _kuo_labels[kuo_state] + " " + string(round(charge_speed)) + " px/s");
    }
    draw_set_color(#A1ECFF);
    with (obj_kobold_melee) {
        draw_text(x - 30, y + 30, attacking ? "Ataque" : (pursuing ? "Alerta" : "Patrulha"));
    }
}
draw_set_color(_prior);

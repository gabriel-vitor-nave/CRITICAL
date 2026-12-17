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
    with (obj_kuo_toa) {
        draw_line(x, y, x + charge_x * 70, y + charge_y * 70);
        var _action = bite_remaining > 0 ? "Mordida" : "Normal";
        draw_text(x - 40, y + 36, hurt_remaining > 0 ? "Recuo" : _action + " " + string(kuo_config.normal_speed) + " px/s");
    }
    draw_set_color(#A1ECFF);
    var _roles = ["Aproximar", "Circular", "Observar", "Recuar", "Reagrupar", "Flanco"];
    with (obj_kobold_melee) {
        var _role = hurt_remaining > 0 ? "Recuo" : (attacking ? "Ataque" : (pursuing ? _roles[tactic] : "Patrulha"));
        draw_text(x - 45, y + 36, _role + "  C" + string(round(courage * 100)) + "  A" + string(ally_count));
        if (flank_slot >= 0 && slot_left > 0) {
            draw_circle(goal_x, goal_y, 9, true);
            draw_text(goal_x + 10, goal_y, string(flank_slot));
        }
        if (pursuing && !attacking && tactic != KoboldMove.Pause) draw_line(x, y, goal_x, goal_y);
    }
}
draw_set_color(_prior);

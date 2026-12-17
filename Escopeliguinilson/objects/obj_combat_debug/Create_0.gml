depth = -10000;
panel_open = false;
show_boxes = false;
show_ai = false;
limits = [0, 10, 25, 50, 100];
limit_index = 0;
notice = "";
notice_time = 0;

sandbox_spawn = function(_generator, _kind_a, _kind_b) {
    if (!_generator.spawn_commit(_generator.spawn_pair(_kind_a, _kind_b))) {
        notice = "Limite ou falta de espaco livre";
        notice_time = 1.2;
    }
};

// Field, label, increment and safe playtest bounds.
tune_open = false;
tune_index = 0;
tune_changed = false;
tune_fields = [
    ["normal_speed", "Normal (px/s)", 10, 80, 400],
    ["burst_min", "Disparada min (px/s)", 10, 410, 900],
    ["burst_max", "Disparada max (px/s)", 10, 410, 900],
    ["wait_min", "Intervalo min (s)", 0.25, 0.5, 15],
    ["wait_max", "Intervalo max (s)", 0.25, 0.5, 15],
    ["duration_min", "Duracao min (s)", 0.1, 0.2, 4],
    ["duration_max", "Duracao max (s)", 0.1, 0.2, 4],
    ["cue_time", "Antecipacao (s)", 0.01, 0, 0.5],
    ["rise_time", "Aceleracao (s)", 0.01, 0.01, 1],
    ["fall_time", "Desaceleracao (s)", 0.01, 0.01, 1],
    ["trail_interval", "Intervalo do rastro (s)", 0.01, 0.025, 0.3],
    ["trail_alpha", "Opacidade do rastro", 0.02, 0, 0.5],
    ["trail_time", "Duracao do rastro (s)", 0.01, 0.03, 0.3]
];

tune_kuo = function(_cfg, _delta) {
    var _field = tune_fields[tune_index];
    var _key = _field[0];
    var _value = clamp(_cfg[$ _key] + _delta * _field[2], _field[3], _field[4]);
    if (tune_index >= 1 && tune_index <= 6) {
        if (tune_index mod 2 == 1) _value = min(_value, _cfg[$ tune_fields[tune_index + 1][0]]);
        else _value = max(_value, _cfg[$ tune_fields[tune_index - 1][0]]);
    }
    _cfg[$ _key] = _value;
    tune_changed = true;
};

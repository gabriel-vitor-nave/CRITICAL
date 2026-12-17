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

tune_open = false;

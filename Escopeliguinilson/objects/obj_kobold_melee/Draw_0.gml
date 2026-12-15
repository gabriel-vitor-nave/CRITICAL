// Mirror the side art only, never the wall mask.
var _body = poses[heading div 90].idle;
draw_enemy(round(x), round(y), _body, heading == 180 ? -1 : 1);

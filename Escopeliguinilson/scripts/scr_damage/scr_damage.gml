// The d20 determines criticals only. Geometry has already accepted the target.
function combat_resolve(_source, _target, _spec, _forced = undefined) {
    var _d20 = is_undefined(_forced) ? irandom_range(1, 20) : _forced.d20;
    if (!dice_integer(_d20) || _d20 < 1 || _d20 > 20) return undefined;
    var _crit = _d20 >= _spec.critical_min;
    var _count = _spec.dice * (_crit ? _spec.critical_dice : 1);
    var _values = is_undefined(_forced) ? undefined : _forced.values;
    var _roll = dice_roll(_count, _spec.faces, _spec.bonus, _values);
    if (is_undefined(_roll)) return undefined;
    return { source: _source, target: _target, kind: _spec.kind, d20: _d20,
        critical: _crit, roll: _roll, damage: _roll.total };
}

// One independent resolution per live target, even in a multi-target burst.
function combat_player_hit(_source, _target, _spec, _direction, _scale = 1) {
    if (!instance_exists(_target) || _target.hit_points <= 0) return;
    var _active = instance_exists(_source);
    var _forced = _active ? _source.next_roll : undefined;
    var _hit = combat_resolve(_source, _target, _spec, _forced);
    // A stale test vector must never turn a physical hit into a miss.
    if (is_undefined(_hit)) _hit = combat_resolve(_source, _target, _spec);
    if (_active) {
        _source.next_roll = undefined;
        _source.last_hit = _hit;
    }
    _target.take_hit(_hit, _direction, _scale);
}

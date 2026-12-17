// Invalid input never consumes the RNG, including a partially invalid test vector.
function dice_integer(_value) {
    return is_real(_value) && !is_nan(_value) && !is_infinity(_value) && floor(_value) == _value;
}

function dice_roll(_count, _faces, _bonus = 0, _forced = undefined) {
    if (!dice_integer(_count) || _count < 1 || !dice_integer(_faces) || _faces < 1
        || !dice_integer(_bonus)) return undefined;

    var _fixed = !is_undefined(_forced);
    if (_fixed) {
        if (!is_array(_forced) || array_length(_forced) != _count) return undefined;
        for (var _i = 0; _i < _count; _i++) {
            var _v = _forced[_i];
            if (!dice_integer(_v) || _v < 1 || _v > _faces) return undefined;
        }
    }

    var _values = array_create(_count);
    var _sum = 0;
    for (var _i = 0; _i < _count; _i++) {
        _values[_i] = _fixed ? _forced[_i] : irandom_range(1, _faces);
        _sum += _values[_i];
    }
    return { count: _count, faces: _faces, values: _values, sum: _sum,
        bonus: _bonus, total: _sum + _bonus };
}

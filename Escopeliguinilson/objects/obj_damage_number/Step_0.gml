age += min(delta_time * 0.000001, 0.05);
if (age >= lifetime) instance_destroy();

enum PlayerWeapon { Dagger, Magic }

// Each loadout gets fresh values, including nested arrays. No shared mutable template.
function combat_loadout() {
    return [
        { kind: PlayerWeapon.Dagger, label: "Dagger", dice: 1, faces: 4, bonus: 0,
          critical_min: 20, critical_dice: 2 },
        { kind: PlayerWeapon.Magic, label: "Magic Missile", dice: 1, faces: 4, bonus: 1,
          critical_min: 20, critical_dice: 2, cooldown: 0.65, spread: [-90, -18, 180, 18, 90],
          bolt_speed: 1000, wall_limit: 4, blast_radius: 40, push_scale: 0.65 }
    ];
}

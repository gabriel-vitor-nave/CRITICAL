enum PlayerWeapon { Dagger, Magic, Boots }

// Each loadout gets fresh values, including nested arrays. No shared mutable template.
function combat_loadout() {
    return [
        { kind: PlayerWeapon.Dagger, label: "Dagger", dice: 1, faces: 4, bonus: 0,
          critical_min: 20, critical_dice: 2, buffer_ms: 120,
          // Sprite-space distances. Reach and active frames match the original poses.
          side: { start: 4, reach: 13, extended: 17, centre_y: -4.5, half_width: 3 },
          vertical: { half_width: 9, up_start: 3, up_end: 18, down_start: -3, down_end: 7 } },
        { kind: PlayerWeapon.Magic, label: "Magic Missile", dice: 1, faces: 4, bonus: 1,
          critical_min: 20, critical_dice: 2, cooldown: 0.65,
          // Peteco misses the centre. The wild shot can veer to either side.
          spread: [{ offset: -18, wild: false }, { offset: 18, wild: false }, { offset: 54, wild: true }],
          bolt_speed: 1000, wall_limit: 4, blast_radius: 40, push_scale: 0.65 }
    ];
}

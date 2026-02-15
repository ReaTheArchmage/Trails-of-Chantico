extends Node
 ## Weapons are divided in types and subtypes:
 ## Types define the player interaction, either passive or active.
 ## Subtypes define the weapon mechanic: damage, defense, utility.

#region DAMAGE:
## AoE:
 # Area that emits damage at a rate, has intrinsic lifetime. Can move.
## Projectile: ✅
 # Small collider thrown at enemies at a rate either with auto-aim or
 # manual-aim. Is destroyed upon collision with x eneimes.
## Entity:
 # AI driven collider, actively seek nearby enemies, has intrinsic health.
 # Can carry player-level items.
#endregion

#region DEFENSE:
## Health Buff/Regen:
 # Augments total health, gives damage reduction or regenerates a
 # portion of it over time.

## Shields:
 # Value that overrides health, allowing for ultimate defense against
 # all damage types, very useful for tanking damage at high level.

## Crowd Control:
 # Forces enemies to stagger.
## Decoy:
 # Object that changes the enemies direction, to deflect them for moving 
 # towards the player. 
## Speed Modifier:
 # Changes the speed of each enemy at spawn or in an area. Can be tweaked
 # both positively or negatively for different results.

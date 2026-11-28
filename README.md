# Shadowbound

Shadowbound is a 2D top-down action RPG developed in Godot for CSCI 4439. The player explores three dungeon levels, fights enemies, collects health pickups, and defeats the Shadow King to complete the game.

The expanded version builds on the original team project, retaining its character artwork, core combat, reusable scenes and menus while adding new levels, enemy behaviors, a dodge mechanic, level progression and a two-phase final boss.

## Run the game

1. Clone or download this repository.
2. Open the project in Godot 4.x (the project declares Godot 4.7 and GL Compatibility).
3. In the Godot Project Manager, choose Import and select `project.godot`.
4. Press F5 or click Run Project to open the main menu.
5. Choose Start Game.

## Controls

- WASD / arrow keys: move.
- Space / J: sword attack, with a cooldown.
- Shift: dodge in the movement or facing direction (brief immunity, 1-second cooldown).
- Escape: pause/resume. Pause menu can restart the current level or return to main menu.

## Progression

| Level | Theme | Enemies / goal |
| --- | --- | --- |
| 1 — The Forgotten Dungeon | Purple stone | 2 basic melee enemies and 1 stalker; clear them and reach the green exit. |
| 2 — The Corrupted Depths | Green stone, winding corridors | 1 melee enemy, 1 stalker, 2 mages and 1 guardian; clear them and reach the green exit. |
| 3 — The Shadow Throne | Red stone, open arena | Defeat the Shadow King. |

A new level starts with full health. Health pickups restore two HP during a level.
A defeat opens the original Game Over menu; Try Again starts at level 1.
Defeating the boss opens the original Victory menu. This is deliberately a small,
linear dungeon game, not a procedural or open-world game.

## Implementation guide

- `scripts/player.gd`: the existing `_physics_process()` gathers movement input,
  then `move_and_slide()` respects physics collisions. Shift temporarily increases
  movement speed and blocks damage. `_perform_attack()` still uses the original
  circular physics query on enemy layer 3; a wall ray prevents hits through walls.
  `take_damage()` reduces health and emits signals. `heal()` restores health.
- `scripts/enemy.gd`: one reusable script and an exported `enemy_type` property
  allow four enemy behaviors. `_physics_process()` chases, attacks, or telegraphs
  a boss pulse. `_chase_direction()` uses a grid path when walls block direct
  pursuit. `_shoot()` creates a projectile. `take_damage()` applies knockback,
  emits health and death signals, and activates the boss's second phase.
- `scripts/shadow_bolt.gd`: moves a projectile and uses a ray query between the
  old and new positions to hit the player or stop at walls.
- `world/game_scene.gd`: shared controller for all levels. `_ready()` connects
  player/enemy signals, configures the HUD, and counts enemies. `_on_enemy_died()`
  decrements the count. `_update_objective()` unlocks the exit when the count is
  zero. `_finish()` safely changes scenes. `_build_navigation()` marks blocked
  cells of an AStarGrid2D; `path_between()` finds a route between open cells.
- `world/exit_gate.gd`: draws a locked red or unlocked green exit. The controller
  handles progression when the player reaches it.
- `world/GameScene.tscn`, `world/Level2.tscn`, `world/Level3.tscn`: editable maps
  using the original reusable player, obstacle, pickup and enemy scenes.
- `world/dungeon_floor.gd`: original drawn floor with three color palettes.
- `ui/HUD.gd`: displays health, level name, objective, boss health/phase and
  handles the pause menu. `ui/StartScreen` adds a Controls button.

## Enemy statistics

| Type | HP | Speed (pixels/sec) | Damage |
| --- | ---: | ---: | ---: |
| Melee | 3 | 95 | 1 |
| Stalker (red) | 2 | 140 | 1 |
| Mage (green) | 3 | 78 | 1, projectile |
| Guardian (gold) | 5 | 65 | 2 |
| Shadow King (purple/red) | 16 | 75 / 110 | 1 melee, 2 pulse |

At 8 HP the Shadow King speeds up, attacks more often, has a larger pulse radius,
and releases eight projectiles after each pulse. Move away from the warning ring
or dodge. Projectiles are stopped by walls.

## Testing

The included `tests/check_project.py` is optional. Run `python tests/check_project.py` (or `python3 tests/check_project.py`) from the project root to check resource paths, enemy counts, spawn clearance and grid connectivity. Godot is not required for these checks.

Static project checks passed during development. The expanded game was also opened and played locally in Godot by a team member, who reported smooth gameplay. The following checklist can be used to document more detailed gameplay testing before submission:

- [ ] Start menu, controls and level 1 loading.
- [ ] Movement, dodge and wall collisions.
- [ ] Sword attacks, enemy damage, knockback and death.
- [ ] Health pickups.
- [ ] Locked exits and level transitions.
- [ ] Ranged enemies, projectiles and enemy navigation.
- [ ] Pause, resume and restart.
- [ ] Both final boss phases and victory screen.
- [ ] Player death, Game Over and Try Again.

## Development credits

The original Shadowbound game was developed as a team project for CSCI 4439. The expansion builds on the team's existing work. ChatGPT assisted with planning, implementation and documentation of the expansion; a team member integrated and playtested the expanded game locally.

## Team

Gabe Heredia
Nathan Norys
Teddy Ball
Malcolm Gayle

extends LevelBase
## Nivel 2 — Forja Cobalto / Relojeria (engranajes moviles, bounce pads, escudos).

func _build_level() -> void:
	level_width = 2900.0
	boss_trigger_x = 1860.0
	cam.limit_right = 2900
	add_wall_bounds()

	# Tramo 1: Engranajes moviles
	add_solid(Vector2(300, 675), Vector2(640, 90))
	spawn_moving_gear(Vector2(780, 580), Vector2(0, -180), Vector2(160, 24))
	add_solid(Vector2(1080, 540), Vector2(260, 40))
	spawn_bounce_pad(Vector2(1160, 512), 96.0, -780.0)
	spawn_moving_gear(Vector2(1420, 460), Vector2(120, 0), Vector2(150, 24))
	add_solid(Vector2(1720, 675), Vector2(460, 90))
	add_solid(Vector2(2420, 675), Vector2(1000, 90))

	# Tramo 2: Enemigos con escudo + interruptor
	spawn_enemy("mobile_shield", Vector2(1060, 496))
	spawn_enemy("patrol_drone", Vector2(1380, 300))
	spawn_enemy("turret_bouncer", Vector2(1620, 608))
	spawn_switch(Vector2(1540, 320), "f2_gate")
	spawn_gate(Vector2(1760, 535), "f2_gate", Vector2(28, 190))
	spawn_checkpoint(Vector2(1820, 596))

	# Tramo 3: Arena del Jefe — Automata Cobalto
	add_solid(Vector2(2180, 455), Vector2(180, 22), true)
	spawn_bounce_pad(Vector2(2040, 622), 92.0, -720.0)
	spawn_shooter(Vector2(160, 580))
	spawn_ball(Vector2(220, 570))
	spawn_boss(Vector2(2560, 580), 2200.0, 2760.0)
	spawn_goal_zone(Vector2(2810, 520), Vector2(72, 220))

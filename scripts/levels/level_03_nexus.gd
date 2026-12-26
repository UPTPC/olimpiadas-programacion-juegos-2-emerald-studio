extends LevelBase
## Nivel 3 — Nexo Cibernetico Carmesi (laseres ciclicos, plataformas efimeras, Archivirus).

func _build_level() -> void:
	level_width = 3000.0
	boss_trigger_x = 1960.0
	cam.limit_right = 3000
	add_wall_bounds()

	# Tramo 1: Plataformas efimeras y laseres
	add_solid(Vector2(280, 675), Vector2(580, 90))
	spawn_crumble(Vector2(700, 560), Vector2(150, 22))
	spawn_laser(Vector2(860, 470), 200.0, false)
	spawn_crumble(Vector2(1010, 470), Vector2(150, 22))
	add_solid(Vector2(1310, 580), Vector2(360, 40))
	spawn_laser(Vector2(1420, 440), 190.0, false)
	spawn_crumble(Vector2(1640, 520), Vector2(140, 22))
	add_solid(Vector2(1880, 675), Vector2(340, 90))
	add_solid(Vector2(2520, 675), Vector2(1020, 90))

	# Tramo 2: Reto combinado
	spawn_enemy("patrol_drone", Vector2(1020, 310))
	spawn_enemy("mobile_shield", Vector2(1300, 536))
	spawn_enemy("turret_bouncer", Vector2(1780, 608))
	spawn_switch(Vector2(1510, 290), "n3_gate")
	spawn_gate(Vector2(1860, 535), "n3_gate", Vector2(28, 190))
	spawn_checkpoint(Vector2(1920, 596))

	# Tramo 3: Arena del Jefe Final — Archivirus Smaragdus
	add_solid(Vector2(2260, 445), Vector2(170, 22), true)
	spawn_crumble(Vector2(2470, 380), Vector2(120, 20))
	spawn_bounce_pad(Vector2(2110, 622), 92.0, -760.0)
	spawn_shooter(Vector2(160, 580))
	spawn_ball(Vector2(220, 570))
	spawn_boss(Vector2(2660, 580), 2300.0, 2860.0)
	spawn_goal_zone(Vector2(2910, 520), Vector2(72, 220))

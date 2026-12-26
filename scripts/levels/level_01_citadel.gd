extends LevelBase
## Nivel 1 — Ciudadela Esmeralda (con tutoriales diegeticos contextuales).

func _build_level() -> void:
	level_width = 2800.0
	boss_trigger_x = 1760.0
	cam.limit_right = 2800
	add_wall_bounds()

	# Tramo 1: Plataformas y tutoriales
	add_solid(Vector2(420, 675), Vector2(900, 90))
	add_solid(Vector2(1180, 675), Vector2(460, 90))
	add_solid(Vector2(1620, 675), Vector2(360, 90))
	add_solid(Vector2(2300, 675), Vector2(1060, 90))

	add_solid(Vector2(520, 520), Vector2(200, 22), true)
	add_solid(Vector2(820, 430), Vector2(180, 22), true)
	spawn_bounce_pad(Vector2(1030, 622), 110.0, -760.0)
	add_solid(Vector2(1310, 490), Vector2(220, 22), true)

	spawn_hint(Vector2(210, 520), "A/D mover • Espacio saltar")
	spawn_hint(Vector2(470, 455), "F / Clic Izq.: Mantén para cargar tiro")
	spawn_hint(Vector2(760, 355), "G / Clic Der.: Recuperar balón (Recall)")

	# Tramo 2: Mini-reto interruptor + enemigos
	spawn_switch(Vector2(1310, 390), "c1_gate")
	spawn_gate(Vector2(1590, 535), "c1_gate", Vector2(28, 190))
	spawn_enemy("patrol_drone", Vector2(1180, 320))
	spawn_enemy("turret_bouncer", Vector2(1460, 608))
	spawn_checkpoint(Vector2(1690, 596))

	# Tramo 3: Arena del Jefe — Guardian Esmeralda
	add_solid(Vector2(2120, 470), Vector2(170, 22), true)
	spawn_shooter(Vector2(160, 580))
	spawn_ball(Vector2(220, 570))
	spawn_boss(Vector2(2460, 580), 2140.0, 2660.0)
	spawn_goal_zone(Vector2(2710, 520), Vector2(72, 220))

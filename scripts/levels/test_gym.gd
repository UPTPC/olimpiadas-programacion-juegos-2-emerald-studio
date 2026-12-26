extends LevelBase
## Gimnasio de Pruebas (Hito 1/2): plataformas, bounce pad, diana+puerta, enemigos y portero practica.

func _build_level() -> void:
	is_gym = true
	level_width = 1600.0
	cam.limit_right = 1600
	add_wall_bounds()

	# Suelo y plataformas
	add_solid(Vector2(800, 675), Vector2(1640, 90))
	add_solid(Vector2(360, 505), Vector2(220, 22), true)
	add_solid(Vector2(690, 410), Vector2(200, 22), true)
	add_solid(Vector2(980, 520), Vector2(180, 22), true)

	spawn_bounce_pad(Vector2(510, 622), 110.0, -780.0)
	spawn_switch(Vector2(700, 320), "gym_a")
	spawn_gate(Vector2(1070, 535), "gym_a", Vector2(28, 190))

	spawn_enemy("patrol_drone", Vector2(620, 260))
	spawn_enemy("turret_bouncer", Vector2(880, 608))
	spawn_enemy("mobile_shield", Vector2(960, 480))

	spawn_shooter(Vector2(180, 580))
	spawn_ball(Vector2(240, 575))
	spawn_goalie(Vector2(1290, 580), 1120.0, 1450.0)
	goalie.configure_controls("cpu")
	spawn_goal_zone(Vector2(1500, 520), Vector2(72, 220))

	spawn_hint(Vector2(230, 515), "A/D mover • Espacio saltar • F/Clic cargar tiro • G recall")
	spawn_hint(Vector2(700, 265), "Dispara al interruptor para abrir la compuerta")

extends LevelBase
## Arena Versus compartida: 3 layouts diferenciados segun arena_index / paleta.

@export var arena_style: int = 0

func _build_level() -> void:
	is_versus_arena = true
	level_width = 1280.0
	cam.limit_right = 1280
	add_wall_bounds(900.0)

	# Suelo principal + techo suave para rebotes
	add_solid(Vector2(640, 675), Vector2(1320, 90))
	add_solid(Vector2(640, -18), Vector2(1320, 36))

	match arena_style:
		0: # Ciudadela Esmeralda: arena limpia equilibrada
			add_solid(Vector2(360, 500), Vector2(190, 22), true)
			add_solid(Vector2(640, 405), Vector2(180, 22), true)
			spawn_bounce_pad(Vector2(500, 622), 92.0, -720.0)
		1: # Forja Cobalto: engranaje central movil
			add_solid(Vector2(310, 520), Vector2(160, 22), true)
			spawn_moving_gear(Vector2(640, 500), Vector2(0, -170), Vector2(140, 22))
			spawn_bounce_pad(Vector2(470, 622), 88.0, -750.0)
			spawn_bounce_pad(Vector2(780, 622), 88.0, -750.0)
		_: # Nexo Carmesi: plataformas efimeras + laser central intermitente
			spawn_crumble(Vector2(380, 490), Vector2(150, 22))
			spawn_crumble(Vector2(680, 415), Vector2(150, 22))
			spawn_laser(Vector2(640, 260), 170.0, false)
			spawn_bounce_pad(Vector2(540, 622), 90.0, -760.0)

	spawn_shooter(Vector2(220, 580))
	spawn_ball(Vector2(275, 570))
	spawn_goalie(Vector2(1010, 580), 820.0, 1140.0)
	spawn_goal_zone(Vector2(1205, 520), Vector2(72, 220))

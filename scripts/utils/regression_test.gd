extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var ok := true

	# 1. Verificar Creditos sin menciones de inspiracion
	var credits_ps := load("res://scenes/ui/credits.tscn") as PackedScene
	var credits := credits_ps.instantiate()
	add_child(credits)
	await get_tree().process_frame
	var credits_text := _collect_labels(credits)
	if credits_text.contains("Silksong") or credits_text.contains("Scooby-Doo"):
		push_error("FAIL: Creditos aun contienen referencias de inspiracion.")
		ok = false
	else:
		print("PASS: Creditos limpios sin referencias de inspiracion.")
	credits.queue_free()
	await get_tree().process_frame

	# 2. Verificar que Shooter recibe dano real de LaserHazard, HazardOrb y los 3 enemigos
	var shooter_ps := load("res://scenes/actors/shooter.tscn") as PackedScene
	for hazard_name in ["laser", "orb", "turret_bouncer", "patrol_drone", "mobile_shield"]:
		var s := shooter_ps.instantiate() as ShooterActor
		s.global_position = Vector2(400, 400)
		add_child(s)
		var h: Node2D
		match hazard_name:
			"laser":
				var l := LaserHazard.new()
				l.on_duration = 5.0
				l.off_duration = 0.1
				l.global_position = Vector2(400, 400)
				h = l
			"orb":
				var o := HazardOrb.new()
				o.global_position = Vector2(400, 400)
				o.speed = 0.0
				h = o
			_:
				var eps := load("res://scenes/actors/enemies/" + hazard_name + ".tscn") as PackedScene
				h = eps.instantiate() as Node2D
				h.global_position = Vector2(400, 400)
		add_child(h)
		# Esperar frames de fisica para que Area2D detecte overlap
		for i in range(6):
			await get_tree().physics_frame
		if s.hp >= s.max_hp:
			push_error("FAIL: %s NO dano al Shooter (hp=%d/%d)" % [hazard_name, s.hp, s.max_hp])
			ok = false
		else:
			print("PASS: %s dano al Shooter (%d -> %d)." % [hazard_name, s.max_hp, s.hp])
		if is_instance_valid(h):
			h.queue_free()
		s.queue_free()
		await get_tree().process_frame

	# 3. Verificar que Shooter AI suelta el balon y no se queda pegado re-agarrandolo
	GameManager.current_mode = GameManager.GameMode.VERSUS_CPU
	GameManager.p1_role = GameManager.PlayerRole.GOALIE
	var arena_ps := load("res://scenes/levels/versus/arena_01_citadel.tscn") as PackedScene
	var arena := arena_ps.instantiate() as LevelBase
	add_child(arena)
	var released := false
	var min_ball_x_after_release := 9999.0
	var max_ball_x_after_release := 0.0
	var saw_held := false
	for i in range(180): # 3 segundos de fisica
		await get_tree().physics_frame
		if arena.ball.is_held and arena.ball.holder == arena.shooter:
			saw_held = true
		elif saw_held and not arena.ball.is_held and not released:
			released = true
		if released:
			min_ball_x_after_release = minf(min_ball_x_after_release, arena.ball.global_position.x)
			max_ball_x_after_release = maxf(max_ball_x_after_release, arena.ball.global_position.x)
	if not released or max_ball_x_after_release < 500.0:
		push_error("FAIL: Shooter AI no solto o no avanzo el balon (saw_held=%s released=%s max_x=%.1f shooter_x=%.1f)" % [saw_held, released, max_ball_x_after_release, arena.shooter.global_position.x])
		ok = false
	else:
		print("PASS: Shooter AI disparo correctamente y el balon avanzo hasta x=%.1f (shooter_x=%.1f)." % [max_ball_x_after_release, arena.shooter.global_position.x])
	arena.queue_free()

	if ok:
		print("REGRESSION_TESTS PASSED!")
		get_tree().quit(0)
	else:
		get_tree().quit(1)

func _collect_labels(node: Node) -> String:
	var s := ""
	if node is Label:
		s += (node as Label).text + "\n"
	for c in node.get_children():
		s += _collect_labels(c)
	return s

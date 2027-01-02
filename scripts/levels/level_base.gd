class_name LevelBase
extends Node2D
## Orquestador base de niveles de Campana, Gimnasio y Arenas de Versus.
## Gestiona paleta, fondo parallax, vineta, camara dinamica, HUD, pausa, fin y bucles.

@export var level_data: LevelData
@export var is_versus_arena: bool = false
@export var is_gym: bool = false
@export var level_width: float = 2800.0
@export var boss_trigger_x: float = 1780.0

var palette: PaletteData
var hud: GameHUD
var pause_menu: PauseMenu
var end_screen: EndScreen
var cam: DynamicCamera
var backdrop: ParallaxBackdrop
var shooter: ShooterActor
var goalie: GoalieActor
var ball: BallActor
var goal_zone: GoalZone

var _boss_started: bool = false
var _match_ended: bool = false
var _round_timer: float = GameManager.VERSUS_ROUND_DURATION
var _round_resetting: bool = false
var _world_draw: Node2D
var _solid_rects: Array[Dictionary] = []

func _ready() -> void:
	palette = level_data.palette if (level_data != null and level_data.palette != null) else load("res://resources/palettes/emerald_citadel.tres") as PaletteData
	AudioManager.play_music(palette.music_theme_id)

	# Fondo parallax en CanvasLayer -10 para mantenerse siempre detras del mundo
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)
	backdrop = ParallaxBackdrop.new()
	backdrop.apply_palette(palette)
	bg_layer.add_child(backdrop)

	# Vineta atmosferica sutil
	var vig_layer := CanvasLayer.new()
	vig_layer.layer = 5
	add_child(vig_layer)
	var vig := ColorRect.new()
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/vignette.gdshader") as Shader
	mat.set_shader_parameter("vignette_strength", palette.vignette_strength)
	vig.material = mat
	vig_layer.add_child(vig)

	# Contenedor de dibujo de geometria de nivel
	_world_draw = _TerrainDrawer.new()
	add_child(_world_draw)

	# Camara dinamica
	cam = DynamicCamera.new()
	cam.limit_left = 0
	cam.limit_top = -120
	cam.limit_right = int(level_width)
	cam.limit_bottom = 820
	add_child(cam)

	# HUD, Controles Tactiles (movil), Pausa y Fin
	hud = GameHUD.new()
	add_child(hud)
	var touch_ui := TouchControls.new()
	add_child(touch_ui)
	pause_menu = PauseMenu.new()
	add_child(pause_menu)
	touch_ui.pause_pressed.connect(func() -> void:
		if not _match_ended:
			pause_menu.toggle_pause()
	)
	end_screen = EndScreen.new()
	add_child(end_screen)

	# Construccion especifica de cada nivel/arena
	_build_level()

	# Conectar senales y roles
	_wire_actors()

func _build_level() -> void:
	pass

func _wire_actors() -> void:
	if ball != null:
		ball.safe_origin = ball.global_position
	if shooter != null:
		shooter.ball = ball
		if not is_versus_arena:
			shooter.configure_controls("p1", true)
			shooter.health_changed.connect(func(c: int, m: int) -> void: hud.set_player_hp(c, m))
			hud.set_player_hp(shooter.hp, shooter.max_hp)
		shooter.charge_changed.connect(func(r: float) -> void: hud.set_charge(r))
		shooter.recall_cooldown_changed.connect(func(r: float) -> void: hud.set_recall(r))
		shooter.actor_defeated.connect(_on_shooter_defeated)
		cam.follow_target = shooter

	if goalie != null:
		goalie.ball = ball
		goalie.shooter_ref = shooter
		goalie.shield_changed.connect(func(c: float, m: float) -> void: hud.set_goalie_shield(c, m))
		if goalie is BossGoalie:
			var boss := goalie as BossGoalie
			boss.boss_phase_changed.connect(func(ph: int, nm: String) -> void:
				hud.show_boss(nm, ph, boss.hp, boss.max_hp)
			)
			boss.health_changed.connect(func(c: int, m: int) -> void: hud.update_boss_hp(c, m))
			boss.actor_defeated.connect(_on_boss_defeated)

	if goal_zone != null:
		goal_zone.goal_scored.connect(_on_goal_scored)

	if is_versus_arena:
		cam.fixed_arena_mode = true
		cam.fixed_center = Vector2(640, 360)
		cam.global_position = Vector2(640, 360)
		_setup_versus_roles()
		hud.set_versus_score(GameManager.p1_score, GameManager.p2_score, GameManager.current_round)
		hud.show_banner("RONDA %d" % GameManager.current_round, palette.accent_primary)
		_round_timer = GameManager.VERSUS_ROUND_DURATION
	else:
		var title_txt: String = level_data.title if level_data != null else "Gimnasio de Pruebas"
		var mode_txt: String = "GIMNASIO" if is_gym else "CAMPAÑA • %s" % (level_data.subtitle if level_data != null else "")
		hud.set_mode_info(mode_txt, title_txt)
		hud.show_banner(title_txt, palette.accent_primary)

func _setup_versus_roles() -> void:
	if shooter == null or goalie == null:
		return
	var is_cpu: bool = (GameManager.current_mode == GameManager.GameMode.VERSUS_CPU)
	if GameManager.p1_role == GameManager.PlayerRole.SHOOTER:
		shooter.configure_controls("p1", true)
		goalie.configure_controls("cpu" if is_cpu else "p2")
		shooter.health_changed.connect(func(c: int, m: int) -> void: hud.set_player_hp(c, m))
		hud.set_player_hp(shooter.hp, shooter.max_hp)
	else:
		goalie.configure_controls("p1")
		shooter.configure_controls("cpu" if is_cpu else "p2", false)
		goalie.health_changed.connect(func(c: int, m: int) -> void: hud.set_player_hp(c, m))
		hud.set_player_hp(goalie.hp, goalie.max_hp)
	if goal_zone != null:
		shooter.goal_target_pos = goal_zone.global_position

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("pause") and not _match_ended:
		pause_menu.toggle_pause()
		return
	if _match_ended or get_tree().paused:
		return

	GameManager.elapsed_time += delta
	if is_versus_arena:
		if not _round_resetting:
			_round_timer -= delta
			hud.set_timer(_round_timer)
			if _round_timer <= 0.0:
				_handle_versus_timeout()
	else:
		hud.set_timer(GameManager.elapsed_time)
		if goalie is BossGoalie and not _boss_started and shooter != null:
			if shooter.global_position.x >= boss_trigger_x:
				_boss_started = true
				var boss := goalie as BossGoalie
				boss.activate_boss(shooter, ball)
				cam.secondary_target = boss
				hud.show_banner(boss.boss_data.display_name.to_upper(), palette.accent_primary)

	# Respawn suave en checkpoint si el jugador cae al vacio
	if shooter != null and shooter.global_position.y > 900.0:
		shooter.global_position = shooter.spawn_pos
		shooter.velocity = Vector2.ZERO
		if ball != null:
			ball.start_recall(shooter)
		shooter.take_damage(DamageInfo.create(1, Vector2(0, -180), "hazard", "hazard", 0.0, shooter.global_position))

func _on_goal_scored(scorer_team: String) -> void:
	if _match_ended or _round_resetting:
		return
	if is_gym:
		hud.show_banner("¡GOL DE PRUEBA!", palette.accent_primary)
		if ball != null and shooter != null:
			ball.reset_to(shooter.global_position + Vector2(60, -20))
		return
	if is_versus_arena:
		var p1_won: bool = (scorer_team == "shooter" and GameManager.p1_role == GameManager.PlayerRole.SHOOTER) or (scorer_team == "goalie" and GameManager.p1_role == GameManager.PlayerRole.GOALIE)
		_finish_versus_round(p1_won, "¡GOL!")
	elif goalie is BossGoalie and _boss_started:
		# Un gol directo en la porteria del jefe le hace dano extra
		var info := DamageInfo.create(2, Vector2(0, -240), "shooter", "charged", 0.55, goalie.global_position)
		goalie.take_damage(info)
		if ball != null and shooter != null and not _match_ended:
			ball.reset_to(shooter.global_position + Vector2(56, -24))

func _on_shooter_defeated() -> void:
	if _match_ended:
		return
	if is_versus_arena:
		var p1_won: bool = (GameManager.p1_role == GameManager.PlayerRole.GOALIE)
		_finish_versus_round(p1_won, "¡KO DE CONTRAATAQUE!")
	elif is_gym:
		shooter.heal(shooter.max_hp)
		shooter.locked_outcome = false
		shooter.global_position = shooter.spawn_pos
		hud.show_banner("REAPARICIÓN EN GYM", palette.accent_primary)
	else:
		_match_ended = true
		GameManager.finish_campaign(false)
		end_screen.show_result(GameManager.MatchOutcome.DEFEAT, "DERROTA")

func _on_boss_defeated() -> void:
	if _match_ended:
		return
	_match_ended = true
	if shooter != null:
		shooter.lock_victory_defeat()
	GameManager.finish_campaign(true)
	end_screen.show_result(GameManager.MatchOutcome.VICTORY, "¡JEFE DERROTADO!")

func _finish_versus_round(p1_won_round: bool, reason: String) -> void:
	_round_resetting = true
	var match_over: bool = GameManager.register_versus_point(p1_won_round)
	hud.set_versus_score(GameManager.p1_score, GameManager.p2_score, GameManager.current_round)
	hud.show_banner(reason, palette.accent_primary if p1_won_round else palette.hazard_color)
	if match_over:
		_match_ended = true
		await get_tree().create_timer(1.1).timeout
		end_screen.show_result(GameManager.last_outcome, GameManager.last_winner_label)
		return
	await get_tree().create_timer(1.4).timeout
	_reset_versus_positions()
	_round_resetting = false
	_round_timer = GameManager.VERSUS_ROUND_DURATION
	hud.show_banner("RONDA %d" % GameManager.current_round, palette.accent_primary)

func _handle_versus_timeout() -> void:
	if _match_ended or _round_resetting:
		return
	_match_ended = true
	GameManager.finish_versus_draw()
	end_screen.show_result(GameManager.MatchOutcome.DRAW, "EMPATE POR TIEMPO")

func _reset_versus_positions() -> void:
	if shooter != null:
		shooter.global_position = shooter.spawn_pos
		shooter.velocity = Vector2.ZERO
		shooter.locked_outcome = false
		shooter.heal(shooter.max_hp)
	if goalie != null:
		goalie.global_position = goalie.spawn_pos
		goalie.velocity = Vector2.ZERO
		goalie.locked_outcome = false
		goalie.shield_energy = goalie.max_shield_energy
		goalie.heal(goalie.max_hp)
	if ball != null and shooter != null:
		ball.reset_to(shooter.spawn_pos + Vector2(40, -10))

# --- Helpers de construccion de geometria y actores ---

func add_solid(pos: Vector2, size: Vector2, one_way: bool = false) -> StaticBody2D:
	var sb := StaticBody2D.new()
	sb.position = pos
	sb.collision_layer = 2 if one_way else 1
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	col.shape = sh
	col.one_way_collision = one_way
	sb.add_child(col)
	add_child(sb)
	_solid_rects.append({"pos": pos, "size": size, "one_way": one_way})
	if _world_draw is _TerrainDrawer:
		(_world_draw as _TerrainDrawer).update_data(_solid_rects, palette)
	return sb

func add_wall_bounds(height: float = 1100.0) -> void:
	add_solid(Vector2(-24, 320), Vector2(48, height))
	add_solid(Vector2(level_width + 24, 320), Vector2(48, height))

func spawn_shooter(pos: Vector2) -> ShooterActor:
	var packed := load("res://scenes/actors/shooter.tscn") as PackedScene
	shooter = packed.instantiate() as ShooterActor
	shooter.global_position = pos
	add_child(shooter)
	return shooter

func spawn_ball(pos: Vector2) -> BallActor:
	var packed := load("res://scenes/ball/ball.tscn") as PackedScene
	ball = packed.instantiate() as BallActor
	ball.global_position = pos
	add_child(ball)
	return ball

func spawn_goalie(pos: Vector2, left_lim: float, right_lim: float) -> GoalieActor:
	var packed := load("res://scenes/actors/goalie.tscn") as PackedScene
	goalie = packed.instantiate() as GoalieActor
	goalie.global_position = pos
	goalie.guard_zone_left = left_lim
	goalie.guard_zone_right = right_lim
	add_child(goalie)
	return goalie

func spawn_boss(pos: Vector2, left_lim: float, right_lim: float) -> BossGoalie:
	var packed := load("res://scenes/actors/boss_goalie.tscn") as PackedScene
	var boss := packed.instantiate() as BossGoalie
	boss.global_position = pos
	boss.guard_zone_left = left_lim
	boss.guard_zone_right = right_lim
	if level_data != null and level_data.boss_data != null:
		boss.boss_data = level_data.boss_data
	goalie = boss
	add_child(boss)
	return boss

func spawn_goal_zone(pos: Vector2, size: Vector2 = Vector2(72, 220)) -> GoalZone:
	goal_zone = GoalZone.new()
	goal_zone.position = pos
	goal_zone.zone_size = size
	goal_zone.accent_color = palette.accent_primary
	add_child(goal_zone)
	return goal_zone

func spawn_switch(pos: Vector2, sw_id: String) -> SwitchTarget:
	var sw := SwitchTarget.new()
	sw.position = pos
	sw.switch_id = sw_id
	sw.accent_color = palette.accent_primary
	add_child(sw)
	return sw

func spawn_gate(pos: Vector2, gate_id: String, size: Vector2 = Vector2(28, 190)) -> GateDoor:
	var g := GateDoor.new()
	g.position = pos
	g.gate_id = gate_id
	g.gate_size = size
	g.accent_color = palette.accent_primary
	add_child(g)
	return g

func spawn_bounce_pad(pos: Vector2, w: float = 100.0, boost: float = -760.0) -> BouncePad:
	var bp := BouncePad.new()
	bp.position = pos
	bp.pad_width = w
	bp.boost_velocity = boost
	bp.accent_color = palette.accent_primary
	add_child(bp)
	return bp

func spawn_enemy(kind: String, pos: Vector2) -> EnemyBase:
	var path: String = "res://scenes/actors/enemies/" + kind + ".tscn"
	var packed := load(path) as PackedScene
	var e := packed.instantiate() as EnemyBase
	e.position = pos
	e.accent_color = palette.hazard_color
	add_child(e)
	return e

func spawn_crumble(pos: Vector2, size: Vector2 = Vector2(140, 22)) -> CrumblingPlatform:
	var p := CrumblingPlatform.new()
	p.position = pos
	p.size = size
	p.accent_color = palette.accent_primary
	add_child(p)
	return p

func spawn_moving_gear(pos: Vector2, offset: Vector2, size: Vector2 = Vector2(150, 24)) -> MovingGear:
	var g := MovingGear.new()
	g.position = pos
	g.move_offset = offset
	g.size = size
	g.accent_color = palette.accent_primary
	add_child(g)
	return g

func spawn_laser(pos: Vector2, len_px: float, horizontal: bool = false) -> LaserHazard:
	var l := LaserHazard.new()
	l.position = pos
	l.length = len_px
	l.horizontal = horizontal
	l.hazard_color = palette.hazard_color
	add_child(l)
	return l

func spawn_hint(pos: Vector2, txt: String) -> void:
	var h := DiegeticHint.new()
	h.position = pos
	h.hint_text = txt
	h.accent_color = palette.accent_primary
	add_child(h)

func spawn_checkpoint(pos: Vector2) -> void:
	var cp := CheckpointFlag.new()
	cp.position = pos
	cp.accent_color = palette.accent_primary
	add_child(cp)

class _TerrainDrawer extends Node2D:
	var _rects: Array[Dictionary] = []
	var _pal: PaletteData = null

	func update_data(rects: Array[Dictionary], pal: PaletteData) -> void:
		_rects = rects
		_pal = pal
		queue_redraw()

	func _draw() -> void:
		if _pal == null:
			return
		for item in _rects:
			var pos: Vector2 = item["pos"]
			var sz: Vector2 = item["size"]
			var one_way: bool = bool(item["one_way"])
			var r := Rect2(pos - sz * 0.5, sz)
			var fill: Color = _pal.platform_fill if one_way else _pal.terrain_fill
			draw_rect(r, fill)
			# Borde luminoso superior estilo Silksong para legibilidad instantanea
			draw_rect(Rect2(r.position, Vector2(sz.x, 4.0 if one_way else 5.0)), _pal.terrain_rim)
			if not one_way:
				draw_rect(r, _pal.terrain_rim * Color(1, 1, 1, 0.25), false, 1.5)

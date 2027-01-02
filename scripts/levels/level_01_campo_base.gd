extends LevelBase
## Nivel 1 — Campo Base (con Arena de Jefe contigua en la misma escena).
## Acto 1: Terreno plano + plataformas runicas sobre fosas con pinchos + Barredores (solo y grupo de 3) + interruptor.
## Acto 2: Espectro (picada y 3s vulnerable en tierra) + Tanks (individual y duo coordinado) + checkpoint.
## Acto 3: Puerta de cierre contigua + camara limitada a la Arena + BossCampoBase (Idle, Move, DefendSave, Hurt).

@export var enable_10s_rule: bool = true
@export var critical_timer_duration: float = 5.0

const ARENA_LEFT_X: float = 2480.0
const ARENA_RIGHT_X: float = 3760.0
const ARENA_ENTRY_X: float = 2590.0

var boss_cb: BossCampoBase = null
var lock_door: ArenaLockDoor = null
var _critical_active: bool = false
var _critical_time_left: float = 0.0
var _arena_locked: bool = false

func _build_level() -> void:
	level_width = ARENA_RIGHT_X
	boss_trigger_x = ARENA_ENTRY_X
	cam.limit_left = 0
	cam.limit_right = int(ARENA_RIGHT_X)
	add_wall_bounds(1100.0)

	# ==================== ACTO 1: Inicio, fosas con pinchos y Barredores ====================
	add_solid(Vector2(360, 675), Vector2(720, 90))   # Terreno inicio (0..720)
	# Fosa 1 con pinchos letales (720..1020)
	add_solid(Vector2(870, 725), Vector2(300, 40))
	_spawn_spikes(Vector2(870, 692), 280.0)
	add_solid(Vector2(840, 550), Vector2(220, 22), true) # Plataforma runica alcanzable corriendo sin detenerse

	add_solid(Vector2(1380, 675), Vector2(720, 90))  # Zona Barredores (1020..1740)
	add_solid(Vector2(1280, 480), Vector2(200, 22), true)
	add_solid(Vector2(1560, 400), Vector2(180, 22), true)

	spawn_hint(Vector2(210, 515), "A/D mover • Espacio saltar • F/Clic cargar tiro")
	spawn_hint(Vector2(540, 515), "G/Clic Der.: Recall • F10: Toggle regla 5s")
	spawn_hint(Vector2(1140, 515), "Barredores: inmunes durante barrido (2s), vulnerables al parar")

	# Barredor solitario + grupo coordinado de 3
	spawn_enemy("sweeper_enemy", Vector2(1180, 616))
	var s1 := spawn_enemy("sweeper_enemy", Vector2(1410, 616)) as SweeperEnemy
	var s2 := spawn_enemy("sweeper_enemy", Vector2(1520, 616)) as SweeperEnemy
	var s3 := spawn_enemy("sweeper_enemy", Vector2(1630, 616)) as SweeperEnemy
	if s1 != null:
		s1.state_timer = 1.6
	if s2 != null:
		s2.dir = -1.0
	if s3 != null:
		s3.patrol_left_offset = -90.0
		s3.patrol_right_offset = 90.0

	# Mini-reto interruptor + compuerta hacia Acto 2
	spawn_switch(Vector2(1560, 320), "cb_act1")
	spawn_gate(Vector2(1720, 535), "cb_act1", Vector2(28, 190))
	spawn_checkpoint(Vector2(1800, 596))

	# ==================== ACTO 2: Espectro, fosa 2, Tanks y puerta de arena ====================
	add_solid(Vector2(1880, 675), Vector2(280, 90))  # 1740..2020
	spawn_bounce_pad(Vector2(1940, 622), 92.0, -750.0)

	# Fosa 2 con pinchos letales (2020..2180)
	add_solid(Vector2(2100, 725), Vector2(160, 40))
	_spawn_spikes(Vector2(2100, 692), 144.0)
	add_solid(Vector2(2100, 495), Vector2(130, 22), true)

	add_solid(Vector2(2460, 675), Vector2(560, 90))  # 2180..2740 (Espectro + Tanks)
	# Espectro individual sobre el tramo
	var specter := spawn_enemy("specter_enemy", Vector2(2180, 340)) as SpecterEnemy
	if specter != null:
		specter.ground_y = 610.0

	# Tanks (individual + coordinado)
	var t1 := spawn_enemy("tank_enemy", Vector2(2330, 606)) as TankEnemy
	if t1 != null:
		t1.patrol_left_offset = -100.0
		t1.patrol_right_offset = 100.0
	spawn_hint(Vector2(2320, 465), "Tank: 1.er disparo desorienta, 2.º derrota • Espectro: 3s vulnerable en tierra")

	spawn_checkpoint(Vector2(2440, 596))

	# ==================== ACTO 3: Arena del Jefe contigua (2480..3760) ====================
	lock_door = ArenaLockDoor.new()
	lock_door.position = Vector2(ARENA_LEFT_X + 16.0, 470.0)
	lock_door.gate_size = Vector2(32, 340)
	lock_door.accent_color = palette.accent_primary
	add_child(lock_door)

	# Suelo y techo contiguos de la Arena del Jefe
	add_solid(Vector2(3120, 675), Vector2(1280, 90)) # 2480..3760
	add_solid(Vector2(3120, -24), Vector2(1280, 48))
	add_solid(Vector2(2880, 490), Vector2(180, 22), true)
	add_solid(Vector2(3160, 415), Vector2(160, 22), true)

	# Segundo Tank antes de entrar en la arena (coordinado con Acto 2)
	var t2 := spawn_enemy("tank_enemy", Vector2(2620, 606)) as TankEnemy
	if t2 != null:
		t2.patrol_left_offset = -90.0
		t2.patrol_right_offset = 90.0

	# Lanzador y Balon
	spawn_shooter(Vector2(180, 580))
	spawn_ball(Vector2(236, 570))

	# Esqueleto del Jefe Final (Portero / Guardian)
	var boss_ps := load("res://scenes/actors/boss_campo_base.tscn") as PackedScene
	boss_cb = boss_ps.instantiate() as BossCampoBase
	boss_cb.global_position = Vector2(3420, 580)
	boss_cb.arena_left_limit = 2940.0
	boss_cb.arena_right_limit = 3560.0
	add_child(boss_cb)

	spawn_goal_zone(Vector2(3680, 520), Vector2(72, 220))

func _wire_actors() -> void:
	super._wire_actors()
	if shooter != null:
		shooter.ball_ejected_by_hit.connect(_on_ball_ejected_by_hit)
		shooter.ball_collected.connect(_on_ball_recovered)
	if boss_cb != null:
		boss_cb.ball = ball
		boss_cb.shooter_ref = shooter
		boss_cb.boss_phase_changed.connect(func(ph: int, nm: String) -> void:
			hud.show_boss(nm, ph, boss_cb.hp, boss_cb.max_hp)
		)
		boss_cb.health_changed.connect(func(c: int, m: int) -> void:
			hud.update_boss_hp(c, m)
		)
		boss_cb.actor_defeated.connect(_on_boss_defeated)
	hud.set_mode_info("CAMPAÑA • NIVEL 1", "Campo Base")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _match_ended or get_tree().paused:
		return

	# Si el jugador recupero el balon (via Recall o contacto), cancelar contador 10s
	if _critical_active and shooter != null and shooter.has_ball:
		_on_ball_recovered()

	# Actualizacion del contador critico de 10 s (solo activo si enable_10s_rule es true)
	if _critical_active:
		if not enable_10s_rule:
			hud.set_critical_countdown(false, 0.0, false)
		else:
			_critical_time_left -= delta
			hud.set_critical_countdown(true, _critical_time_left, true)
			if _critical_time_left <= 0.0:
				_trigger_10s_checkpoint_reset()

	# Activacion de Arena contigua y cierre de puerta en Acto 3
	if not _arena_locked and shooter != null and shooter.global_position.x >= ARENA_ENTRY_X:
		_arena_locked = true
		if lock_door != null:
			lock_door.lock_door()
		cam.limit_left = int(ARENA_LEFT_X)
		cam.limit_right = int(ARENA_RIGHT_X)
		cam.secondary_target = boss_cb
		shooter.spawn_pos = Vector2(2620, 580)
		if boss_cb != null:
			boss_cb.activate_boss(shooter, ball)
		hud.show_banner("ARENA DEL GUARDIÁN", palette.accent_primary)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		if kev.physical_keycode == KEY_F10:
			enable_10s_rule = not enable_10s_rule
			var state_txt: String = "ACTIVA" if enable_10s_rule else "DESACTIVADA"
			hud.show_banner("REGLA 5s: %s" % state_txt, UIStyle.GOLD)
			hud.set_critical_countdown(_critical_active, _critical_time_left, enable_10s_rule)

func _on_ball_ejected_by_hit() -> void:
	if not enable_10s_rule:
		return
	_critical_active = true
	_critical_time_left = critical_timer_duration
	hud.set_critical_countdown(true, _critical_time_left, true)
	GameFeel.spawn_popup(self, shooter.global_position + Vector2(0, -60), "¡BALÓN PERDIDO!", UIStyle.CRIMSON, 17)

func _on_ball_recovered() -> void:
	_critical_active = false
	_critical_time_left = 0.0
	hud.set_critical_countdown(false, 0.0, enable_10s_rule)

func _trigger_10s_checkpoint_reset() -> void:
	_on_ball_recovered()
	if shooter != null:
		shooter.global_position = shooter.spawn_pos
		shooter.velocity = Vector2.ZERO
		if ball != null:
			ball.reset_to(shooter.spawn_pos + Vector2(40, -14))
		AudioManager.play_sfx("recall")
		GameFeel.spawn_ring(self, shooter.spawn_pos, UIStyle.GOLD, 64.0, 0.35)
		hud.show_banner("TIEMPO AGOTADO — CHECKPOINT (SIN DAÑO)", UIStyle.GOLD)

func _on_goal_scored(scorer_team: String) -> void:
	if _match_ended:
		return
	if boss_cb != null and _arena_locked and scorer_team == "shooter":
		var info := DamageInfo.create(2, Vector2(0, -240), "shooter", "charged", 0.4, boss_cb.global_position)
		boss_cb.take_damage(info)
		if ball != null and shooter != null and not _match_ended:
			ball.reset_to(shooter.spawn_pos + Vector2(56, -24))
		return
	super._on_goal_scored(scorer_team)

func _spawn_spikes(pos: Vector2, width_px: float) -> SpikeHazard:
	var sp := SpikeHazard.new()
	sp.position = pos
	sp.width = width_px
	sp.hazard_color = palette.hazard_color
	add_child(sp)
	sp.player_spiked.connect(func(_s: ShooterActor) -> void:
		_on_ball_recovered()
	)
	return sp

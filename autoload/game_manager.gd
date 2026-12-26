extends Node
## GameManager: estado global de partida, catalogo de niveles/arenas, roles Versus y estadisticas.

enum GameMode { CAMPAIGN, VERSUS_CPU, VERSUS_P2 }
enum PlayerRole { SHOOTER, GOALIE }
enum MatchOutcome { NONE, VICTORY, DEFEAT, DRAW }

const VERSUS_ROUNDS_TO_WIN: int = 3
const VERSUS_MAX_ROUNDS: int = 5
const VERSUS_ROUND_DURATION: float = 60.0

signal stats_updated
signal round_score_changed(p1_score: int, p2_score: int, round_index: int)

var current_mode: GameMode = GameMode.CAMPAIGN
var p1_role: PlayerRole = PlayerRole.SHOOTER
var p2_role: PlayerRole = PlayerRole.GOALIE
var current_level_index: int = 0
var current_arena_index: int = 0
var current_level_data: LevelData = null
var last_outcome: MatchOutcome = MatchOutcome.NONE
var last_winner_label: String = ""

# Marcadores Versus
var p1_score: int = 0
var p2_score: int = 0
var current_round: int = 1

# Estadisticas de partida
var shots_fired: int = 0
var saves_made: int = 0
var elapsed_time: float = 0.0
var counters_landed: int = 0
var enemies_defeated: int = 0

var campaign_levels: Array[String] = [
	"res://resources/levels/lvl_01_citadel.tres",
	"res://resources/levels/lvl_02_forge.tres",
	"res://resources/levels/lvl_03_nexus.tres",
]

var versus_arenas: Array[String] = [
	"res://resources/levels/arena_01_citadel.tres",
	"res://resources/levels/arena_02_forge.tres",
	"res://resources/levels/arena_03_nexus.tres",
]

func get_campaign_level_data(idx: int) -> LevelData:
	var clamped: int = clampi(idx, 0, campaign_levels.size() - 1)
	return load(campaign_levels[clamped]) as LevelData

func get_versus_arena_data(idx: int) -> LevelData:
	var clamped: int = clampi(idx, 0, versus_arenas.size() - 1)
	return load(versus_arenas[clamped]) as LevelData

func reset_match_stats() -> void:
	shots_fired = 0
	saves_made = 0
	elapsed_time = 0.0
	counters_landed = 0
	enemies_defeated = 0
	last_outcome = MatchOutcome.NONE
	last_winner_label = ""
	stats_updated.emit()

func reset_versus_scores() -> void:
	p1_score = 0
	p2_score = 0
	current_round = 1
	round_score_changed.emit(p1_score, p2_score, current_round)

func start_campaign(level_idx: int) -> void:
	current_mode = GameMode.CAMPAIGN
	p1_role = PlayerRole.SHOOTER
	p2_role = PlayerRole.GOALIE
	current_level_index = clampi(level_idx, 0, campaign_levels.size() - 1)
	current_level_data = get_campaign_level_data(current_level_index)
	reset_match_stats()
	reset_versus_scores()
	if current_level_data != null:
		SceneManager.change_scene(current_level_data.scene_path)

func start_versus(mode: GameMode, arena_idx: int, role_p1: PlayerRole) -> void:
	current_mode = mode
	p1_role = role_p1
	p2_role = PlayerRole.GOALIE if role_p1 == PlayerRole.SHOOTER else PlayerRole.SHOOTER
	current_arena_index = clampi(arena_idx, 0, versus_arenas.size() - 1)
	current_level_data = get_versus_arena_data(current_arena_index)
	reset_match_stats()
	reset_versus_scores()
	if current_level_data != null:
		SceneManager.change_scene(current_level_data.scene_path)

func restart_current() -> void:
	if current_mode == GameMode.CAMPAIGN:
		start_campaign(current_level_index)
	else:
		start_versus(current_mode, current_arena_index, p1_role)

func has_next_campaign_level() -> bool:
	return current_mode == GameMode.CAMPAIGN and current_level_index + 1 < campaign_levels.size()

func start_next_campaign_level() -> void:
	if has_next_campaign_level():
		start_campaign(current_level_index + 1)

func register_shot() -> void:
	shots_fired += 1
	stats_updated.emit()

func register_save() -> void:
	saves_made += 1
	stats_updated.emit()

func register_counter() -> void:
	counters_landed += 1
	stats_updated.emit()

func register_enemy_defeated() -> void:
	enemies_defeated += 1
	stats_updated.emit()

func finish_campaign(victory: bool) -> void:
	last_outcome = MatchOutcome.VICTORY if victory else MatchOutcome.DEFEAT
	last_winner_label = "Victoria en Campaña" if victory else "Derrota"
	if victory and current_level_data != null:
		SaveManager.record_best_time(current_level_data.id, elapsed_time)
		if current_level_index + 1 < campaign_levels.size():
			SaveManager.unlock_level(current_level_index + 1)
	AudioManager.play_sfx("victory" if victory else "defeat")

func register_versus_point(p1_won_round: bool) -> bool:
	if p1_won_round:
		p1_score += 1
	else:
		p2_score += 1
	current_round += 1
	round_score_changed.emit(p1_score, p2_score, current_round)
	if p1_score >= VERSUS_ROUNDS_TO_WIN:
		last_outcome = MatchOutcome.VICTORY
		last_winner_label = "Gana Jugador 1"
		AudioManager.play_sfx("victory")
		return true
	if p2_score >= VERSUS_ROUNDS_TO_WIN:
		last_outcome = MatchOutcome.DEFEAT if current_mode == GameMode.VERSUS_CPU else MatchOutcome.VICTORY
		last_winner_label = "Gana CPU" if current_mode == GameMode.VERSUS_CPU else "Gana Jugador 2"
		AudioManager.play_sfx("defeat" if current_mode == GameMode.VERSUS_CPU else "victory")
		return true
	if current_round > VERSUS_MAX_ROUNDS:
		if p1_score > p2_score:
			last_outcome = MatchOutcome.VICTORY
			last_winner_label = "Gana Jugador 1"
		elif p2_score > p1_score:
			last_outcome = MatchOutcome.DEFEAT if current_mode == GameMode.VERSUS_CPU else MatchOutcome.VICTORY
			last_winner_label = "Gana CPU" if current_mode == GameMode.VERSUS_CPU else "Gana Jugador 2"
		else:
			last_outcome = MatchOutcome.DRAW
			last_winner_label = "Empate"
		AudioManager.play_sfx("victory" if last_outcome != MatchOutcome.DEFEAT else "defeat")
		return true
	return false

func finish_versus_draw() -> void:
	last_outcome = MatchOutcome.DRAW
	last_winner_label = "Empate por Tiempo"
	AudioManager.play_sfx("goal")

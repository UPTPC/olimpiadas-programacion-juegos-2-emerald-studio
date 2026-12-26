class_name LevelData
extends Resource
## Metadata de un nivel de Campana o arena de Versus.

@export var id: String = "lvl_01_citadel"
@export var index: int = 0
@export var title: String = "Ciudadela Esmeralda"
@export var subtitle: String = "Vitrales Antiguos y Niebla"
@export var is_versus: bool = false
@export var scene_path: String = "res://scenes/levels/campaign/level_01_citadel.tscn"
@export var palette: PaletteData
@export var boss_data: BossData
@export var shot_params: ShotParams
@export var unlock_index: int = 0
@export var par_time_seconds: float = 95.0

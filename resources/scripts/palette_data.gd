class_name PaletteData
extends Resource
## Paleta cromatica y de atmosfera para un mundo tematico.
## Permite intercambiar estetica completa sin duplicar logica de nivel.

@export var theme_name: String = "Ciudadela Esmeralda"
@export var sky_top: Color = Color(0.04, 0.09, 0.09, 1.0)
@export var sky_bottom: Color = Color(0.08, 0.19, 0.17, 1.0)
@export var far_silhouette: Color = Color(0.06, 0.13, 0.12, 1.0)
@export var mid_silhouette: Color = Color(0.09, 0.18, 0.16, 1.0)
@export var terrain_fill: Color = Color(0.07, 0.10, 0.10, 1.0)
@export var terrain_rim: Color = Color(0.17, 0.90, 0.61, 1.0)
@export var platform_fill: Color = Color(0.11, 0.17, 0.16, 1.0)
@export var accent_primary: Color = Color(0.17, 0.90, 0.61, 1.0)
@export var accent_secondary: Color = Color(0.91, 0.82, 0.61, 1.0)
@export var hazard_color: Color = Color(0.91, 0.29, 0.37, 1.0)
@export var ambient_particle_color: Color = Color(0.35, 1.0, 0.72, 0.45)
@export var vignette_strength: float = 0.42
@export var music_theme_id: int = 0

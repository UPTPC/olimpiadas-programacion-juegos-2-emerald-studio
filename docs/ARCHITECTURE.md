# Arquitectura Técnica — Goalie Simulator - Smaragdus

## Autoload Singletons
| Singleton | Responsabilidad |
| :--- | :--- |
| `SaveManager` | Persistencia en `user://save.cfg` (audio, pantalla, VSync, desbloqueos, tiempos récord, rebinds) y registro determinista de `InputMap`. |
| `AudioManager` | Buses `Master`, `Music` y `SFX`, pooling de 12 reproductores SFX y reproducción de loops musicales procedurales. |
| `GameManager` | Estado global (`CAMPAIGN`, `VERSUS_CPU`, `VERSUS_P2`), roles P1/P2, estadísticas de partida, rondas Versus y progresión. |
| `SceneManager` | Transiciones suaves fade obsidiana/esmeralda, gestión de pausa y pila de modales (`help_panel`, `settings_panel`). |

## Capas de Física
| Bit | Nombre | Uso |
| :---: | :--- | :--- |
| 1 | `world` | Suelos, paredes y bloques sólidos |
| 2 | `one_way` | Plataformas atravesables desde abajo |
| 3 | `player_shooter` | Cuerpo del Lanzador |
| 4 | `player_goalie` | Cuerpo del Portero / Jefe |
| 5 | `enemies` | Enemigos menores |
| 6 | `ball` | El Balón |
| 7 | `mechanisms` | Interruptores/dianas |
| 8 | `hazards` | Peligros y láseres |
| 9 | `goal_zone` | Volumen de gol |

## Recursos (`Resource` / `.tres`)
- `PaletteData`: paleta cromática, viñeta e ID de música por mundo.
- `ShotParams`: velocidades, gravedad por tipo de tiro, efecto Magnus, rebote, *Recall* y *Ball Hop*.
- `BossData`: nombre, HP, umbrales de fase 2/3, velocidades, probabilidad de contraataque y ráfaga de orbes.
- `LevelData`: metadata del nivel/arena, ruta de escena, paleta, jefe y tiempo par.

## Prevención de Softlocks
- `Recall` (`G` / Clic Der.) devuelve el balón al Lanzador desde cualquier punto tras enfriamiento corto (`0.45s`).
- Si el balón cae fuera de límites (`y > 1400`), vuelve automáticamente a `safe_origin`.
- Si el jugador cae al vacío (`y > 900`), reaparece en el último `CheckpointFlag`.
- El botón de Pausa (`Esc` / `P`) permite reiniciar nivel/ronda en cualquier momento.

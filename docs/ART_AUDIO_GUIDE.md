# Guía de Integración de Arte y Audio — Emerald Studio

## Arte (reemplazo de siluetas procedurales)
Los actores utilizan `ActorVisual` (`res://scripts/actors/actor_visual.gd`) con los 8 estados obligatorios:
`Idle`, `Run`, `JumpFall`, `ChargeShot`, `ShootSave`, `Hurt`, `StunRecover`, `VictoryDefeat`.

Pasos para insertar sprites finales:
1. Exporta hojas PNG con fondo transparente a `res://assets/sprites/<actor>/`.
2. Añade un `AnimatedSprite2D` hijo al `.tscn` correspondiente (`shooter.tscn`, `goalie.tscn`, `boss_goalie.tscn`) usando exactamente los 8 nombres de animación anteriores.
3. Marca `use_procedural = false` en el nodo `Visual`.
4. Conecta la señal `state_changed` de `ActorBase` a `animated_sprite.play(new_state)`.

## Audio (reemplazo de síntesis procedural)
Actualmente `ProceduralAudio` (`res://scripts/utils/procedural_audio.gd`) sintetiza WAV PCM en memoria para:
- **SFX:** `jump`, `land`, `shoot`, `shoot_charged`, `shoot_curve`, `bounce`, `save`, `counter`, `shield`, `shield_break`, `hurt`, `stun`, `switch`, `recall`, `goal`, `victory`, `defeat`, `ui_move`, `ui_confirm`, `ui_back`, `enemy_down`, `boss_phase`.
- **Música:** `theme_id` `-1` (Menú), `0` (Ciudadela Esmeralda), `1` (Forja Cobalto), `2` (Nexo Carmesí).

Para sustituir cualquier sonido: coloca el `.ogg`/`.wav` en `res://assets/audio/` y cárgalo en `AudioManager._sfx_bank[id]` o `AudioManager._music_bank[theme_id]`.

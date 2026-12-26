# Sprites Placeholder — Emerald Studio

Todos los personajes, enemigos, balón y fondos actuales se renderizan de forma procedural en alta legibilidad (`scripts/actors/actor_visual.gd`, `scenes/ball/ball.gd`, `scripts/utils/parallax_backdrop.gd`) para permitir jugar y iterar inmediatamente.

Para reemplazarlos por arte final:
1. Coloca tus hojas de sprites en `res://assets/sprites/{shooter,goalie,boss,enemies,ball}/`.
2. Crea un nodo `AnimatedSprite2D` como hijo del actor con las animaciones exactas:
   - `Idle`, `Run`, `JumpFall`, `ChargeShot`, `ShootSave`, `Hurt`, `StunRecover`, `VictoryDefeat`.
3. En el nodo `Visual` (`ActorVisual`), cambia `use_procedural = false`.

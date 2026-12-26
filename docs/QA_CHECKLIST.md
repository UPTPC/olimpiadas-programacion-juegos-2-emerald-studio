# Checklist de QA — Goalie Simulator - Smaragdus

## Core y Game Feel (Hito 1)
- [ ] El Lanzador se mueve con `A/D`, salta con *coyote time* y *jump buffer*.
- [ ] Apuntado libre con ratón y respaldo direccional en 1J.
- [ ] Tiro normal (`F`/Clic), tiro cargado (oro) y tiro con efecto (`E`/`Shift`, cian).
- [ ] *Ball Hop* funciona al caer sobre el balón en el aire.
- [ ] *Recall* (`G`/Clic Der.) recupera el balón sin *softlocks* incluso tras rebotes lejanos.
- [ ] Los 8 estados se reflejan visualmente (`Idle`, `Run`, `JumpFall`, `ChargeShot`, `ShootSave`, `Hurt`, `StunRecover`, `VictoryDefeat`).

## Portero, Enemigos, Jefe y Audio (Hito 2)
- [ ] El Portero ejecuta atajada, escudo (con drenaje/rotura/stun) y contraataque carmesí.
- [ ] `TurretBouncer`, `PatrolDrone` y `MobileShield` (vulnerable por espalda o tiro cargado) funcionan y suman al contador de enemigos.
- [ ] `BossGoalie` transita por Fase 1 → Fase 2 (escudo) → Fase 3 (salto sísmico + orbes).
- [ ] Audio SFX y música ambiental suenan balanceados sin saturación.

## UI, Ayudas y Guardado (Hito 3)
- [ ] Splash de Emerald Studio se puede saltar con tecla/clic.
- [ ] Menú Principal accede a Campaña, Versus, Selección, Gym, Ayuda, Ajustes, Créditos y Salir.
- [ ] Ayuda contiene 4 pestañas (Controles, Reglas, Mecánicas del Balón, Glosario).
- [ ] Ajustes aplica Master/Música/SFX, Pantalla Completa, VSync y reasignación de teclas.
- [ ] Menú de Pausa abre Ayuda Rápida y Ajustes como modales sin perder estado.
- [ ] `user://save.cfg` conserva ajustes, desbloqueos y mejores tiempos tras reiniciar.

## Campaña y Versus (Hito 4)
- [ ] Nivel 1 (Ciudadela Esmeralda) muestra tutoriales diegéticos y desbloquea Nivel 2 al vencer al jefe.
- [ ] Nivel 2 (Forja Cobalto) integra engranajes móviles y `MobileShield`.
- [ ] Nivel 3 (Nexo Carmesí) integra láseres cíclicos y plataformas efímeras.
- [ ] Versus Local funciona en `P1 vs CPU` y `P1 vs P2` (teclado compartido / gamepads), ambos roles (Lanzador/Portero), 5 rondas (primero en 3) y caso de Empate por tiempo.
- [ ] Smoke test headless pasa con código de salida `0`.

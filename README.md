# Nombre del Proyecto
Goaile Simulator - Smaragdus

# Nombre del Equipo
Emerald Studio

# Integrantes
- Ashley-2709 (@Ashley-2709) (Capitán) [Capitán / Líder Técnico]
- Francisco Polanco (@franciscopolanco806-sudo) [Documentador / Presentación]
- Josmairy Tineo (@josmairy11) [Programador Frontend]
- Klaurimar Marín (@klaurimarmarin16-bot) [Diseñador UI/UX]
- Anyelbert Goncalves (@Anyelbert) [Programador Backend]
- Santiago Cedeño (@cedesanmir-hub) [Verificador / QA (Pruebas)]

# Descripción del Proyecto
Videojuego 2D de plataformas y acción estilizada que reinventa la dinámica de lanzador y portería. El jugador usa el balón para resolver obstáculos, combatir y enfrentar guardianes en niveles variados, con modos Campaña y Versus local (P1 vs. P2 / CPU), desarrollado por Emerald Studio..

# Despliegue
- **Repositorio oficial:** https://github.com/UPTPC/olimpiadas-programacion-juegos-2-emerald-studio
- **Olimpiada:** Olimpiadas de Programación de Juegos 2027
- **Rama de despliegue en tiempo real:** `produccion`
- **URL de despliegue en vivo:** *(Colocar aquí el enlace del despliegue cuando esté disponible)*

# Tecnologia Utilizada
- **Motor:** Godot Engine `4.7.2-stable` (`GL Compatibility`, `1280×720` 16:9, `canvas_items / expand`).
- **Lenguaje:** GDScript modular desacoplado por señales y recursos (`Resource` / `.tres`).
- **Arte y Audio:** Siluetas vectoriales/procedurales originales y síntesis PCM procedural interna (`ProceduralAudio`), sin recursos de terceros con derechos restringidos.
- **Persistencia:** `ConfigFile` local (`user://save.cfg`) para ajustes de audio, pantalla, VSync, reasignación de teclas, desbloqueos y mejores tiempos.
- **Control de versiones:** Git y GitHub con flujo por ramas (`feat/*` → `avance` → `main`).

## Cómo Ejecutar y Probar
1. Abre **Godot 4.7.2-stable** e importa `project.godot`.
2. Pulsa **F5** para iniciar desde el *Splash* de Emerald Studio.
3. **Pruebas automatizadas *headless*:**
   ```powershell
   & "C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "." "res://scripts/utils/smoke_test_runner.tscn"
   & "C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "." "res://scripts/utils/regression_test.tscn"
   ```

## Controles Principales
- **P1 (Teclado / Ratón / Gamepad 0):** `A/D` mover, `W/Espacio` saltar, `F` o Clic Izq. cargar tiro / atajar, `G` o Clic Der. *Recall* / escudo, `E/Shift` tiro con efecto / dash de despeje.
- **P2 (Teclado compartido / Gamepad 1):** `Flechas` mover y saltar, `J` acción, `K` escudo / recall, `L` efecto / despeje.
- **Pausa:** `Esc` o `P` (`Start` en gamepad).

## Documentación Técnica
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — autoloads, capas físicas y sistema anti-*softlock*.
- [docs/ART_AUDIO_GUIDE.md](docs/ART_AUDIO_GUIDE.md) — reemplazo modular de sprites y audio.
- [docs/QA_CHECKLIST.md](docs/QA_CHECKLIST.md) — matriz de pruebas de QA.

---

## Reglas Oficiales de Participación y Evaluación

### 1. Licencia de Software Libre
Todo el código fuente, documentación y entregables de este repositorio deben publicarse y mantenerse bajo la **Licencia Pública General de GNU v3.0 (GNU GPL v3.0)**.

### 2. Propiedad Intelectual de Terceros
Se sugiere y advierte estrictamente **no utilizar audios, músicas, imágenes, tipografías ni videos que violen derechos de propiedad intelectual de terceros**. El uso de recursos sin licencia o con derechos de autor restringidos puede ser **causal directa de descalificación** de la competencia. Utiliza únicamente recursos propios, libres de regalías o con licencias compatibles verificables.

### 3. Criterios de Evaluación del Desarrollo
Durante la competencia se evaluará de forma continua:
- **Historial y calidad de los commits** (mensajes claros, progresión real del trabajo y participación de los integrantes).
- **Organización de las ramas** y flujo de integración.
- **Limpieza, orden y documentación** del código en producción.

### 4. Estructura y Uso Obligatorio de Ramas
- **`main` (Rama de Evaluación):** **Siempre se evalúa únicamente lo entregado en la rama `main`.** Asegúrate de fusionar (`merge`) aquí la versión estable y funcional antes del cierre de la competencia.
- **`avance` (Opcional):** Pueden utilizar de forma opcional una rama llamada `avance` para integrar y probar adelantos del equipo antes de pasarlos a `main`.
- **`produccion` (Despliegues en tiempo real):** Para realizar despliegues en tiempo real (Vercel, GitHub Pages u otro entorno), deben utilizar una rama llamada `produccion`.

---

## Guía Rápida de Trabajo con Git (HTTPS)

1. **Aceptar la invitación:** Antes de hacer `push`, acepta la invitación al repositorio en https://github.com/UPTPC/olimpiadas-programacion-juegos-2-emerald-studio/invitations.
2. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/UPTPC/olimpiadas-programacion-juegos-2-emerald-studio.git
   cd olimpiadas-programacion-juegos-2-emerald-studio
   ```
   *(Al hacer `push` por HTTPS, utiliza tu usuario de GitHub y tu Personal Access Token o el gestor de credenciales de tu editor).*
3. **Crear ramas de trabajo / `avance` / `produccion`:**
   ```bash
   git checkout -b avance
   git push -u origin avance
   ```
4. **Guardar avances y actualizar cambios del equipo:**
   ```bash
   git pull origin main
   git add .
   git commit -m "Descripción clara del avance"
   git push
   ```
5. **Entregar en `main`:**
   ```bash
   git checkout main
   git pull origin main
   git merge avance
   git push origin main
   ```

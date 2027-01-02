# Guía de Despliegue en GitHub Pages (PC y Celular)

## Por qué funciona sin errores en GitHub Pages
GitHub Pages no envía cabeceras `COOP/COEP`. Por eso `export_presets.cfg` exporta Godot **4.7.2-stable** en modo **Web sin hilos (`variant/thread_support = false`)**, con `html/canvas_resize_policy = 2` (adaptable) y `GL Compatibility`, funcionando tanto en navegadores de PC como en celulares.

---

## Opción 1 — Automática con GitHub Actions (recomendada)

1. **Activar GitHub Pages en GitHub (una sola vez, requiere permisos de admin en el repo):**
   - Abre el repositorio en GitHub → **Settings** → **Pages**.
   - En **Build and deployment → Source**, elige **`GitHub Actions`**.
2. **Publicar en la rama `produccion`:**
   ```powershell
   git checkout produccion
   git pull origin produccion
   git merge --no-ff avance -m "release: desplegar avance en produccion"
   git push origin produccion
   ```
3. **Ver el despliegue:**
   - Ve a la pestaña **Actions** → espera a que termine **Deploy Godot Web to GitHub Pages**.
   - Al terminar, GitHub mostrará la URL pública (usualmente `https://uptpc.github.io/olimpiadas-programacion-juegos-2-emerald-studio/`).
   - Copia esa URL en la sección `# Despliegue` del `README.md`.

*(También puedes lanzar el build manualmente desde **Actions → Deploy Godot Web to GitHub Pages → Run workflow**.)*

---

## Opción 2 — Exportar localmente desde Godot en Windows (si el repo no permite Actions)

1. En **Godot 4.7.2** → **Editor → Manage Export Templates → Download and Install** (descarga las plantillas de `4.7.2.stable`).
2. Ve a **Project → Export** → selecciona el preset **Web** (ya configurado en `export_presets.cfg`, con **Thread Support desactivado**).
3. Pulsa **Export Project…** y guarda en `build/web/index.html`.
4. Sube el contenido de `build/web/` (incluyendo un archivo vacío `.nojekyll`) a la raíz de una rama de despliegue (ej. `gh-pages` o `produccion`) y en **Settings → Pages → Source** elige **Deploy from a branch**.

---

## Notas para probar en celular y guardado independiente
- **Progreso independiente por jugador:** En Godot Web (HTML5), `user://save.cfg` se guarda automáticamente en el **IndexedDB local del navegador de cada visitante**. No existe sesión compartida: cada persona que abra el enlace tiene sus propios niveles desbloqueados, mejores tiempos, volúmenes y preferencia de controles táctiles.
- Gira el teléfono en **horizontal (landscape)** para mayor comodidad.
- Los **controles táctiles** (joystick + botones `TIRO` con arrastre para apuntar, `SALTO`, `RECALL`, `CURVA` y `||` Pausa) se muestran automáticamente en pantallas táctiles.
- Si quieres forzarlos o desactivarlos, entra en **Ajustes → Controles táctiles** (`Auto (móvil)` / `Siempre visibles` / `Ocultos`).
- El audio en navegadores móviles se habilita tras el primer toque en pantalla.

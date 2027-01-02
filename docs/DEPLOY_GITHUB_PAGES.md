# Guía de Despliegue en GitHub Pages (PC y Celular)

## Arquitectura de despliegue (UPTPC)
El portal de las Olimpiadas publica **la rama `produccion` (carpeta `/`, modo estático `legacy`)**. Por eso usamos este flujo automático sin permisos de admin:
- **`avance`:** contiene el código fuente de Godot + `.github/workflows/deploy-pages.yml`.
- **`produccion`:** contiene **únicamente el juego compilado en Web (HTML5)** (`index.html`, `index.js`, `index.wasm`, `index.pck`, `.nojekyll`), generado automáticamente por GitHub Actions en cada `push` a `avance`.
- **Compatibilidad:** exportado en Godot **4.7.2-stable** sin hilos (`variant/thread_support = false`), `ensureCrossOriginIsolationHeaders = false`, rutas relativas y `canvasResizePolicy = 2`, por lo que funciona en GitHub Pages bajo `/olimpiadas-programacion-juegos-2-emerald-studio/` tanto en PC como en celulares.

---

## Cómo actualizar el juego en vivo
1. Integra tus cambios en **`avance`** y haz `git push origin avance`.
2. GitHub Actions ejecuta **Deploy Godot Web to produccion** (~1 min) y actualiza automáticamente la rama **`produccion`**.
3. GitHub Pages sirve la nueva versión en:
   `https://uptpc.github.io/olimpiadas-programacion-juegos-2-emerald-studio/`

*(Si el portal alguna vez se desajusta: en `repositorio.uptpc.edu.ve/olimpiadas/reglas`, selecciona **Rama origen: `produccion`**, **Carpeta origen: `/ (raíz)`**, **Modo: `Automático`** y pulsa **Actualizar GitHub Pages**.)*

---

## Guardado independiente y controles móviles
- **Progreso independiente por jugador:** En Godot Web (HTML5), `user://save.cfg` se guarda automáticamente en el **IndexedDB local del navegador de cada visitante**. No existe sesión compartida: cada persona que abra el enlace tiene sus propios niveles desbloqueados, mejores tiempos, volúmenes y preferencia de controles táctiles.
- Gira el teléfono en **horizontal (landscape)** para mayor comodidad.
- Los **controles táctiles** (joystick + botones `TIRO` con arrastre para apuntar, `SALTO`, `RECALL`, `CURVA` y `||` Pausa) se muestran automáticamente en pantallas táctiles y pueden ajustarse en **Ajustes → Controles táctiles**.
- El audio en navegadores móviles se habilita tras el primer toque en pantalla.

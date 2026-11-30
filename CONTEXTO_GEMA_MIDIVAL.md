# CONTEXTO TÉCNICO INTEGRAL — PROYECTO MIDIVAL (FUENTE ÚNICA DE VERDAD)

> **Estado del documento:** Regeneración completa actualizada sobre el código fuente real del repositorio `res://` tras la serie **Fase 8 (8.1 a 8.9)** y extensiones activas hasta **Fase 11** (`project.godot`, `Autoloads`, `Resources`, `scenes/`, `tests/AutomatedTestRunner.gd`).
> **Propósito:** Servir como Fuente Única de Verdad (Single Source of Truth) para evitar duplicación de variables, nombres de nodos, señales, fórmulas o rutas en futuros prompts y revisiones de arquitectura.

---

## Sección 1: Árbol completo y actualizado de directorios (`res://`)

Inventario real del repositorio (excluyendo `.godot/`, `.codebase-memory/`, `.vscode/` y `.git/`): **39** scripts `.gd`, **21** escenas `.tscn`, **6** modelos `.glb`, **12** texturas `.png`, **40** metadatos `.uid`, **19** archivos `.import` y **25** archivos de configuración/datos/binarios/documentación.

```text
res://
├── assets/
│   ├── audio/
│   │   ├── music/
│   │   │   └── .gitkeep
│   │   └── sfx/
│   │       └── .gitkeep
│   ├── models/
│   │   ├── .gitkeep
│   │   ├── barbaro.glb
│   │   ├── barbaro.glb.import
│   │   ├── barbaro_shaded.glb
│   │   ├── barbaro_shaded.glb.import
│   │   ├── barbaro_shaded_shaded.png
│   │   ├── barbaro_shaded_shaded.png.import
│   │   ├── barbaro_texture_diffuse.png
│   │   ├── barbaro_texture_diffuse.png.import
│   │   ├── barbaro_texture_metallic-texture_roughness.png
│   │   ├── barbaro_texture_metallic-texture_roughness.png.import
│   │   ├── barbaro_texture_normal.png
│   │   ├── barbaro_texture_normal.png.import
│   │   ├── caballero.glb
│   │   ├── caballero.glb.import
│   │   ├── caballero_shaded.glb
│   │   ├── caballero_shaded.glb.import
│   │   ├── caballero_shaded_shaded.png
│   │   ├── caballero_shaded_shaded.png.import
│   │   ├── caballero_texture_diffuse.png
│   │   ├── caballero_texture_diffuse.png.import
│   │   ├── caballero_texture_metallic-texture_roughness.png
│   │   ├── caballero_texture_metallic-texture_roughness.png.import
│   │   ├── caballero_texture_normal.png
│   │   ├── caballero_texture_normal.png.import
│   │   ├── mago.glb
│   │   ├── mago.glb.import
│   │   ├── mago_shaded.glb
│   │   ├── mago_shaded.glb.import
│   │   ├── mago_shaded_shaded.png
│   │   ├── mago_shaded_shaded.png.import
│   │   ├── mago_texture_diffuse.png
│   │   ├── mago_texture_diffuse.png.import
│   │   ├── mago_texture_metallic-texture_roughness.png
│   │   ├── mago_texture_metallic-texture_roughness.png.import
│   │   ├── mago_texture_normal.png
│   │   └── mago_texture_normal.png.import
│   ├── textures/
│   │   └── .gitkeep
│   └── ui/
│       └── .gitkeep
├── autoloads/
│   ├── AudioManager.gd
│   ├── AudioManager.gd.uid
│   ├── CombatDatabase.gd
│   ├── CombatDatabase.gd.uid
│   ├── GameManager.gd
│   ├── GameManager.gd.uid
│   ├── SaveManager.gd
│   ├── SaveManager.gd.uid
│   ├── SignalBus.gd
│   └── SignalBus.gd.uid
├── resources/
│   ├── EnemyStats.gd
│   ├── EnemyStats.gd.uid
│   ├── RunRecord.gd
│   ├── RunRecord.gd.uid
│   ├── SpellData.gd
│   ├── SpellData.gd.uid
│   ├── WeaponData.gd
│   └── WeaponData.gd.uid
├── scenes/
│   ├── enemies/
│   │   ├── .gitkeep
│   │   ├── BossDragon.gd
│   │   ├── BossDragon.gd.uid
│   │   ├── BossIceGolem.gd
│   │   ├── BossIceGolem.gd.uid
│   │   ├── BossSkeletalSerpent.gd
│   │   ├── BossSkeletalSerpent.gd.uid
│   │   ├── EnemyBase.gd
│   │   ├── EnemyBase.gd.uid
│   │   ├── EnemyBase.tscn
│   │   ├── ForestEnemies.gd
│   │   ├── ForestEnemies.gd.uid
│   │   ├── MountainEnemies.gd
│   │   ├── MountainEnemies.gd.uid
│   │   ├── VolcanoEnemies.gd
│   │   └── VolcanoEnemies.gd.uid
│   ├── levels/
│   │   ├── .gitkeep
│   │   ├── LevelForest.gd
│   │   ├── LevelForest.gd.uid
│   │   ├── LevelForest.tscn
│   │   ├── LevelMountain.gd
│   │   ├── LevelMountain.gd.uid
│   │   ├── LevelMountain.tscn
│   │   ├── LevelVolcano.gd
│   │   ├── LevelVolcano.gd.uid
│   │   ├── LevelVolcano.tscn
│   │   ├── MuseumPodium.gd
│   │   ├── MuseumPodium.gd.uid
│   │   ├── MuseumPodium.tscn
│   │   ├── MuseumScene.gd
│   │   ├── MuseumScene.gd.uid
│   │   ├── MuseumScene.tscn
│   │   ├── ProceduralMapBuilder.gd
│   │   ├── ProceduralMapBuilder.gd.uid
│   │   ├── RaidAltar.gd
│   │   ├── RaidAltar.gd.uid
│   │   ├── RaidAltar.tscn
│   │   ├── WaveManager.gd
│   │   ├── WaveManager.gd.uid
│   │   ├── WaveManager.tscn
│   │   ├── WeaponUpgradeNode.gd
│   │   ├── WeaponUpgradeNode.gd.uid
│   │   └── WeaponUpgradeNode.tscn
│   ├── main/
│   │   ├── .gitkeep
│   │   ├── DeathVictoryScreen.gd
│   │   ├── DeathVictoryScreen.gd.uid
│   │   ├── DeathVictoryScreen.tscn
│   │   ├── HUD.gd
│   │   ├── HUD.gd.uid
│   │   ├── HUD.tscn
│   │   ├── MainMenu.gd
│   │   ├── MainMenu.gd.uid
│   │   ├── MainMenu.tscn
│   │   ├── PauseMenu.gd
│   │   ├── PauseMenu.gd.uid
│   │   ├── PauseMenu.tscn
│   │   ├── TabStatusPanel.gd
│   │   ├── TabStatusPanel.gd.uid
│   │   ├── TabStatusPanel.tscn
│   │   ├── UIKit.gd
│   │   └── UIKit.gd.uid
│   ├── player/
│   │   ├── .gitkeep
│   │   ├── BarbarianController.gd
│   │   ├── BarbarianController.gd.uid
│   │   ├── BarbarianPlayer.tscn
│   │   ├── KnightController.gd
│   │   ├── KnightController.gd.uid
│   │   ├── KnightPlayer.tscn
│   │   ├── PlayerBase.gd
│   │   ├── PlayerBase.gd.uid
│   │   ├── PlayerBase.tscn
│   │   ├── SorcererController.gd
│   │   ├── SorcererController.gd.uid
│   │   └── SorcererPlayer.tscn
│   └── weapons/
│       ├── .gitkeep
│       ├── ElementalProcessor.gd
│       ├── ElementalProcessor.gd.uid
│       ├── SpellCaster.gd
│       ├── SpellCaster.gd.uid
│       ├── WeaponProjectile.gd
│       ├── WeaponProjectile.gd.uid
│       └── WeaponProjectile.tscn
├── tests/
│   ├── AutomatedTestRunner.gd
│   ├── AutomatedTestRunner.gd.uid
│   └── AutomatedTestRunner.tscn
├── .editorconfig
├── .gitattributes
├── .gitignore
├── check_err.gd.uid
├── CONTEXTO_GEMA_MIDIVAL.md
├── export_presets.cfg
├── icon.svg
├── icon.svg.import
├── MIDival.console.exe
├── MIDival.console.exe~RFd3c11b.TMP
├── MIDival.exe
├── MIDival.pck
├── MIDival.sh
├── MIDival.x86_64
├── midival_data.json
├── node_3d.tscn
├── project.godot
└── test_output.log
```

### Resumen de módulos clave en `res://`
- **Modelos 3D y texturas (`res://assets/models/`):**
  - `caballero.glb` (fallback `caballero_shaded.glb`) + `caballero_shaded_shaded.png`, `caballero_texture_diffuse.png`, `caballero_texture_metallic-texture_roughness.png`, `caballero_texture_normal.png`
  - `barbaro.glb` (fallback `barbaro_shaded.glb`) + `barbaro_shaded_shaded.png`, `barbaro_texture_diffuse.png`, `barbaro_texture_metallic-texture_roughness.png`, `barbaro_texture_normal.png`
  - `mago.glb` (fallback `mago_shaded.glb`) + `mago_shaded_shaded.png`, `mago_texture_diffuse.png`, `mago_texture_metallic-texture_roughness.png`, `mago_texture_normal.png`
- **Autoloads (`res://autoloads/`):** `SignalBus.gd`, `CombatDatabase.gd`, `GameManager.gd`, `SaveManager.gd`, `AudioManager.gd`.
- **Resources (`res://resources/`):** `EnemyStats.gd`, `WeaponData.gd`, `SpellData.gd`, `RunRecord.gd`.
- **Jugador (`res://scenes/player/`):** `PlayerBase.{gd,tscn}`, `KnightController.gd`/`KnightPlayer.tscn`, `BarbarianController.gd`/`BarbarianPlayer.tscn`, `SorcererController.gd`/`SorcererPlayer.tscn`.
- **Armas y Elementales (`res://scenes/weapons/`):** `ElementalProcessor.gd`, `SpellCaster.gd`, `WeaponProjectile.{gd,tscn}`.
- **Enemigos y Jefes (`res://scenes/enemies/`):** `EnemyBase.{gd,tscn}`, `ForestEnemies.gd`, `MountainEnemies.gd`, `VolcanoEnemies.gd`, `BossDragon.gd`, `BossIceGolem.gd`, `BossSkeletalSerpent.gd`.
- **Niveles, Generación y Museo (`res://scenes/levels/`):** `ProceduralMapBuilder.gd`, `WaveManager.{gd,tscn}`, `WeaponUpgradeNode.{gd,tscn}`, `RaidAltar.{gd,tscn}`, `LevelForest.{gd,tscn}`, `LevelMountain.{gd,tscn}`, `LevelVolcano.{gd,tscn}`, `MuseumScene.{gd,tscn}`, `MuseumPodium.{gd,tscn}`.
- **Interfaz UI (`res://scenes/main/`):** `UIKit.gd`, `HUD.{gd,tscn}`, `TabStatusPanel.{gd,tscn}`, `PauseMenu.{gd,tscn}`, `DeathVictoryScreen.{gd,tscn}`, `MainMenu.{gd,tscn}`.
- **Pruebas automatizadas (`res://tests/`):** `AutomatedTestRunner.{gd,tscn}`.
- **Raíz del proyecto:** `project.godot`, `export_presets.cfg`, `midival_data.json`, `MIDival.sh`, `icon.svg`, `node_3d.tscn`, `MIDival.exe`, `MIDival.console.exe`, `MIDival.x86_64`, `MIDival.pck`.

---

## Sección 2: Reglas arquitectónicas innegociables y evolución del GDD (Fases 1 a 8.9 y extensiones Fases 9–11)

### Reglas arquitectónicas innegociables

| Área | Regla obligatoria verificada en código | Fuente exacta |
|---|---|---|
| **Renderizador y FPS** | `rendering/renderer/rendering_method="gl_compatibility"` (OpenGL 3.3 / ANGLE D3D11) sin shaders dependientes de Vulkan/`Forward+`; textura por defecto `default_texture_filter=0` (`TEXTURE_FILTER_NEAREST`). | `project.godot` |
| **Motor de físicas** | `physics/3d/physics_engine="Jolt Physics"` con gravedad estándar `9.8 m/s²` (`3d/default_gravity=9.8`). Bitmasks físicos en scripts: `collision_layer = 1` para terreno/obstáculos (`ProceduralMapBuilder.gd`), `collision_layer = 1 \| 2` en estructuras destructibles (`GoblinHutStructure`, `DwarfMineStructure`, `BonePileStructure`, `PlataformaDestructibleVolcanProc`), `collision_mask = 1 \| 4` en movimiento normal de `PlayerBase` (`0` en dash / vuelo debug), y `collision_layer = 0` en áreas y arbustos `"non_blocking_bushes"`. | `project.godot`, `PlayerBase.gd`, `ProceduralMapBuilder.gd`, `*Enemies.gd` |
| **Filtro visual pixel-art** | Todo material de escenario, armas, enemigos y modelos `.glb` fuerza `BaseMaterial3D.TEXTURE_FILTER_NEAREST` (o `filter_nearest` en shader espacial). Prohibido activar suavizado bilinear en personajes `.glb`. | `PlayerBase.gd`, `ProceduralMapBuilder.gd`, `project.godot` |
| **Tipado GDScript 2.0** | Tipado estático estricto en variables, parámetros, retornos (`func x() -> void:`) y diccionarios/arrays (`Array[Dictionary]`, etc.) para compilación limpia en modo headless y exportación sin errores de parseo. | Todos los `.gd` en `autoloads/`, `resources/`, `scenes/`, `tests/` |
| **Exportación portable** | `embed_pck=true` tanto en Windows Desktop (`./MIDival.exe`) como en Linux (`./MIDival.x86_64`), con `debug/export_console_wrapper=1` y arquitectura `"x86_64"`. | `export_presets.cfg`, `MIDival.sh` |
| **Persistencia JSON portable** | `SaveManager.gd` lee/escribe junto al ejecutable en builds exportados (`OS.get_executable_path().get_base_dir()`) o en `user://midival_data.json` en editor, con exactamente 3 llaves raíz: `"partida_activa"`, `"partidas_museo"` y `"controles_usuario"`. | `SaveManager.gd`, `midival_data.json` |
| **Compatibilidad de escenas y tests** | Conservar jerarquías y nodos requeridos por `AutomatedTestRunner.gd` (`VisualRoot/BodyMesh`, `HeadPivot/FirstPersonCamera`, `WeaponAttachment3P`, etc.) y nunca romper `recibir_dano` unificado. | `PlayerBase.gd`, `EnemyBase.gd`, `AutomatedTestRunner.gd` |

### Resumen técnico de evolución del GDD — Serie Fase 8 (8.1 a 8.9)

- **Fase 8.1 — Progresión roguelike infinita, regeneración pasiva y Hechicero de arma única:**
  - `GameManager.niveles_mejoras` almacena contadores repetibles infinitamente por mejora (ej. `"dano_arma"`, `"cadencia_arma"`, `"salud_maxima"`, `"vida_extra"`, `"regeneracion"`, `"dano_elemental"`, `"velocidad_movimiento"`, `"armadura"`, `"dano_magico"`, `"enfriamiento_hechizos"`, `"fuerza_salto"`).
  - En `CombatDatabase.gd` / `GameManager.gd`: `"vida_extra"` tiene `"probabilidad": 0.12` (y cooldown de nivel vía `puede_comprar_vida_extra()` / `"ultimo_nivel_compra_vida_extra"`), subir de nivel cura `100%` de salud y energía (`PlayerBase.gd`), y tras `4.0 s` (`DELAY_REGEN_SALUD_TRAS_DANO`) sin recibir daño se activa regeneración pasiva base por clase (`Caballero: 1.5 HP/s`, `Barbaro: 2.2 HP/s`, `Hechicero: 1.0 HP/s`, incrementable `+0.8 HP/s` con la mejora `"regeneracion"`).
  - `SorcererController.gd` y `CombatDatabase.gd` configuran al Hechicero como clase de **arma única** (`slot = "Principal"`, `arma_secundaria_equipada = null`, bastones/grimorios/orbes) con 3 hechizos iniciales: `"curacion"`, `"congelar_enemigos"`, `"efecto_aleatorio"`.

- **Fase 8.2 — Claridad de combate, feedback elemental y parry telegráfico:**
  - Flash blanco de impacto en enemigos (`DURACION_FLASH_DANO = 0.12 s`), `Label3D` flotantes codificados por color elemental/crítico sobre la escena activa, crosshair dinámico en `HUD.gd` según rango efectivo del arma y ventana de parry del enemigo apuntado.
  - VFX elementales adjuntos al objetivo vía `ElementalProcessor.RastreadorElemental` (`_ElementalStatusTracker` → `ElementalStatusVFXRoot`: `FireStatusParticles`, `PoisonStatusParticles`, `BleedStackOrb_1`, `BleedStackOrb_2`, más `ChainLightningArcVFX` y `BleedBurstVFX`) y destello telegráfico de parry en `EnemyBase.gd` (`ParryFlashVFX/ParryStarCore` estrella de 4 puntas + `ParryTimingRing` anillo convergente).

- **Fase 8.3 — Reasignación de controles, ayuda `[F1]`, pausa en `[Tab]` y soporte `[Esc]` en Museo:**
  - `UIKit.ACCIONES_REASIGNABLES` define las 13 acciones remapeables persistidas en `"controles_usuario"` de `midival_data.json` mediante `UIKit.RebindInputCapturer` (en grupo `"ui_rebind_capturers"`).
  - Teclas reservadas protegidas: `KEY_ESCAPE` y `KEY_F1` no pueden sobreescribirse durante el remapeo.
  - `PauseMenu.gd` expone `alternar_guia_controles_f1()` (modal rápido `[F1]`) y permite `[Esc]` dentro de `MuseumScene` para pausar/salir sin corromper `"partida_activa"`.
  - `TabStatusPanel.gd` pausa `get_tree().paused = true` sincronizando el visor 3D (`Character3DViewport`).

- **Fases 8.4 y 8.5 — IA Steering con sensores, estructuras destructibles, clusters 3D y mapas `3x3`:**
  - `EnemyBase.gd` construye `NavigationSensors` (`RayFront`, `RayLeft`, `RayRight`, `RayFloorHazard`), fuerza de separación entre aliados (`RADIO_SEPARACION_ALIADOS = 1.35`, `PESO_SEPARACION_ALIADOS = 1.6`), maniobra de desatasco (`UMBRAL_TIEMPO_ATASCO = 0.45`, `DISTANCIA_MINIMA_AVANCE_ATASCO = 0.18`, `DURACION_MANIOBRA_DESATASCO = 0.60`) y excepciones de colisión frente a `GRUPO_ARBUSTOS_NO_BLOQUEANTES` (`"non_blocking_bushes"`) e `"interactables"`.
  - Estructuras destructibles en biomas (`GoblinHutStructure`, `DwarfMineStructure`, `BonePileStructure`) unifican contrato `recibir_dano(cantidad, _tipo_ataque = "Fisico", _atacante = null)` en capas `1 \| 2` y grupos `["enemies", "destructible_platforms", ...]`.
  - `CombatDatabase.gd` coloca los escudos del Caballero en `slot = "Principal"`; `GameManager._transferir_progresion_arma()` conserva mejoras al cambiar de arma.
  - `WeaponUpgradeNode.gd` implementa modos `BAYA_CURATIVA` (`TIEMPO_RESPAWN_BAYA_SEG = 20.0 s`), `MATERIAL_ARMA` (`TIEMPO_RESPAWN_MATERIAL_SEG = 30.0 s`) y `PEDESTAL_ARMA` (`TIEMPO_RESPAWN_PEDESTAL_ARMA_SEG = 45.0 s`, `RONDA_MINIMA_PEDESTAL_ARMA = 4`, `PROBABILIDAD_APARICION_PEDESTAL_RONDA = 0.25`) con reubicación aleatoria (`proveedor_posicion_aleatoria`, `TIEMPO_REUBICACION_SIN_RECOLECTAR = 40.0 s`).
  - `ProceduralMapBuilder.gd` genera cuadrículas `3x3` (`CANTIDAD_FILAS = 3`, `CANTIDAD_COLUMNAS = 3`, `TAMANO_CELDA = 36.0 m` → `TAMANO_TOTAL_MAPA = 108.0 m`).

- **Fases 8.6 a 8.9 — Separación 1P/3P, HUD 3D, modelos `.glb` normalizados, shader humanoide GPU y deslizamiento físico:**
  - Anclajes estrictos de mano derecha vs mano izquierda en 1P y 3P (`WeaponAttachment1P`, `WeaponAttachmentLeft1P`, `WeaponAttachment3P`, `WeaponAttachmentLeft3P`, `WeaponAttachmentSecondary3P`) más recuadro 3D en HUD (`EquippedWeapon3DBox` / `Weapon3DViewport`).
  - Carga cacheada (`_cache_escenas_glb_clase` en `PlayerBase.gd`) de `.glb` (`caballero.glb`, `barbaro.glb`, `mago.glb` + fallbacks `_shaded.glb`), normalización AABB automática a `ALTURA_OBJETIVO_MODELO_CLASE = 1.78 m` con pies en `y = 0.0`, orientación hacia `-Z` y `TEXTURE_FILTER_NEAREST`.
  - `_obtener_shader_articulacion_glb()` aplica deformación por vértice OpenGL 3.3 (`gl_compatibility`) con uniforms anatómicos (`move_amount`, `walk_phase`, `sprint_amount`, `swing_right`, `swing_left`, `block_amount`, `slide_amount`, etc.) sin usar `MeshDataTool` por frame en CPU.
  - En `EstadoMovimiento.DESLIZAMIENTO` (`_ajustar_postura_colision`), `_modelo_clase_3d.scale` permanece intacto en `Vector3.ONE` (prohibido encoger `scale.y = 0.5`), el pivote se reclina `deg_to_rad(52.0)` en X, `deg_to_rad(-8.0)` en Z, se adelanta en `Vector3(0.0, 0.08, -0.52)` y emite `SlideDustParticles`.

### Extensiones activas en el repositorio (Fases 9 a 11 — reflejadas en Secciones 3 a 8)

> Para evitar cualquier contradicción entre documentación y código vivo, el repositorio actual incluye además las siguientes mecánicas implementadas sobre la base Fase 8.9:
- **Fase 9 / 9.1–9.4:** Tajo cargado cuerpo a cuerpo (`UMBRAL_INICIO_CARGA_MELEE_S = 0.12`, `TIEMPO_MAX_CARGA_MELEE_S = 0.85`, `COSTO_ENERGIA_CARGA_MELEE_SEG = 16.0`, `MULTIPLICADOR_MAX_GOLPE_CARGADO = 2.25`, `RADIO_BASE_TAJO_CARGADO_M = 4.2`, `RADIO_MAX_TAJO_CARGADO_M = 5.6`, `EMPUJE_TAJO_CARGADO = 9.5`, `_ejecutar_tajo_cargado_en_area`), congelación de tiempo durante pausa/mejora, topografía limpia de colinas/lava compatible con Jolt (`PlataformaDestructibleVolcanProc` en `ProceduralMapBuilder.gd`), secuencia Konami y panel `DebugSandboxOverlay` / `DebugSandboxPanel` (`[F3]` / `[F4]`) en `HUD.gd`.
- **Fase 10:** Reproducibilidad determinista por semilla de mapa (`GameManager.semilla_mapa_actual`, `ProceduralMapBuilder.generar_mapa_procedural`), enemigos **Campeones** (`EnemyBase.GRUPO_CAMPEONES`, `promover_a_campeon()`, `ChampionCrown3D/CrownPeak_0..4`, `TacticalStateLabel3D`, auras) y estética UI medieval en `UIKit.gd`.
- **Fase 11:** Decisión post-jefe al derrotar al Jefe de Ronda 10 (`GameManager.registrar_jefe_ciclo_superado()`, señal `SignalBus.decision_post_jefe_tomada(continuar_rondas)`, `EnemyBase.nivel_ascension_jefe` / `configurar_ascension_jefe()`, continuar en modo infinito ascendente o retirarse victorioso al Museo) y órdenes tácticas de Campeón + miedo (`EnemyBase.OrdenTacticaCampeon`, `_ejecutar_pulso_comando_campeon`, `recibir_orden_de_campeon`, `aplicar_miedo_por_muerte_campeon`, `DURACION_MIEDO_MUERTE_CAMPEON = 4.0`, `REDUCCION_STATS_MIEDO_PCT = 0.35`).

---

## Sección 3: Código fuente íntegro de `project.godot`, `Autoloads` y `Resources`

### `project.godot` — Configuración del motor, InputMap, Autoloads y físicas

```ini
; Engine configuration file.
; It's best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.
;
; Format:
;   [section] ; section goes between []
;   param=value ; assign values to parameters

config_version=5

[application]

config/name="MIDival"
run/main_scene="res://scenes/main/MainMenu.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
config/icon="res://icon.svg"

[autoload]

SignalBus="*res://autoloads/SignalBus.gd"
CombatDatabase="*res://autoloads/CombatDatabase.gd"
SaveManager="*res://autoloads/SaveManager.gd"
AudioManager="*res://autoloads/AudioManager.gd"
GameManager="*res://autoloads/GameManager.gd"

[display]

window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[input]

move_forward={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":87,"key_label":0,"unicode":119,"location":0,"echo":false,"script":null)
]
}
move_backward={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":83,"key_label":0,"unicode":115,"location":0,"echo":false,"script":null)
]
}
move_left={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":65,"key_label":0,"unicode":97,"location":0,"echo":false,"script":null)
]
}
move_right={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":68,"key_label":0,"unicode":100,"location":0,"echo":false,"script":null)
]
}
jump={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":32,"key_label":0,"unicode":32,"location":0,"echo":false,"script":null)
]
}
sprint_dash={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194325,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
crouch_slide={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194326,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":67,"key_label":0,"unicode":99,"location":0,"echo":false,"script":null)
]
}
attack_primary={
"deadzone": 0.2,
"events": [Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"button_mask":1,"position":Vector2(0, 0),"global_position":Vector2(0, 0),"factor":1.0,"button_index":1,"canceled":false,"pressed":true,"double_click":false,"script":null)
]
}
action_secondary={
"deadzone": 0.2,
"events": [Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"button_mask":2,"position":Vector2(0, 0),"global_position":Vector2(0, 0),"factor":1.0,"button_index":2,"canceled":false,"pressed":true,"double_click":false,"script":null)
]
}
swap_weapon={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":81,"key_label":0,"unicode":113,"location":0,"echo":false,"script":null)
]
}
cast_interact={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":69,"key_label":0,"unicode":101,"location":0,"echo":false,"script":null)
]
}
toggle_camera={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":86,"key_label":0,"unicode":118,"location":0,"echo":false,"script":null)
]
}
status_panel={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194306,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
spell_next={
"deadzone": 0.2,
"events": [Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"button_mask":8,"position":Vector2(0, 0),"global_position":Vector2(0, 0),"factor":1.0,"button_index":4,"canceled":false,"pressed":true,"double_click":false,"script":null)
]
}
spell_prev={
"deadzone": 0.2,
"events": [Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"button_mask":16,"position":Vector2(0, 0),"global_position":Vector2(0, 0),"factor":1.0,"button_index":5,"canceled":false,"pressed":true,"double_click":false,"script":null)
]
}
spell_1={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":49,"key_label":0,"unicode":49,"location":0,"echo":false,"script":null)
]
}
spell_2={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":50,"key_label":0,"unicode":50,"location":0,"echo":false,"script":null)
]
}
spell_3={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":51,"key_label":0,"unicode":51,"location":0,"echo":false,"script":null)
]
}
spell_4={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":52,"key_label":0,"unicode":52,"location":0,"echo":false,"script":null)
]
}
spell_5={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":53,"key_label":0,"unicode":53,"location":0,"echo":false,"script":null)
]
}
spell_6={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":54,"key_label":0,"unicode":54,"location":0,"echo":false,"script":null)
]
}
spell_7={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":55,"key_label":0,"unicode":55,"location":0,"echo":false,"script":null)
]
}
spell_8={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":56,"key_label":0,"unicode":56,"location":0,"echo":false,"script":null)
]
}
spell_9={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":57,"key_label":0,"unicode":57,"location":0,"echo":false,"script":null)
]
}

[physics]

3d/physics_engine="Jolt Physics"
jolt_3d/limits/max_bodies=65536

[rendering]

textures/canvas_textures/default_texture_filter=0
rendering_device/driver.windows="d3d12"
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
```

### `autoloads/SignalBus.gd` — Bus global de señales desacoplado

```gdscript
extends Node
## Bus central de señales globales tipadas para desacoplar Jugador, Combate, Oleadas, UI y Museo.

const GRUPO_PLAYER: StringName = &"player"
const GRUPO_ENEMIES: StringName = &"enemies"
const GRUPO_INTERACTABLES: StringName = &"interactables"
const GRUPO_DESTRUCTIBLE_PLATFORMS: StringName = &"destructible_platforms"

# --- Jugador y recursos ---
@warning_ignore("unused_signal")
signal salud_cambiada(actual: float, maxima: float)
@warning_ignore("unused_signal")
signal energia_cambiada(actual: float, maxima: float)
@warning_ignore("unused_signal")
signal recurso_especial_cambiado(actual: float, maximo: float, tipo_recurso: String)
@warning_ignore("unused_signal")
signal cargas_dash_cambiadas(cargas_actuales: int, cargas_maximas: int)
@warning_ignore("unused_signal")
signal camara_alternada(es_primera_persona: bool)
@warning_ignore("unused_signal")
signal arma_cambiada(arma_activa: WeaponData, arma_secundaria: WeaponData)
@warning_ignore("unused_signal")
signal hechizo_seleccionado(hechizo: SpellData, indice: int)
@warning_ignore("unused_signal")
signal hechizo_lanzado(hechizo: SpellData, cooldown_efectivo: float)
@warning_ignore("unused_signal")
signal modo_berserker_estado(activo: bool, duracion: float)

# --- Combate, Parry y Progresión ---
@warning_ignore("unused_signal")
signal parry_ejecutado(exitoso: bool)
@warning_ignore("unused_signal")
signal escudo_inhabilitado(tiempo_enfriamiento: float)
@warning_ignore("unused_signal")
signal enemigo_eliminado(enemy_stats: EnemyStats, en_aire: bool, posicion: Vector3)
@warning_ignore("unused_signal")
signal dano_infligido(cantidad: float, es_critico_parry: bool, posicion: Vector3)
@warning_ignore("unused_signal")
signal combo_actualizado(combo_actual: int, tiempo_restante: float)
@warning_ignore("unused_signal")
signal experiencia_ganada(xp_ganada: int, xp_actual: int, xp_requerida: int)
@warning_ignore("unused_signal")
signal nivel_subido(nuevo_nivel: int, puntos_disponibles: int)
@warning_ignore("unused_signal")
signal material_arma_recolectado()
@warning_ignore("unused_signal")
signal altar_incursion_activado(ronda_actual: int)

# --- Flujo de rondas y partida ---
@warning_ignore("unused_signal")
signal ronda_iniciada(numero_ronda: int, total_enemigos: int)
@warning_ignore("unused_signal")
signal ronda_completada(numero_ronda: int)
@warning_ignore("unused_signal")
signal jefe_aparecido(nombre_jefe: String, vida_maxima: float)
@warning_ignore("unused_signal")
signal jefe_salud_cambiada(vida_actual: float, vida_maxima: float)
@warning_ignore("unused_signal")
signal jefe_ronda_superada(ronda_superada: int, ciclo_jefe: int, resumen_actual: Dictionary)
@warning_ignore("unused_signal")
signal decision_post_jefe_tomada(continuar_rondas: bool)
@warning_ignore("unused_signal")
signal jugador_sin_salud(tiene_vida_extra: bool)
@warning_ignore("unused_signal")
signal jugador_revivido()
@warning_ignore("unused_signal")
signal incursion_finalizada(victoria: bool, registro_partida: Dictionary)

# --- Museo e Interacción ---
@warning_ignore("unused_signal")
signal podio_museo_inspeccionado(datos_partida: Dictionary)
@warning_ignore("unused_signal")
signal podio_museo_cerrado()
```

### `autoloads/CombatDatabase.gd` — Base de datos estática de clases, armas, hechizos y fórmulas

```gdscript
extends Node
## Base de datos estática en memoria con constantes, catálogos y fórmulas matemáticas del GDD de MIDival.

const DIFICULTADES: Dictionary = {
	"Facil": {
		"mult_xp": 1.0,
		"escalado_enemigo": 1.0,
		"escolta_ronda_10": {
			"basicas": 3,
			"tacticas": 0,
			"apoyo": 0,
			"pesadas": 0,
		},
	},
	"Medio": {
		"mult_xp": 1.5,
		"escalado_enemigo": 1.25,
		"escolta_ronda_10": {
			"basicas": 4,
			"tacticas": 2,
			"apoyo": 1,
			"pesadas": 0,
		},
	},
	"Extremo": {
		"mult_xp": 2.25,
		"escalado_enemigo": 1.60,
		"escolta_ronda_10": {
			"basicas": 5,
			"tacticas": 0,
			"apoyo": 2,
			"pesadas": 1,
		},
	},
}

const CONFIG_CAMPEONES_DIFICULTAD: Dictionary = {
	"Facil": {
		"probabilidad": 0.12,
		"max_por_ronda": 1,
		"mult_vida": 1.65,
		"mult_dano": 1.25,
		"mult_velocidad": 1.10,
		"bonus_aura_aliados": 0.15,
		"nivel_tactico": 1,
		"prob_parry_melee": 0.0,
		"mult_xp_recompensa": 3.5,
	},
	"Medio": {
		"probabilidad": 0.22,
		"max_por_ronda": 2,
		"mult_vida": 2.15,
		"mult_dano": 1.45,
		"mult_velocidad": 1.18,
		"bonus_aura_aliados": 0.25,
		"nivel_tactico": 2,
		"prob_parry_melee": 0.28,
		"mult_xp_recompensa": 3.5,
	},
	"Extremo": {
		"probabilidad": 0.35,
		"max_por_ronda": 3,
		"mult_vida": 2.80,
		"mult_dano": 1.70,
		"mult_velocidad": 1.25,
		"bonus_aura_aliados": 0.40,
		"nivel_tactico": 3,
		"prob_parry_melee": 0.45,
		"mult_xp_recompensa": 3.5,
	},
}

const MAX_VIDAS_EXTRA_POR_INCURSION: int = 2

const CLASES_BASE: Dictionary = {
	"Caballero": {
		"vida": 100.0,
		"energia": 100.0,
		"recurso_especial": 100.0,
		"max_recurso_especial": 100.0,
		"tipo_recurso": "Mana",
		"regen_mana": 5.0,
		"regen_salud": 1.5,
		"velocidad": 5.0,
		"mult_ataque": 1.0,
		"defensa": 0.25,
		"cargas_dash": 2,
		"descuento_mana_hechizos": 0.0,
		"arma_principal_inicial": "espada_escudo_inicial",
		"arma_secundaria_inicial": "arco_normal",
	},
	"Barbaro": {
		"vida": 150.0,
		"energia": 100.0,
		"recurso_especial": 0.0,
		"max_recurso_especial": 100.0,
		"tipo_recurso": "Rabia",
		"regen_mana": 0.0,
		"regen_salud": 2.2,
		"velocidad": 6.2,
		"mult_ataque": 1.35,
		"defensa": 0.15,
		"cargas_dash": 2,
		"descuento_mana_hechizos": 0.0,
		"arma_principal_inicial": "hacha_doble_filo",
		"arma_secundaria_inicial": "tomahawk_arrojadizo",
	},
	"Hechicero": {
		"vida": 50.0,
		"energia": 100.0,
		"recurso_especial": 150.0,
		"max_recurso_especial": 150.0,
		"tipo_recurso": "Mana",
		"regen_mana": 10.0,
		"regen_salud": 1.0,
		"velocidad": 7.2,
		"mult_ataque": 1.50,
		"defensa": 0.05,
		"cargas_dash": 2,
		"descuento_mana_hechizos": 0.30,
		"arma_principal_inicial": "baston_magico",
		"arma_secundaria_inicial": "",
	},
}

const CATALOGO_ARMAS: Dictionary = {
	# --- CABALLERO ---
	"espada_escudo_inicial": {
		"nombre": "Espada y escudo inicial",
		"clase_permitida": "Caballero",
		"slot": "Principal",
		"dano_base": 25.0,
		"velocidad_ataque": 1.2,
		"costo_recurso": 0.0,
		"tipo_recurso": "Energia",
		"usa_escudo": true,
		"mitigacion_bloqueo": 0.90,
		"enfriamiento_rotura_escudo": 4.0,
		"parametros_especiales": {
			"drenaje_energia_bloqueo_seg": 10.0,
		},
	},
	"arco_normal": {
		"nombre": "Arco normal",
		"clase_permitida": "Caballero",
		"slot": "Secundaria",
		"dano_base": 15.0,
		"velocidad_ataque": 1.0,
		"costo_recurso": 10.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"dano_min_carga": 15.0,
			"dano_max_carga": 45.0,
			"tiempo_carga_s": 1.2,
		},
	},
	"claymore": {
		"nombre": "Claymore",
		"clase_permitida": "Caballero",
		"slot": "Principal",
		"dano_base": 55.0,
		"velocidad_ataque": 0.75,
		"costo_recurso": 20.0,
		"tipo_recurso": "Energia",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"deshabilita_escudo": true,
		},
	},
	"espada_esgrima": {
		"nombre": "Espada de esgrima",
		"clase_permitida": "Caballero",
		"slot": "Principal",
		"dano_base": 18.0,
		"velocidad_ataque": 2.5,
		"costo_recurso": 0.0,
		"tipo_recurso": "Energia",
		"usa_escudo": true,
		"mitigacion_bloqueo": 0.85,
		"enfriamiento_rotura_escudo": 4.0,
		"parametros_especiales": {
			"bonus_cargas_dash": 1,
			"bonus_velocidad_movimiento_pct": 0.10,
		},
	},
	"escudo_magico": {
		"nombre": "Escudo mágico",
		"clase_permitida": "Caballero",
		"slot": "Principal",
		"dano_base": 25.0,
		"velocidad_ataque": 1.25,
		"costo_recurso": 0.0,
		"tipo_recurso": "Energia",
		"usa_escudo": true,
		"mitigacion_bloqueo": 0.90,
		"enfriamiento_rotura_escudo": 4.0,
		"parametros_especiales": {
			"soporta_ataques_pesados": true,
			"bloqueos_para_buff": 5,
			"bonus_dano_temporal_pct": 0.30,
			"duracion_buff_s": 6.0,
		},
	},
	"escudo_madera": {
		"nombre": "Escudo de madera",
		"clase_permitida": "Caballero",
		"slot": "Principal",
		"dano_base": 25.0,
		"velocidad_ataque": 1.2,
		"costo_recurso": 0.0,
		"tipo_recurso": "Ninguno",
		"usa_escudo": true,
		"mitigacion_bloqueo": 1.0,
		"enfriamiento_rotura_escudo": 8.0,
		"parametros_especiales": {
			"costo_energia_bloqueo_normal": 0.0,
			"rompe_ante_ataque_pesado": true,
		},
	},
	"ballesta": {
		"nombre": "Ballesta",
		"clase_permitida": "Caballero",
		"slot": "Secundaria",
		"dano_base": 28.0,
		"velocidad_ataque": 1.8,
		"costo_recurso": 8.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {},
	},
	"bombas": {
		"nombre": "Bombas",
		"clase_permitida": "Caballero",
		"slot": "Secundaria",
		"dano_base": 60.0,
		"velocidad_ataque": 0.8,
		"costo_recurso": 25.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"radio_area_m": 4.0,
		},
	},
	# --- BÁRBARO ---
	"hacha_doble_filo": {
		"nombre": "Hacha de doble filo",
		"clase_permitida": "Barbaro",
		"slot": "Principal",
		"dano_base": 35.0,
		"velocidad_ataque": 1.1,
		"costo_recurso": 0.0,
		"tipo_recurso": "Energia",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {},
	},
	"tomahawk_arrojadizo": {
		"nombre": "Tomahawk arrojadizo",
		"clase_permitida": "Barbaro",
		"slot": "Secundaria",
		"dano_base": 30.0,
		"velocidad_ataque": 1.2,
		"costo_recurso": 15.0,
		"tipo_recurso": "Energia",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {},
	},
	"martillo_dos_manos": {
		"nombre": "Martillo de dos manos",
		"clase_permitida": "Barbaro",
		"slot": "Principal",
		"dano_base": 65.0,
		"velocidad_ataque": 0.65,
		"costo_recurso": 25.0,
		"tipo_recurso": "Energia",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"stun_duracion_s": 1.5,
		},
	},
	"dos_hachas": {
		"nombre": "Dos hachas",
		"clase_permitida": "Barbaro",
		"slot": "Principal",
		"dano_base": 22.0,
		"velocidad_ataque": 2.2,
		"costo_recurso": 0.0,
		"tipo_recurso": "Energia",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"combo_bonus_por_golpe_pct": 0.05,
			"combo_bonus_max_pct": 0.40,
		},
	},
	"tomahawk_cadena": {
		"nombre": "Tomahawk con cadena",
		"clase_permitida": "Barbaro",
		"slot": "Secundaria",
		"dano_base": 25.0,
		"velocidad_ataque": 1.0,
		"costo_recurso": 20.0,
		"tipo_recurso": "Energia",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"atrae_enemigo": true,
			"stun_duracion_s": 1.0,
			"aplica_sangrado": true,
			"dano_recibido_extra_pct": 0.25,
		},
	},
	"manos_agarre": {
		"nombre": "Manos/Agarre",
		"clase_permitida": "Barbaro",
		"slot": "Principal",
		"dano_base": 40.0,
		"velocidad_ataque": 1.0,
		"costo_recurso": 15.0,
		"tipo_recurso": "PesoEnemigo",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"lanza_enemigo_proyectil": true,
			"propaga_elementales_secundaria_al_morir": true,
		},
	},
	# --- HECHICERO ---
	"baston_magico": {
		"nombre": "Bastón mágico",
		"clase_permitida": "Hechicero",
		"slot": "Principal",
		"dano_base": 20.0,
		"velocidad_ataque": 1.4,
		"costo_recurso": 5.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"dano_ligero": 20.0,
			"costo_mana_ligero": 5.0,
			"dano_pesado_area": 55.0,
			"costo_mana_pesado": 20.0,
			"radio_pesado_m": 3.5,
		},
	},
	"varita": {
		"nombre": "Varita",
		"clase_permitida": "Hechicero",
		"slot": "Principal",
		"dano_base": 12.0,
		"velocidad_ataque": 3.0,
		"costo_recurso": 3.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"impactos_para_especial": 5,
			"dano_proyectil_especial": 40.0,
		},
	},
	"libro_magico": {
		"nombre": "Libro mágico",
		"clase_permitida": "Hechicero",
		"slot": "Principal",
		"dano_base": 85.0,
		"velocidad_ataque": 0.6,
		"costo_recurso": 25.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"solo_ataques_pesados": true,
			"radio_area_m": 5.0,
		},
	},
	"manos_piroquinesis": {
		"nombre": "Manos/Piroquinesis",
		"clase_permitida": "Hechicero",
		"slot": "Principal",
		"dano_base": 18.0,
		"velocidad_ataque": 1.0,
		"costo_recurso": 12.0,
		"tipo_recurso": "Mana",
		"usa_escudo": false,
		"mitigacion_bloqueo": 0.0,
		"enfriamiento_rotura_escudo": 0.0,
		"parametros_especiales": {
			"es_canalizado_dps": true,
			"dps": 18.0,
			"costo_mana_por_segundo": 12.0,
			"aplica_fuego": true,
			"aplica_elementales_arma_principal": true,
		},
	},
}

const CATALOGO_HECHIZOS: Dictionary = {
	"curacion": {
		"nombre": "Curación",
		"costo_mana": 30.0,
		"cooldown": 15.0,
		"duracion": 0.0,
		"radio": 0.0,
		"valor_efecto": 0.35,
		"descripcion": "Restaura instantáneamente el 35% de la vida máxima.",
		"parametros_especiales": {},
	},
	"velocidad_interminable": {
		"nombre": "Velocidad interminable",
		"costo_mana": 25.0,
		"cooldown": 20.0,
		"duracion": 8.0,
		"radio": 0.0,
		"valor_efecto": 0.50,
		"descripcion": "Correr consume 0 de energía y otorga +50% de velocidad durante 8 s.",
		"parametros_especiales": {
			"energia_correr_cero": true,
		},
	},
	"boost_dano": {
		"nombre": "Boost de daño",
		"costo_mana": 30.0,
		"cooldown": 20.0,
		"duracion": 8.0,
		"radio": 0.0,
		"valor_efecto": 0.40,
		"descripcion": "Aumenta el daño infligido en +40% durante 8 s.",
		"parametros_especiales": {},
	},
	"congelar_enemigos": {
		"nombre": "Congelar enemigos",
		"costo_mana": 40.0,
		"cooldown": 25.0,
		"duracion": 4.0,
		"radio": 8.0,
		"valor_efecto": 1.0,
		"descripcion": "Inmoviliza a los enemigos en un radio de 8 m durante 4 s.",
		"parametros_especiales": {},
	},
	"invisibilidad": {
		"nombre": "Invisibilidad",
		"costo_mana": 35.0,
		"cooldown": 22.0,
		"duracion": 5.0,
		"radio": 0.0,
		"valor_efecto": 1.0,
		"descripcion": "Oculta al jugador durante 5 s o hasta ejecutar un ataque.",
		"parametros_especiales": {
			"cancela_al_atacar": true,
		},
	},
	"efecto_aleatorio": {
		"nombre": "Efecto aleatorio",
		"costo_mana": 20.0,
		"cooldown": 12.0,
		"duracion": 6.0,
		"radio": 6.0,
		"valor_efecto": 1.0,
		"descripcion": "Aplica Veneno, Fuego, Electricidad o Sangrado en área.",
		"parametros_especiales": {
			"posibles_efectos": ["veneno", "fuego", "electricidad", "sangrado"],
		},
	},
	"debilitar_enemigos": {
		"nombre": "Debilitar enemigos",
		"costo_mana": 30.0,
		"cooldown": 18.0,
		"duracion": 8.0,
		"radio": 8.0,
		"valor_efecto": 0.30,
		"descripcion": "Reduce en -30% el daño y la defensa de los enemigos cercanos por 8 s.",
		"parametros_especiales": {
			"reduccion_dano_pct": 0.30,
			"reduccion_defensa_pct": 0.30,
		},
	},
	"lluvia_meteoritos": {
		"nombre": "Lluvia de meteoritos",
		"costo_mana": 50.0,
		"cooldown": 30.0,
		"duracion": 0.0,
		"radio": 10.0,
		"valor_efecto": 60.0,
		"descripcion": "Invoca 5 meteoritos que infligen 60 de daño cada uno.",
		"parametros_especiales": {
			"cantidad_meteoritos": 5,
			"dano_por_meteorito": 60.0,
		},
	},
	"caida_rayos": {
		"nombre": "Caída de rayos",
		"costo_mana": 45.0,
		"cooldown": 25.0,
		"duracion": 1.5,
		"radio": 12.0,
		"valor_efecto": 80.0,
		"descripcion": "Impacta a los 3 enemigos con más vida por 80 de daño eléctrico y stun de 1.5 s.",
		"parametros_especiales": {
			"objetivos_max_vida": 3,
			"dano_electrico": 80.0,
			"stun_duracion_s": 1.5,
		},
	},
}

const CATALOGO_ENEMIGOS: Dictionary = {
	# --- CATEGORÍA 1: Enjambre / Ligero ---
	"gnomos": {
		"nombre": "Gnomos",
		"bioma": "Bosque",
		"categoria": 1,
		"vida_base": 30.0,
		"dano_base": 18.0,
		"velocidad_movimiento": 4.8,
		"xp_base": 25,
		"resistencia_parry": 0.0,
		"costo_agarre_energia": 15.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {},
	},
	"golemitas_hielo": {
		"nombre": "Golemitas de hielo",
		"bioma": "Montanas",
		"categoria": 1,
		"vida_base": 45.0,
		"dano_base": 12.0,
		"velocidad_movimiento": 3.8,
		"xp_base": 25,
		"resistencia_parry": 0.0,
		"costo_agarre_energia": 15.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {},
	},
	"cangrejo_magma": {
		"nombre": "Cangrejo de magma",
		"bioma": "Volcan",
		"categoria": 1,
		"vida_base": 80.0,
		"dano_base": 20.0,
		"velocidad_movimiento": 3.6,
		"xp_base": 25,
		"resistencia_parry": 0.0,
		"costo_agarre_energia": 15.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {},
	},
	# --- CATEGORÍA 2: Táctico / Apoyo ---
	"goblins": {
		"nombre": "Goblins",
		"bioma": "Bosque",
		"categoria": 2,
		"vida_base": 60.0,
		"dano_base": 14.0,
		"velocidad_movimiento": 5.2,
		"xp_base": 55,
		"resistencia_parry": 0.15,
		"costo_agarre_energia": 30.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {},
	},
	"brujo": {
		"nombre": "Brujo/Bruja",
		"bioma": "Bosque",
		"categoria": 2,
		"vida_base": 80.0,
		"dano_base": 20.0,
		"velocidad_movimiento": 3.5,
		"xp_base": 55,
		"resistencia_parry": 0.15,
		"costo_agarre_energia": 30.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {
			"usa_proyectiles": true,
			"proyectil_es_pesado": true,
		},
	},
	"enanos": {
		"nombre": "Enanos",
		"bioma": "Montanas",
		"categoria": 2,
		"vida_base": 90.0,
		"dano_base": 18.0,
		"velocidad_movimiento": 3.8,
		"xp_base": 55,
		"resistencia_parry": 0.15,
		"costo_agarre_energia": 30.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {
			"coloca_mina": true,
			"vida_mina": 150.0,
			"mina_es_pesada": true,
		},
	},
	"wendigo": {
		"nombre": "Wendigo",
		"bioma": "Montanas",
		"categoria": 2,
		"vida_base": 100.0,
		"dano_base": 25.0,
		"velocidad_movimiento": 5.5,
		"xp_base": 55,
		"resistencia_parry": 0.15,
		"costo_agarre_energia": 30.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {},
	},
	"esqueletos_reanimados": {
		"nombre": "Esqueletos reanimados",
		"bioma": "Volcan",
		"categoria": 2,
		"vida_base": 110.0,
		"dano_base": 22.0,
		"velocidad_movimiento": 4.2,
		"xp_base": 55,
		"resistencia_parry": 0.15,
		"costo_agarre_energia": 30.0,
		"inmune_agarre": false,
		"ataque_es_pesado": false,
		"parametros_especiales": {},
	},
	# --- CATEGORÍA 3: Pesado / Élite ---
	"arboles_vivientes": {
		"nombre": "Árboles vivientes",
		"bioma": "Bosque",
		"categoria": 3,
		"vida_base": 250.0,
		"dano_base": 35.0,
		"velocidad_movimiento": 2.6,
		"xp_base": 140,
		"resistencia_parry": 0.35,
		"costo_agarre_energia": 55.0,
		"inmune_agarre": false,
		"ataque_es_pesado": true,
		"parametros_especiales": {},
	},
	"yeti": {
		"nombre": "Yeti",
		"bioma": "Montanas",
		"categoria": 3,
		"vida_base": 350.0,
		"dano_base": 40.0,
		"velocidad_movimiento": 3.2,
		"xp_base": 140,
		"resistencia_parry": 0.35,
		"costo_agarre_energia": 55.0,
		"inmune_agarre": false,
		"ataque_es_pesado": true,
		"parametros_especiales": {},
	},
	"wyrm_magma": {
		"nombre": "Wyrm de magma",
		"bioma": "Volcan",
		"categoria": 3,
		"vida_base": 450.0,
		"dano_base": 45.0,
		"velocidad_movimiento": 3.4,
		"xp_base": 140,
		"resistencia_parry": 0.35,
		"costo_agarre_energia": 55.0,
		"inmune_agarre": false,
		"ataque_es_pesado": true,
		"parametros_especiales": {},
	},
	"the_reaper": {
		"nombre": "The Reaper",
		"bioma": "Volcan",
		"categoria": 3,
		"vida_base": 280.0,
		"dano_base": 50.0,
		"velocidad_movimiento": 4.5,
		"xp_base": 140,
		"resistencia_parry": 0.35,
		"costo_agarre_energia": 55.0,
		"inmune_agarre": false,
		"ataque_es_pesado": true,
		"parametros_especiales": {
			"aparicion_multibioma": true,
		},
	},
	# --- CATEGORÍA 4: Jefes de Ronda 10 ---
	"dragon": {
		"nombre": "Dragón",
		"bioma": "Bosque",
		"categoria": 4,
		"vida_base": 1200.0,
		"dano_base": 50.0,
		"velocidad_movimiento": 4.2,
		"xp_base": 1000,
		"resistencia_parry": 0.50,
		"costo_agarre_energia": 0.0,
		"inmune_agarre": true,
		"ataque_es_pesado": true,
		"parametros_especiales": {},
	},
	"golem_hielo": {
		"nombre": "Golem de hielo",
		"bioma": "Montanas",
		"categoria": 4,
		"vida_base": 1600.0,
		"dano_base": 55.0,
		"velocidad_movimiento": 3.0,
		"xp_base": 1000,
		"resistencia_parry": 0.50,
		"costo_agarre_energia": 0.0,
		"inmune_agarre": true,
		"ataque_es_pesado": true,
		"parametros_especiales": {},
	},
	"serpiente_esqueletica_gigante": {
		"nombre": "Serpiente esquelética gigante",
		"bioma": "Volcan",
		"categoria": 4,
		"vida_base": 2200.0,
		"dano_base": 65.0,
		"velocidad_movimiento": 4.5,
		"xp_base": 1000,
		"resistencia_parry": 0.50,
		"costo_agarre_energia": 0.0,
		"inmune_agarre": true,
		"ataque_es_pesado": true,
		"parametros_especiales": {},
	},
}


# --- Consultas de Dificultad y Clases ---

func obtener_datos_dificultad(dificultad: String) -> Dictionary:
	var clave: String = dificultad if DIFICULTADES.has(dificultad) else "Facil"
	var datos: Dictionary = DIFICULTADES[clave]
	return datos.duplicate(true)


func obtener_multiplicador_xp(dificultad: String) -> float:
	var datos: Dictionary = obtener_datos_dificultad(dificultad)
	return float(datos.get("mult_xp", 1.0))


func obtener_escalado_enemigo(dificultad: String) -> float:
	var datos: Dictionary = obtener_datos_dificultad(dificultad)
	return float(datos.get("escalado_enemigo", 1.0))


func obtener_escolta_ronda_10(dificultad: String) -> Dictionary:
	var datos: Dictionary = obtener_datos_dificultad(dificultad)
	var escolta_raw: Variant = datos.get("escolta_ronda_10", {})
	if escolta_raw is Dictionary:
		var escolta: Dictionary = escolta_raw
		return escolta.duplicate(true)
	return {"basicas": 3, "tacticas": 0, "apoyo": 0, "pesadas": 0}


func obtener_stats_clase(nombre_clase: String) -> Dictionary:
	var clave: String = nombre_clase if CLASES_BASE.has(nombre_clase) else "Caballero"
	var datos: Dictionary = CLASES_BASE[clave]
	return datos.duplicate(true)


# --- Instanciadores de Armas, Hechizos y Bestiario ---

const ALIASES_ARMAS: Dictionary = {
	"espada_escudo": "espada_escudo_inicial",
}

const ALIASES_ENEMIGOS: Dictionary = {
	"serpiente_esqueletica": "serpiente_esqueletica_gigante",
}


func crear_arma(id_arma: String) -> WeaponData:
	var id_resuelto: String = str(ALIASES_ARMAS.get(id_arma, id_arma))
	var arma: WeaponData = WeaponData.new()
	if not CATALOGO_ARMAS.has(id_resuelto):
		push_warning("CombatDatabase: ID de arma no encontrado en catálogo: %s" % id_arma)
		return arma

	var cfg: Dictionary = CATALOGO_ARMAS[id_resuelto]
	arma.id = id_resuelto
	arma.nombre = str(cfg.get("nombre", id_resuelto))
	arma.clase_permitida = str(cfg.get("clase_permitida", "Caballero"))
	arma.slot = str(cfg.get("slot", "Principal"))
	arma.dano_base = float(cfg.get("dano_base", 20.0))
	arma.velocidad_ataque = float(cfg.get("velocidad_ataque", 1.0))
	arma.costo_recurso = float(cfg.get("costo_recurso", 0.0))
	arma.tipo_recurso = str(cfg.get("tipo_recurso", "Energia"))
	arma.usa_escudo = bool(cfg.get("usa_escudo", false))
	arma.mitigacion_bloqueo = float(cfg.get("mitigacion_bloqueo", 0.0))
	arma.enfriamiento_rotura_escudo = float(cfg.get("enfriamiento_rotura_escudo", 4.0))
	arma.nivel = 1
	arma.bonus_dano_pct = 0
	arma.bonus_velocidad_pct = 0
	arma.efectos_elementales = {
		"fuego": 0,
		"sangrado": 0,
		"veneno": 0,
		"electricidad": 0,
	}

	var extra_raw: Variant = cfg.get("parametros_especiales", {})
	if extra_raw is Dictionary:
		var dict_extra: Dictionary = extra_raw
		arma.parametros_especiales = dict_extra.duplicate(true)

	return arma


func buscar_id_arma_por_nombre(nombre_arma: String) -> String:
	var objetivo: String = _normalizar_texto(nombre_arma)
	if objetivo.is_empty():
		return ""
	for clave_var: Variant in CATALOGO_ARMAS.keys():
		var clave: String = str(clave_var)
		if _normalizar_texto(clave) == objetivo:
			return clave
		var cfg: Dictionary = CATALOGO_ARMAS[clave]
		var nombre_cfg: String = str(cfg.get("nombre", ""))
		if _normalizar_texto(nombre_cfg) == objetivo:
			return clave
	return ""


func reconstruir_arma_desde_dict(datos_arma: Dictionary) -> WeaponData:
	var id_candidato: String = str(datos_arma.get("id", ""))
	if id_candidato.is_empty() or not CATALOGO_ARMAS.has(id_candidato):
		id_candidato = buscar_id_arma_por_nombre(str(datos_arma.get("nombre", "")))

	var arma: WeaponData = null
	if not id_candidato.is_empty() and CATALOGO_ARMAS.has(id_candidato):
		arma = crear_arma(id_candidato)
		arma.nivel = maxi(1, int(datos_arma.get("nivel", 1)))
		arma.bonus_dano_pct = int(datos_arma.get("bonus_dano_pct", 0))
		arma.bonus_velocidad_pct = int(datos_arma.get("bonus_velocidad_pct", 0))
		var efectos_raw: Variant = datos_arma.get("efectos_elementales", {})
		if efectos_raw is Dictionary:
			var dict_efectos: Dictionary = efectos_raw
			arma.efectos_elementales = {
				"fuego": int(dict_efectos.get("fuego", 0)),
				"sangrado": int(dict_efectos.get("sangrado", 0)),
				"veneno": int(dict_efectos.get("veneno", 0)),
				"electricidad": int(dict_efectos.get("electricidad", 0)),
			}
	else:
		arma = WeaponData.from_dict(datos_arma)

	return arma


func obtener_armas_por_clase(nombre_clase: String) -> Array[String]:
	var resultado: Array[String] = []
	for clave_var: Variant in CATALOGO_ARMAS.keys():
		var clave: String = str(clave_var)
		var cfg: Dictionary = CATALOGO_ARMAS[clave]
		if str(cfg.get("clase_permitida", "")) == nombre_clase:
			resultado.append(clave)
	return resultado


func obtener_todos_ids_armas() -> Array[String]:
	var ids: Array[String] = []
	for clave_var: Variant in CATALOGO_ARMAS.keys():
		ids.append(str(clave_var))
	return ids


func obtener_hechizo(id_hechizo: String) -> SpellData:
	var hechizo: SpellData = SpellData.new()
	if not CATALOGO_HECHIZOS.has(id_hechizo):
		push_warning("CombatDatabase: ID de hechizo no encontrado en catálogo: %s" % id_hechizo)
		return hechizo

	var cfg: Dictionary = CATALOGO_HECHIZOS[id_hechizo]
	hechizo.id = id_hechizo
	hechizo.nombre = str(cfg.get("nombre", id_hechizo))
	hechizo.costo_mana = float(cfg.get("costo_mana", 30.0))
	hechizo.cooldown = float(cfg.get("cooldown", 15.0))
	hechizo.duracion = float(cfg.get("duracion", 0.0))
	hechizo.radio = float(cfg.get("radio", 0.0))
	hechizo.valor_efecto = float(cfg.get("valor_efecto", 0.0))
	hechizo.descripcion = str(cfg.get("descripcion", ""))

	var extra_raw: Variant = cfg.get("parametros_especiales", {})
	if extra_raw is Dictionary:
		var dict_extra: Dictionary = extra_raw
		hechizo.parametros_especiales = dict_extra.duplicate(true)

	return hechizo


func obtener_todos_ids_hechizos() -> Array[String]:
	var ids: Array[String] = []
	for clave_var: Variant in CATALOGO_HECHIZOS.keys():
		ids.append(str(clave_var))
	return ids


func obtener_enemigo(id_enemigo: String) -> EnemyStats:
	return crear_enemigo_stats(id_enemigo)


func crear_enemigo_stats(id_enemigo: String) -> EnemyStats:
	var id_resuelto: String = str(ALIASES_ENEMIGOS.get(id_enemigo, id_enemigo))
	var stats: EnemyStats = EnemyStats.new()
	if not CATALOGO_ENEMIGOS.has(id_resuelto):
		push_warning("CombatDatabase: ID de enemigo no encontrado en bestiario: %s" % id_enemigo)
		return stats

	var cfg: Dictionary = CATALOGO_ENEMIGOS[id_resuelto]
	stats.id = id_resuelto
	stats.nombre = str(cfg.get("nombre", id_resuelto))
	stats.bioma = str(cfg.get("bioma", "Bosque"))
	stats.categoria = clampi(int(cfg.get("categoria", 1)), 1, 4)
	stats.vida_base = float(cfg.get("vida_base", 30.0))
	stats.dano_base = float(cfg.get("dano_base", 18.0))
	stats.velocidad_movimiento = float(cfg.get("velocidad_movimiento", 4.0))
	stats.xp_base = int(cfg.get("xp_base", 25))
	stats.resistencia_parry = float(cfg.get("resistencia_parry", 0.0))
	stats.costo_agarre_energia = float(cfg.get("costo_agarre_energia", 15.0))
	stats.inmune_agarre = bool(cfg.get("inmune_agarre", false))
	stats.ataque_es_pesado = bool(cfg.get("ataque_es_pesado", false))

	var extra_raw: Variant = cfg.get("parametros_especiales", {})
	if extra_raw is Dictionary:
		var dict_extra: Dictionary = extra_raw
		stats.parametros_especiales = dict_extra.duplicate(true)

	return stats


func obtener_enemigos_por_bioma_y_categoria(bioma: String, categoria: int) -> Array[EnemyStats]:
	var lista: Array[EnemyStats] = []
	for clave_var: Variant in CATALOGO_ENEMIGOS.keys():
		var clave: String = str(clave_var)
		var cfg: Dictionary = CATALOGO_ENEMIGOS[clave]
		var bioma_cfg: String = str(cfg.get("bioma", ""))
		var cat_cfg: int = int(cfg.get("categoria", 1))
		var extra_raw: Variant = cfg.get("parametros_especiales", {})
		var multibioma: bool = false
		if extra_raw is Dictionary:
			var dict_extra: Dictionary = extra_raw
			multibioma = bool(dict_extra.get("aparicion_multibioma", false))
		if cat_cfg == categoria and (bioma_cfg == bioma or multibioma):
			lista.append(crear_enemigo_stats(clave))
	return lista


# --- Fórmulas Matemáticas del GDD ---

func calcular_dano_parry(dano_base: float, resistencia_enemigo: float) -> float:
	return (dano_base * 2.0) * (1.0 - clampf(resistencia_enemigo, 0.0, 1.0))


func calcular_xp_baja(xp_base: int, combo: int, en_aire: bool, mult_dificultad: float) -> int:
	return int(round(float(xp_base) * (1.0 + 0.15 * float(combo)) * (1.5 if en_aire else 1.0) * mult_dificultad))


func calcular_xp_requerida_nivel(nivel: int) -> int:
	return int(round(150.0 * pow(float(nivel), 1.4)))


func _normalizar_texto(texto: String) -> String:
	var limpio: String = texto.strip_edges().to_lower()
	limpio = limpio.replace("á", "a").replace("é", "e").replace("í", "i").replace("ó", "o").replace("ú", "u")
	return limpio
```

### `autoloads/GameManager.gd` — Estado global de partida, progresión, mejoras y estadísticas

```gdscript
extends Node
## Orquestador del estado de incursión, temporizador, combo, experiencia, mejoras y flujo de guardado.

const DURACION_COMBO_MAX: float = 4.0
const INTERVALO_NIVELES_VIDA_EXTRA: int = 5
const ESCENA_MENU_PRINCIPAL: String = "res://scenes/main/MainMenu.tscn"

const DEFINICION_MEJORAS_NIVEL: Dictionary = {
	"vida": "+20 de Salud Máxima y cura +20 HP",
	"energia": "+15 de Energía Máxima y +1 regeneración/seg",
	"mana": "+25 de Maná Máximo y +2 regeneración/seg",
	"berserker": "+2.0 segundos adicionales a la duración del Berserker",
	"dano": "+5% de daño global para todas las armas",
	"regeneracion": "+0.8 HP/s Regeneración pasiva",
	"dash_extra": "+1 Carga de Dash adicional",
	"salto_extra": "+1 Salto en el aire adicional",
	"vida_extra": "Otorga 1 vida extra para revivir en el acto",
}

var mapa_actual: String = "Bosque"
var dificultad_actual: String = "Facil"
var ronda_actual: int = 1
var jefes_derrotados_en_incursion: int = 0
var tiempo_partida_segundos: float = 0.0
var partida_en_curso: bool = false

var clase_actual: String = "Caballero"
var clase_seleccionada: String:
	get:
		return clase_actual
	set(valor):
		clase_actual = valor
var nivel_actual: int = 1
var xp_actual: int = 0
var xp_total_acumulada: int = 0
var puntos_mejora_disponibles: int = 0

var combo_actual: int = 0
var combo_maximo: int = 0
var tiempo_restante_combo: float = 0.0

var estadisticas_jugador: Dictionary = {}
var arma_principal_equipada: WeaponData = null
var arma_secundaria_equipada: WeaponData = null
var hechizos_obtenidos: Array[String] = []
var semilla_mapa_actual: int = 0
var rng_mapa: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_progresion: RandomNumberGenerator = RandomNumberGenerator.new()
var snapshot_instante_guardado: Dictionary = {}

var modo_debug_activo: bool = false
var debug_vida_infinita: bool = false
var debug_vuelo_activo: bool = false
var debug_enemigos_pacificos: bool = false


func _ready() -> void:
	_inicializar_valores_por_defecto("Caballero")


func _process(delta: float) -> void:
	if not partida_en_curso:
		return

	tiempo_partida_segundos += delta

	if tiempo_restante_combo > 0.0:
		tiempo_restante_combo = maxf(0.0, tiempo_restante_combo - delta)
		if tiempo_restante_combo <= 0.0:
			combo_actual = 0
			SignalBus.combo_actualizado.emit(combo_actual, 0.0)
		else:
			SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)


func configurar_semilla_partida(nueva_semilla: int) -> void:
	if nueva_semilla == 0:
		randomize()
		semilla_mapa_actual = abs(int(Time.get_ticks_usec()) ^ randi()) + 1
	else:
		semilla_mapa_actual = maxi(1, abs(nueva_semilla))
	rng_mapa.seed = int(semilla_mapa_actual) ^ 0x1A2B3C4D
	rng_progresion.seed = int(semilla_mapa_actual) ^ 0x5E6F7A8B


static func convertir_texto_a_semilla(texto_semilla: String) -> int:
	if texto_semilla.strip_edges().is_empty():
		return 0
	if texto_semilla.strip_edges().is_valid_int():
		return maxi(1, abs(texto_semilla.strip_edges().to_int()))
	return maxi(1, abs(texto_semilla.strip_edges().hash()))


func tiene_snapshot_instante_pendiente() -> bool:
	return not snapshot_instante_guardado.is_empty() and bool(snapshot_instante_guardado.get("activo", false))


func iniciar_nueva_incursion(clase: String, mapa: String, dificultad: String, semilla_opcional: int = 0) -> void:
	var clase_valida: String = clase if CombatDatabase.CLASES_BASE.has(clase) else "Caballero"
	var mapas_validos: Array[String] = ["Bosque", "Montanas", "Volcan"]
	var mapa_valido: String = mapa if mapas_validos.has(mapa) else "Bosque"
	var dif_valida: String = dificultad if CombatDatabase.DIFICULTADES.has(dificultad) else "Facil"

	clase_actual = clase_valida
	mapa_actual = mapa_valido
	dificultad_actual = dif_valida
	ronda_actual = 1
	jefes_derrotados_en_incursion = 0
	tiempo_partida_segundos = 0.0
	partida_en_curso = true

	nivel_actual = 1
	xp_actual = 0
	xp_total_acumulada = 0
	puntos_mejora_disponibles = 0

	combo_actual = 0
	combo_maximo = 0
	tiempo_restante_combo = 0.0

	configurar_semilla_partida(semilla_opcional)
	snapshot_instante_guardado.clear()

	_inicializar_valores_por_defecto(clase_actual)

	var estado_inicial: Dictionary = construir_diccionario_estado_actual("EN_CURSO")
	SaveManager.guardar_partida_activa(estado_inicial)
	snapshot_instante_guardado.clear()

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)
	SignalBus.experiencia_ganada.emit(0, xp_actual, CombatDatabase.calcular_xp_requerida_nivel(nivel_actual))


func restaurar_incursion_guardada(datos: Dictionary) -> void:
	mapa_actual = str(datos.get("mapa", "Bosque"))
	dificultad_actual = str(datos.get("dificultad", "Facil"))
	ronda_actual = maxi(1, int(datos.get("ronda_alcanzada", 1)))
	jefes_derrotados_en_incursion = int(datos.get("jefes_derrotados", 0))
	tiempo_partida_segundos = maxf(0.0, float(datos.get("tiempo_exacto_float", datos.get("tiempo_partida_segundos", 0.0))))
	configurar_semilla_partida(int(datos.get("semilla_mapa", 0)))

	var personaje_raw: Variant = datos.get("personaje", {})
	var dict_personaje: Dictionary = {}
	if personaje_raw is Dictionary:
		dict_personaje = personaje_raw

	var clase_guardada: String = str(dict_personaje.get("clase", "Caballero"))
	clase_actual = clase_guardada if CombatDatabase.CLASES_BASE.has(clase_guardada) else "Caballero"
	_inicializar_valores_por_defecto(clase_actual)

	nivel_actual = maxi(1, int(dict_personaje.get("nivel", dict_personaje.get("nivel_alcanzado", 1))))
	xp_actual = maxi(0, int(dict_personaje.get("xp_actual", 0)))
	xp_total_acumulada = maxi(0, int(dict_personaje.get("xp_total_acumulada", dict_personaje.get("xp_total", 0))))
	puntos_mejora_disponibles = maxi(0, int(dict_personaje.get("puntos_mejora_disponibles", 0)))
	combo_maximo = maxi(0, int(dict_personaje.get("combo_maximo", 0)))
	combo_actual = 0
	tiempo_restante_combo = 0.0

	var snap_raw: Variant = datos.get("estado_exacto_incursion", {})
	if snap_raw is Dictionary and not (snap_raw as Dictionary).is_empty():
		snapshot_instante_guardado = (snap_raw as Dictionary).duplicate(true)
		snapshot_instante_guardado["activo"] = true
		combo_actual = int(snapshot_instante_guardado.get("combo_actual", 0))
		tiempo_restante_combo = float(snapshot_instante_guardado.get("tiempo_restante_combo", 0.0))
	else:
		snapshot_instante_guardado.clear()

	var fuente_stats: Dictionary = dict_personaje
	var sub_stats_raw: Variant = dict_personaje.get("estadisticas_finales", dict_personaje.get("estadisticas", null))
	if sub_stats_raw is Dictionary:
		fuente_stats = sub_stats_raw

	estadisticas_jugador["vida_max"] = float(fuente_stats.get("vida_max", estadisticas_jugador["vida_max"]))
	estadisticas_jugador["energia_max"] = float(fuente_stats.get("energia_max", estadisticas_jugador["energia_max"]))
	estadisticas_jugador["mana_max"] = float(fuente_stats.get("mana_max", estadisticas_jugador["mana_max"]))
	estadisticas_jugador["multiplicador_dano"] = float(fuente_stats.get("multiplicador_dano", estadisticas_jugador["multiplicador_dano"]))
	estadisticas_jugador["duracion_berserker_extra"] = float(fuente_stats.get("duracion_berserker_extra", 0.0))
	estadisticas_jugador["vidas_extra_disponibles"] = int(fuente_stats.get("vidas_extra_disponibles", 0))
	estadisticas_jugador["vidas_extra_usadas"] = int(fuente_stats.get("vidas_extra_usadas", 0))
	estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = int(fuente_stats.get("ultimo_nivel_compra_vida_extra", 0))
	estadisticas_jugador["cargas_dash_extra"] = int(fuente_stats.get("cargas_dash_extra", 0))
	estadisticas_jugador["saltos_aire_extra"] = int(fuente_stats.get("saltos_aire_extra", 0))
	var default_regen: float = float(CombatDatabase.obtener_stats_clase(clase_actual).get("regen_salud", 1.5))
	estadisticas_jugador["regen_salud_seg"] = float(fuente_stats.get("regen_salud_seg", default_regen))
	var niveles_guardados: Variant = fuente_stats.get("niveles_mejoras", null)
	if niveles_guardados is Dictionary:
		estadisticas_jugador["niveles_mejoras"] = (niveles_guardados as Dictionary).duplicate(true)
	else:
		estadisticas_jugador["niveles_mejoras"] = {
			"vida": 0,
			"energia": 0,
			"dano": 0,
			"mana": 0,
			"berserker": 0,
			"regeneracion": 0,
			"dash_extra": 0,
			"salto_extra": 0,
			"vida_extra": 0,
		}

	var equip_raw: Variant = datos.get("equipamiento", {})
	if equip_raw is Dictionary:
		var dict_equip: Dictionary = equip_raw
		var principal_raw: Variant = dict_equip.get("arma_principal", null)
		if principal_raw is Dictionary:
			var dict_principal: Dictionary = principal_raw
			arma_principal_equipada = CombatDatabase.reconstruir_arma_desde_dict(dict_principal)

		var secundaria_raw: Variant = dict_equip.get("arma_secundaria", null)
		if secundaria_raw is Dictionary:
			var dict_secundaria: Dictionary = secundaria_raw
			arma_secundaria_equipada = CombatDatabase.reconstruir_arma_desde_dict(dict_secundaria)

	if clase_actual == "Hechicero":
		arma_secundaria_equipada = null

	hechizos_obtenidos.clear()
	var hechizos_raw: Variant = datos.get("hechizos_obtenidos", [])
	if hechizos_raw is Array:
		var arreglo_hechizos: Array = hechizos_raw
		for item: Variant in arreglo_hechizos:
			var id_hechizo: String = str(item)
			if not id_hechizo.is_empty():
				hechizos_obtenidos.append(id_hechizo)

	partida_en_curso = true
	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)
	SignalBus.experiencia_ganada.emit(0, xp_actual, CombatDatabase.calcular_xp_requerida_nivel(nivel_actual))


func registrar_dano_infligido() -> void:
	tiempo_restante_combo = DURACION_COMBO_MAX
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)


func registrar_baja_enemiga(stats: EnemyStats, en_aire: bool) -> void:
	if stats == null:
		return

	combo_actual += 1
	if combo_actual > combo_maximo:
		combo_maximo = combo_actual
	tiempo_restante_combo = DURACION_COMBO_MAX
	SignalBus.combo_actualizado.emit(combo_actual, tiempo_restante_combo)

	var mult_dif: float = CombatDatabase.obtener_multiplicador_xp(dificultad_actual)
	var xp_ganada: int = CombatDatabase.calcular_xp_baja(stats.xp_base, combo_actual, en_aire, mult_dif)
	xp_actual += xp_ganada
	xp_total_acumulada += xp_ganada

	var xp_requerida: int = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)
	while xp_actual >= xp_requerida:
		xp_actual -= xp_requerida
		nivel_actual += 1
		puntos_mejora_disponibles += 1
		SignalBus.nivel_subido.emit(nivel_actual, puntos_mejora_disponibles)
		xp_requerida = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)

	SignalBus.experiencia_ganada.emit(xp_ganada, xp_actual, xp_requerida)


func ganar_experiencia_directa(xp_base: int) -> int:
	if xp_base <= 0:
		return 0

	var mult_dif: float = CombatDatabase.obtener_multiplicador_xp(dificultad_actual)
	var xp_ganada: int = maxi(1, int(round(float(xp_base) * mult_dif)))
	xp_actual += xp_ganada
	xp_total_acumulada += xp_ganada

	var xp_requerida: int = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)
	while xp_actual >= xp_requerida:
		xp_actual -= xp_requerida
		nivel_actual += 1
		puntos_mejora_disponibles += 1
		SignalBus.nivel_subido.emit(nivel_actual, puntos_mejora_disponibles)
		xp_requerida = CombatDatabase.calcular_xp_requerida_nivel(nivel_actual)

	SignalBus.experiencia_ganada.emit(xp_ganada, xp_actual, xp_requerida)
	return xp_ganada


func _transferir_progresion_arma(origen: Variant, destino: Variant) -> void:
	if origen == null or destino == null:
		return

	var niv: int = 1
	var b_dano: float = 0.0
	var b_vel: float = 0.0
	var elem: Dictionary = {}

	if origen is WeaponData:
		var w_orig: WeaponData = origen as WeaponData
		niv = w_orig.nivel
		b_dano = w_orig.bonus_dano_pct
		b_vel = w_orig.bonus_velocidad_pct
		elem = w_orig.efectos_elementales.duplicate(true)
	elif origen is Dictionary:
		var d_orig: Dictionary = origen as Dictionary
		niv = int(d_orig.get("nivel", 1))
		b_dano = float(d_orig.get("bonus_dano_pct", 0.0))
		b_vel = float(d_orig.get("bonus_velocidad_pct", 0.0))
		elem = (d_orig.get("efectos_elementales", {}) as Dictionary).duplicate(true)

	if destino is WeaponData:
		var w_dest: WeaponData = destino as WeaponData
		w_dest.nivel = niv
		w_dest.bonus_dano_pct = b_dano
		w_dest.bonus_velocidad_pct = b_vel
		w_dest.efectos_elementales = elem
	elif destino is Dictionary:
		var d_dest: Dictionary = destino as Dictionary
		d_dest["nivel"] = niv
		d_dest["bonus_dano_pct"] = b_dano
		d_dest["bonus_velocidad_pct"] = b_vel
		d_dest["efectos_elementales"] = elem


func equipar_arma_nueva(nueva_arma: WeaponData) -> void:
	if nueva_arma == null:
		return

	if clase_actual == "Hechicero":
		if arma_principal_equipada != null:
			_transferir_progresion_arma(arma_principal_equipada, nueva_arma)
		nueva_arma.slot = "Principal"
		arma_principal_equipada = nueva_arma
		arma_secundaria_equipada = null
	elif nueva_arma.slot == "Principal":
		if arma_principal_equipada != null:
			_transferir_progresion_arma(arma_principal_equipada, nueva_arma)
		arma_principal_equipada = nueva_arma
	elif nueva_arma.slot == "Secundaria":
		if arma_secundaria_equipada != null:
			_transferir_progresion_arma(arma_secundaria_equipada, nueva_arma)
		arma_secundaria_equipada = nueva_arma
	else:
		if clase_actual == "Barbaro":
			if arma_principal_equipada != null:
				_transferir_progresion_arma(arma_principal_equipada, nueva_arma)
			nueva_arma.slot = "Principal"
			arma_principal_equipada = nueva_arma
		else:
			if arma_secundaria_equipada != null:
				_transferir_progresion_arma(arma_secundaria_equipada, nueva_arma)
			nueva_arma.slot = "Secundaria"
			arma_secundaria_equipada = nueva_arma

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)


func aprender_hechizo(id_hechizo: String) -> bool:
	if clase_actual == "Barbaro":
		return false
	if id_hechizo.is_empty() or not CombatDatabase.CATALOGO_HECHIZOS.has(id_hechizo):
		return false
	if hechizos_obtenidos.has(id_hechizo):
		return false

	hechizos_obtenidos.append(id_hechizo)
	var idx_nuevo: int = hechizos_obtenidos.size() - 1
	var datos_hechizo: SpellData = CombatDatabase.obtener_hechizo(id_hechizo)
	if idx_nuevo == 0:
		SignalBus.hechizo_seleccionado.emit(datos_hechizo, 0)
	return true


func aplicar_mejora_personaje(tipo_mejora: String) -> bool:
	if puntos_mejora_disponibles <= 0:
		return false

	var clave_nivel: String = tipo_mejora
	match tipo_mejora:
		"vida":
			estadisticas_jugador["vida_max"] = float(estadisticas_jugador.get("vida_max", 100.0)) + 20.0
		"energia":
			estadisticas_jugador["energia_max"] = float(estadisticas_jugador.get("energia_max", 100.0)) + 20.0
		"dano":
			estadisticas_jugador["multiplicador_dano"] = float(estadisticas_jugador.get("multiplicador_dano", 1.0)) + 0.15
		"regeneracion":
			estadisticas_jugador["regen_salud_seg"] = float(estadisticas_jugador.get("regen_salud_seg", 1.5)) + 0.8
		"dash_extra":
			estadisticas_jugador["cargas_dash_extra"] = int(estadisticas_jugador.get("cargas_dash_extra", 0)) + 1
		"salto_extra":
			estadisticas_jugador["saltos_aire_extra"] = int(estadisticas_jugador.get("saltos_aire_extra", 0)) + 1
		"berserker", "especial_clase", "duracion_berserker":
			if clase_actual != "Barbaro":
				return false
			clave_nivel = "berserker"
			estadisticas_jugador["duracion_berserker_extra"] = float(estadisticas_jugador.get("duracion_berserker_extra", 0.0)) + 2.5
		"mana":
			if clase_actual == "Barbaro":
				return false
			estadisticas_jugador["mana_max"] = float(estadisticas_jugador.get("mana_max", 100.0)) + 25.0
		"vida_extra":
			if not puede_comprar_vida_extra():
				return false
			estadisticas_jugador["vidas_extra_disponibles"] = int(estadisticas_jugador.get("vidas_extra_disponibles", 0)) + 1
			estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = nivel_actual
		_:
			return false

	var dict_niveles: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
	dict_niveles[clave_nivel] = int(dict_niveles.get(clave_nivel, 0)) + 1
	estadisticas_jugador["niveles_mejoras"] = dict_niveles

	puntos_mejora_disponibles -= 1
	return true


func obtener_nivel_mejora_personaje(tipo_mejora: String) -> int:
	var clave: String = "berserker" if (tipo_mejora == "especial_clase" or tipo_mejora == "duracion_berserker") else tipo_mejora
	var niveles: Variant = estadisticas_jugador.get("niveles_mejoras", {})
	if niveles is Dictionary:
		return int((niveles as Dictionary).get(clave, 0))
	return 0


func puede_comprar_vida_extra() -> bool:
	var ultimo_nivel: int = int(estadisticas_jugador.get("ultimo_nivel_compra_vida_extra", 0))
	if ultimo_nivel <= 0:
		return true
	return (nivel_actual - ultimo_nivel) >= INTERVALO_NIVELES_VIDA_EXTRA


func tiene_vida_extra_disponible() -> bool:
	return int(estadisticas_jugador.get("vidas_extra_disponibles", 0)) > 0


func consumir_vida_extra() -> bool:
	var disponibles: int = int(estadisticas_jugador.get("vidas_extra_disponibles", 0))
	if disponibles <= 0:
		return false
	estadisticas_jugador["vidas_extra_disponibles"] = disponibles - 1
	estadisticas_jugador["vidas_extra_usadas"] = int(estadisticas_jugador.get("vidas_extra_usadas", 0)) + 1
	SignalBus.jugador_revivido.emit()
	return true


func aplicar_mejora_arma(es_principal: bool, tipo_mejora: String) -> void:
	var arma: WeaponData = arma_principal_equipada if es_principal else arma_secundaria_equipada
	if arma == null:
		return

	match tipo_mejora:
		"velocidad":
			arma.bonus_velocidad_pct += 12
			arma.nivel += 1
		"dano":
			arma.bonus_dano_pct += 15
			arma.nivel += 1
		"elemental_aleatorio":
			var elementos: Array[String] = ["veneno", "electricidad", "fuego", "sangrado"]
			var indice: int = rng_progresion.randi() % elementos.size()
			var clave_elemento: String = elementos[indice]
			var stacks_actuales: int = int(arma.efectos_elementales.get(clave_elemento, 0))
			arma.efectos_elementales[clave_elemento] = stacks_actuales + 1
			arma.nivel += 1
		_:
			return

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)


func formatear_tiempo(segundos_totales: int) -> String:
	var limpios: int = maxi(0, segundos_totales)
	var minutos: int = int(float(limpios) / 60.0)
	var segundos: int = limpios % 60
	return "%02d:%02d" % [minutos, segundos]


func construir_diccionario_estado_actual(resultado: String = "EN_CURSO") -> Dictionary:
	var segundos_enteros: int = maxi(0, int(floor(tiempo_partida_segundos)))
	var registro: RunRecord = RunRecord.new()
	registro.id_partida = ""
	registro.resultado = resultado
	registro.ronda_alcanzada = ronda_actual
	registro.mapa = mapa_actual
	registro.dificultad = dificultad_actual
	registro.multiplicador_xp_dificultad = CombatDatabase.obtener_multiplicador_xp(dificultad_actual)
	registro.tiempo_partida_segundos = segundos_enteros
	registro.tiempo_formateado = formatear_tiempo(segundos_enteros)

	var stats_finales: Dictionary = {
		"vida_max": float(estadisticas_jugador.get("vida_max", 100.0)),
		"energia_max": float(estadisticas_jugador.get("energia_max", 100.0)),
		"mana_max": float(estadisticas_jugador.get("mana_max", 100.0)),
		"multiplicador_dano": float(estadisticas_jugador.get("multiplicador_dano", 1.0)),
		"duracion_berserker_extra": float(estadisticas_jugador.get("duracion_berserker_extra", 0.0)),
		"vidas_extra_disponibles": int(estadisticas_jugador.get("vidas_extra_disponibles", 0)),
		"vidas_extra_usadas": int(estadisticas_jugador.get("vidas_extra_usadas", 0)),
		"ultimo_nivel_compra_vida_extra": int(estadisticas_jugador.get("ultimo_nivel_compra_vida_extra", 0)),
		"cargas_dash_extra": int(estadisticas_jugador.get("cargas_dash_extra", 0)),
		"saltos_aire_extra": int(estadisticas_jugador.get("saltos_aire_extra", 0)),
		"regen_salud_seg": float(estadisticas_jugador.get("regen_salud_seg", 1.5)),
		"niveles_mejoras": (estadisticas_jugador.get("niveles_mejoras", {}) as Dictionary).duplicate(true),
	}

	registro.personaje = {
		"clase": clase_actual,
		"nivel": nivel_actual,
		"nivel_alcanzado": nivel_actual,
		"xp_actual": xp_actual,
		"xp_total": xp_total_acumulada,
		"xp_total_acumulada": xp_total_acumulada,
		"puntos_mejora_disponibles": puntos_mejora_disponibles,
		"combo_maximo": combo_maximo,
		"estadisticas_finales": stats_finales.duplicate(true),
		"vida_max": float(stats_finales["vida_max"]),
		"energia_max": float(stats_finales["energia_max"]),
		"mana_max": float(stats_finales["mana_max"]),
		"multiplicador_dano": float(stats_finales["multiplicador_dano"]),
		"duracion_berserker_extra": float(stats_finales["duracion_berserker_extra"]),
		"vidas_extra_disponibles": int(stats_finales["vidas_extra_disponibles"]),
		"vidas_extra_usadas": int(stats_finales["vidas_extra_usadas"]),
		"ultimo_nivel_compra_vida_extra": int(stats_finales["ultimo_nivel_compra_vida_extra"]),
		"cargas_dash_extra": int(stats_finales["cargas_dash_extra"]),
		"saltos_aire_extra": int(stats_finales["saltos_aire_extra"]),
		"regen_salud_seg": float(stats_finales["regen_salud_seg"]),
		"niveles_mejoras": (stats_finales["niveles_mejoras"] as Dictionary).duplicate(true),
	}

	var dict_principal: Dictionary = arma_principal_equipada.to_dict() if arma_principal_equipada != null else {}
	var dict_secundaria: Dictionary = arma_secundaria_equipada.to_dict() if arma_secundaria_equipada != null else {}
	registro.equipamiento = {
		"arma_principal": dict_principal,
		"arma_secundaria": dict_secundaria,
	}

	var copia_hechizos: Array[String] = []
	for h: String in hechizos_obtenidos:
		copia_hechizos.append(h)
	registro.hechizos_obtenidos = copia_hechizos

	var dict_estado: Dictionary = registro.to_dict()
	dict_estado["tiempo_exacto_float"] = tiempo_partida_segundos
	dict_estado["semilla_mapa"] = semilla_mapa_actual
	dict_estado["jefes_derrotados"] = jefes_derrotados_en_incursion
	if resultado == "EN_CURSO":
		var snap_actual: Dictionary = _capturar_snapshot_instante_escena()
		if not snap_actual.is_empty():
			snapshot_instante_guardado = snap_actual
		dict_estado["estado_exacto_incursion"] = snapshot_instante_guardado.duplicate(true)
	return dict_estado


func _capturar_snapshot_instante_escena() -> Dictionary:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return snapshot_instante_guardado.duplicate(true)

	var snap: Dictionary = {
		"activo": true,
		"combo_actual": combo_actual,
		"tiempo_restante_combo": tiempo_restante_combo,
	}

	var jug: Node = arbol.get_first_node_in_group(SignalBus.GRUPO_PLAYER)
	for cand_j: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
		if cand_j is PlayerBase and is_instance_valid(cand_j) and not cand_j.is_queued_for_deletion():
			jug = cand_j
	if jug is PlayerBase and is_instance_valid(jug):
		snap["jugador"] = (jug as PlayerBase).exportar_estado_exacto_jugador()

	var wave_mgr: Node = null
	if arbol.current_scene != null and is_instance_valid(arbol.current_scene):
		wave_mgr = arbol.current_scene.find_child("WaveManager", true, false)
	if (wave_mgr == null or wave_mgr.is_queued_for_deletion()) and arbol.root != null:
		var candidatos_wm: Array[Node] = arbol.root.find_children("*", "WaveManager", true, false)
		for cand: Node in candidatos_wm:
			if is_instance_valid(cand) and not cand.is_queued_for_deletion():
				wave_mgr = cand
	if wave_mgr != null and is_instance_valid(wave_mgr) and wave_mgr.has_method("exportar_estado_oleada_exacto"):
		var estado_wm: Variant = wave_mgr.call("exportar_estado_oleada_exacto")
		if estado_wm is Dictionary:
			snap["oleada"] = (estado_wm as Dictionary).duplicate(true)

	var lista_nodos_mapa: Array[Dictionary] = []
	for nodo_int: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_INTERACTABLES):
		if nodo_int is WeaponUpgradeNode and is_instance_valid(nodo_int) and not nodo_int.is_queued_for_deletion():
			var w_nodo: WeaponUpgradeNode = nodo_int as WeaponUpgradeNode
			lista_nodos_mapa.append({
				"tipo_nodo": w_nodo.tipo_nodo,
				"pos": [w_nodo.global_position.x, w_nodo.global_position.y, w_nodo.global_position.z],
				"recolectado": not w_nodo.esta_disponible(),
				"tiempo_restante": w_nodo.tiempo_restante_reaparicion,
				"id_arma_pedestal": w_nodo.id_arma_pedestal,
			})
	snap["nodos_mapa"] = lista_nodos_mapa

	return snap


func guardar_y_salir_al_menu() -> void:
	var estado_actual: Dictionary = construir_diccionario_estado_actual("EN_CURSO")
	SaveManager.guardar_partida_activa(estado_actual)
	partida_en_curso = false
	combo_actual = 0
	tiempo_restante_combo = 0.0

	if get_tree() != null:
		get_tree().paused = false
		if ResourceLoader.exists(ESCENA_MENU_PRINCIPAL):
			get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)


func registrar_jefe_ciclo_superado(ronda_superada: int) -> Dictionary:
	ronda_actual = maxi(ronda_actual, ronda_superada)
	var ciclo: int = maxi(1, int(ronda_superada / 10.0))
	jefes_derrotados_en_incursion = maxi(jefes_derrotados_en_incursion, ciclo)
	var resumen: Dictionary = construir_diccionario_estado_actual("VICTORIA")
	if snapshot_instante_guardado.has("oleada"):
		snapshot_instante_guardado.erase("oleada")
	SaveManager.guardar_partida_activa(construir_diccionario_estado_actual("EN_CURSO"))
	return resumen


func finalizar_incursion(victoria: bool) -> void:
	# Idempotente: una incursión ya cerrada (victoria o derrota) no vuelve a registrarse en el Museo.
	if not partida_en_curso:
		return

	partida_en_curso = false
	combo_actual = 0
	tiempo_restante_combo = 0.0

	var etiqueta_resultado: String = "VICTORIA" if victoria else "DERROTA"
	var registro_final: Dictionary = construir_diccionario_estado_actual(etiqueta_resultado)
	SaveManager.registrar_partida_museo(registro_final)
	SignalBus.incursion_finalizada.emit(victoria, registro_final)


func _inicializar_valores_por_defecto(nombre_clase: String) -> void:
	clase_actual = nombre_clase
	var stats_base: Dictionary = CombatDatabase.obtener_stats_clase(nombre_clase)
	var tipo_recurso_clase: String = str(stats_base.get("tipo_recurso", "Mana"))
	var mana_inicial: float = float(stats_base.get("recurso_especial", 100.0)) if tipo_recurso_clase == "Mana" else 0.0

	estadisticas_jugador = {
		"vida_max": float(stats_base.get("vida", 100.0)),
		"energia_max": float(stats_base.get("energia", 100.0)),
		"mana_max": mana_inicial,
		"multiplicador_dano": float(stats_base.get("mult_ataque", 1.0)),
		"duracion_berserker_extra": 0.0,
		"vidas_extra_disponibles": 0,
		"vidas_extra_usadas": 0,
		"ultimo_nivel_compra_vida_extra": 0,
		"cargas_dash_extra": 0,
		"saltos_aire_extra": 0,
		"regen_salud_seg": float(stats_base.get("regen_salud", 1.5)),
		"niveles_mejoras": {
			"vida": 0,
			"energia": 0,
			"dano": 0,
			"mana": 0,
			"berserker": 0,
			"regeneracion": 0,
			"dash_extra": 0,
			"salto_extra": 0,
			"vida_extra": 0,
		},
	}

	var id_principal: String = str(stats_base.get("arma_principal_inicial", "espada_escudo_inicial"))
	var id_secundaria: String = str(stats_base.get("arma_secundaria_inicial", "arco_normal"))
	arma_principal_equipada = CombatDatabase.crear_arma(id_principal)
	if id_secundaria.is_empty():
		arma_secundaria_equipada = null
	else:
		arma_secundaria_equipada = CombatDatabase.crear_arma(id_secundaria)

	if nombre_clase == "Hechicero":
		hechizos_obtenidos = ["curacion", "congelar_enemigos", "efecto_aleatorio"]
		SignalBus.hechizo_seleccionado.emit(CombatDatabase.obtener_hechizo(hechizos_obtenidos[0]), 0)
	else:
		hechizos_obtenidos = []


# ============================================================================
# API DE MODO DEBUG Y SANDBOX EN VIVO (FASE 9.2)
# ============================================================================

func _obtener_jugador_activo_escena() -> PlayerBase:
	var arbol: SceneTree = get_tree()
	if arbol == null:
		return null
	for cand: Node in arbol.get_nodes_in_group(SignalBus.GRUPO_PLAYER):
		if cand is PlayerBase and is_instance_valid(cand) and not cand.is_queued_for_deletion():
			return cand as PlayerBase
	return null


func activar_modo_debug(activo: bool = true) -> void:
	modo_debug_activo = activo
	debug_vida_infinita = activo
	if not activo:
		debug_vuelo_activo = false
		debug_enemigos_pacificos = false
	var jug: PlayerBase = _obtener_jugador_activo_escena()
	if jug != null and jug.has_method("sincronizar_estado_debug"):
		jug.call("sincronizar_estado_debug")


func debug_mejorar_estadistica_directa(tipo_mejora: String, cantidad: float = 1.0) -> void:
	var pasadas: int = maxi(1, int(round(cantidad)))
	if tipo_mejora == "dano_base":
		estadisticas_jugador["dano_base"] = float(estadisticas_jugador.get("dano_base", 0.0)) + cantidad
	elif tipo_mejora == "vida_extra":
		estadisticas_jugador["vidas_extra_disponibles"] = int(estadisticas_jugador.get("vidas_extra_disponibles", 0)) + pasadas
		estadisticas_jugador["ultimo_nivel_compra_vida_extra"] = nivel_actual
		var dict_niv_ve: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
		dict_niv_ve["vida_extra"] = int(dict_niv_ve.get("vida_extra", 0)) + pasadas
		estadisticas_jugador["niveles_mejoras"] = dict_niv_ve
	else:
		for _i: int in range(pasadas):
			puntos_mejora_disponibles += 1
			var aplicado: bool = aplicar_mejora_personaje(tipo_mejora)
			if not aplicado:
				puntos_mejora_disponibles = maxi(0, puntos_mejora_disponibles - 1)
				if tipo_mejora == "mana":
					estadisticas_jugador["mana_max"] = float(estadisticas_jugador.get("mana_max", 100.0)) + 25.0
					var dn_m: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
					dn_m["mana"] = int(dn_m.get("mana", 0)) + 1
					estadisticas_jugador["niveles_mejoras"] = dn_m
				elif tipo_mejora == "berserker" or tipo_mejora == "especial_clase" or tipo_mejora == "duracion_berserker":
					estadisticas_jugador["duracion_berserker_extra"] = float(estadisticas_jugador.get("duracion_berserker_extra", 0.0)) + 2.5
					var dn_b: Dictionary = estadisticas_jugador.get("niveles_mejoras", {})
					dn_b["berserker"] = int(dn_b.get("berserker", 0)) + 1
					estadisticas_jugador["niveles_mejoras"] = dn_b

	var jug: PlayerBase = _obtener_jugador_activo_escena()
	if jug != null:
		jug.salud_max = float(estadisticas_jugador.get("vida_max", jug.salud_max))
		jug.salud_actual = jug.salud_max
		jug.energia_max = float(estadisticas_jugador.get("energia_max", jug.energia_max))
		jug.energia_actual = jug.energia_max
		if jug.tipo_recurso_especial == "Mana":
			jug.recurso_especial_max = maxf(25.0, float(estadisticas_jugador.get("mana_max", jug.recurso_especial_max)))
			jug.recurso_especial_actual = jug.recurso_especial_max
		jug.regen_salud_por_seg = float(estadisticas_jugador.get("regen_salud_seg", jug.regen_salud_por_seg))
		jug._recalcular_cargas_dash_maximas()
		jug.cargas_dash_actuales = jug.cargas_dash_max
		jug.recalcular_saltos_aire_maximos()
		jug.saltos_aire_restantes = jug.saltos_aire_max
		SignalBus.salud_cambiada.emit(jug.salud_actual, jug.salud_max)
		SignalBus.energia_cambiada.emit(jug.energia_actual, jug.energia_max)
		SignalBus.recurso_especial_cambiado.emit(jug.recurso_especial_actual, jug.recurso_especial_max, jug.tipo_recurso_especial)


func debug_subir_niveles(cantidad: int = 1) -> void:
	var inc: int = maxi(1, cantidad)
	nivel_actual += inc
	puntos_mejora_disponibles += inc
	SignalBus.nivel_subido.emit(nivel_actual, puntos_mejora_disponibles)
	SignalBus.experiencia_ganada.emit(0, xp_actual, CombatDatabase.calcular_xp_requerida_nivel(nivel_actual))


func debug_equipar_arma_libre(id_arma: String, en_slot_principal: bool = true) -> bool:
	var id_resuelto: String = str(CombatDatabase.ALIASES_ARMAS.get(id_arma, id_arma))
	var nueva: WeaponData = null
	if CombatDatabase.CATALOGO_ARMAS.has(id_resuelto):
		nueva = CombatDatabase.crear_arma(id_resuelto)
	elif id_arma == "guadana":
		nueva = CombatDatabase.crear_arma("martillo_dos_manos")
		nueva.id = "guadana"
		nueva.nombre = "Guadaña"
	else:
		return false
	if en_slot_principal:
		nueva.slot = "Principal"
		if arma_principal_equipada != null:
			_transferir_progresion_arma(arma_principal_equipada, nueva)
		arma_principal_equipada = nueva
	else:
		nueva.slot = "Secundaria"
		if arma_secundaria_equipada != null:
			_transferir_progresion_arma(arma_secundaria_equipada, nueva)
		arma_secundaria_equipada = nueva

	var jug: PlayerBase = _obtener_jugador_activo_escena()
	if jug != null:
		if en_slot_principal:
			jug.usando_arma_principal = true
			jug.arma_activa = arma_principal_equipada
			jug.arma_secundaria_reserva = arma_secundaria_equipada
		else:
			if jug.usando_arma_principal:
				jug.arma_activa = arma_principal_equipada
				jug.arma_secundaria_reserva = arma_secundaria_equipada
			else:
				jug.arma_activa = arma_secundaria_equipada
				jug.arma_secundaria_reserva = arma_principal_equipada
		jug._actualizar_modelos_armas_3d()

	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)
	return true


@warning_ignore("unused_parameter")
func debug_modificar_arma_activa(tipo_mod: String, _valor: float = 1.0) -> void:
	var jug: PlayerBase = _obtener_jugador_activo_escena()
	var arma_obj: WeaponData = null
	if jug != null and jug.arma_activa != null:
		arma_obj = jug.arma_activa
	else:
		arma_obj = arma_principal_equipada
	if arma_obj == null:
		return

	match tipo_mod:
		"dano":
			arma_obj.bonus_dano_pct += 15
			arma_obj.nivel += 1
		"velocidad":
			arma_obj.bonus_velocidad_pct += 12
			arma_obj.nivel += 1
		"veneno", "electricidad", "fuego", "sangrado":
			var actuales: int = int(arma_obj.efectos_elementales.get(tipo_mod, 0))
			arma_obj.efectos_elementales[tipo_mod] = actuales + 1
			arma_obj.nivel += 1
		_:
			return

	if jug != null:
		jug._actualizar_modelos_armas_3d()
	SignalBus.arma_cambiada.emit(arma_principal_equipada, arma_secundaria_equipada)


func debug_desbloquear_hechizo_libre(id_hechizo: String = "TODOS") -> void:
	if id_hechizo == "TODOS":
		var todos: Array[String] = CombatDatabase.obtener_todos_ids_hechizos()
		for h_id: String in todos:
			if not hechizos_obtenidos.has(h_id):
				hechizos_obtenidos.append(h_id)
	elif CombatDatabase.CATALOGO_HECHIZOS.has(id_hechizo):
		if not hechizos_obtenidos.has(id_hechizo):
			hechizos_obtenidos.append(id_hechizo)

	if not hechizos_obtenidos.is_empty():
		SignalBus.hechizo_seleccionado.emit(CombatDatabase.obtener_hechizo(hechizos_obtenidos[0]), 0)


func debug_cambiar_dificultad_en_vivo(nueva_dificultad: String) -> void:
	if CombatDatabase.DIFICULTADES.has(nueva_dificultad):
		dificultad_actual = nueva_dificultad
```

### `autoloads/SaveManager.gd` — Persistencia JSON portable, museo y remapeo de controles

```gdscript
extends Node
## Gestor de persistencia portable en JSON para la partida activa y el historial del Museo.

const FILE_NAME: String = "midival_data.json"

var _datos: Dictionary = {
	"partida_activa": null,
	"partidas_museo": [],
	"controles_usuario": {},
}


func _ready() -> void:
	cargar_datos()


func obtener_ruta_guardado() -> String:
	if not OS.has_feature("editor"):
		var dir_ejecutable: String = OS.get_executable_path().get_base_dir()
		if not dir_ejecutable.is_empty():
			var ruta_portable: String = dir_ejecutable.path_join(FILE_NAME)
			if FileAccess.file_exists(ruta_portable):
				var archivo_existente: FileAccess = FileAccess.open(ruta_portable, FileAccess.READ_WRITE)
				if archivo_existente != null:
					archivo_existente.close()
					return ruta_portable
			else:
				var ruta_prueba: String = dir_ejecutable.path_join(".midival_perm_check.tmp")
				var archivo_prueba: FileAccess = FileAccess.open(ruta_prueba, FileAccess.WRITE)
				if archivo_prueba != null:
					archivo_prueba.close()
					DirAccess.remove_absolute(ruta_prueba)
					return ruta_portable

	return "user://" + FILE_NAME


func cargar_datos() -> void:
	_datos = _crear_estructura_vacia()
	var ruta: String = obtener_ruta_guardado()
	if not FileAccess.file_exists(ruta):
		UIKit.aplicar_controles_guardados(_datos["controles_usuario"])
		return

	var contenido: String = FileAccess.get_file_as_string(ruta)
	if contenido.strip_edges().is_empty():
		UIKit.aplicar_controles_guardados(_datos["controles_usuario"])
		return

	var parseado: Variant = JSON.parse_string(contenido)
	if not (parseado is Dictionary):
		push_warning("SaveManager: Formato JSON inválido en %s. Se restauró estructura base." % ruta)
		UIKit.aplicar_controles_guardados(_datos["controles_usuario"])
		return

	var dict_leido: Dictionary = parseado
	var activa_raw: Variant = dict_leido.get("partida_activa", null)
	if activa_raw is Dictionary:
		var dict_activa: Dictionary = activa_raw
		_datos["partida_activa"] = dict_activa.duplicate(true)
	else:
		_datos["partida_activa"] = null

	var museo_limpio: Array[Dictionary] = []
	var museo_raw: Variant = dict_leido.get("partidas_museo", [])
	if museo_raw is Array:
		var arreglo_museo: Array = museo_raw
		for entrada: Variant in arreglo_museo:
			if entrada is Dictionary:
				var dict_entrada: Dictionary = entrada
				museo_limpio.append(dict_entrada.duplicate(true))
	_datos["partidas_museo"] = museo_limpio

	var controles_raw: Variant = dict_leido.get("controles_usuario", {})
	if controles_raw is Dictionary:
		var dict_controles: Dictionary = controles_raw
		_datos["controles_usuario"] = dict_controles.duplicate(true)
	else:
		_datos["controles_usuario"] = {}

	UIKit.aplicar_controles_guardados(_datos["controles_usuario"])


func guardar_datos() -> bool:
	_asegurar_llaves_raiz()
	var texto_json: String = JSON.stringify(_datos, "\t")
	var ruta: String = obtener_ruta_guardado()

	var archivo: FileAccess = FileAccess.open(ruta, FileAccess.WRITE)
	if archivo == null and ruta != ("user://" + FILE_NAME):
		ruta = "user://" + FILE_NAME
		archivo = FileAccess.open(ruta, FileAccess.WRITE)

	if archivo == null:
		push_error("SaveManager: No fue posible escribir el archivo de guardado en %s." % ruta)
		return false

	archivo.store_string(texto_json)
	archivo.close()
	return true


func guardar_partida_activa(estado_partida: Dictionary) -> void:
	_asegurar_llaves_raiz()
	_datos["partida_activa"] = estado_partida.duplicate(true)
	guardar_datos()


func obtener_partida_activa() -> Variant:
	var activa_raw: Variant = _datos.get("partida_activa", null)
	if activa_raw is Dictionary:
		var dict_activa: Dictionary = activa_raw
		return dict_activa.duplicate(true)
	return null


func hay_partida_activa() -> bool:
	var activa_raw: Variant = _datos.get("partida_activa", null)
	if activa_raw is Dictionary:
		var dict_activa: Dictionary = activa_raw
		return not dict_activa.is_empty()
	return false


func limpiar_partida_activa() -> void:
	_asegurar_llaves_raiz()
	_datos["partida_activa"] = null
	guardar_datos()


func registrar_partida_museo(registro: Dictionary) -> void:
	_asegurar_llaves_raiz()
	var id_secuencial: String = _generar_siguiente_id_partida()
	registro["id_partida"] = id_secuencial

	var copia_registro: Dictionary = registro.duplicate(true)
	var lista_actual: Array[Dictionary] = obtener_partidas_museo(false)
	lista_actual.append(copia_registro)

	_datos["partidas_museo"] = lista_actual
	_datos["partida_activa"] = null
	guardar_datos()


func obtener_partidas_museo(ordenar_por_xp: bool = true) -> Array[Dictionary]:
	_asegurar_llaves_raiz()
	var resultado: Array[Dictionary] = []
	var museo_raw: Variant = _datos.get("partidas_museo", [])
	if museo_raw is Array:
		var arreglo_museo: Array = museo_raw
		for item: Variant in arreglo_museo:
			if item is Dictionary:
				var dict_item: Dictionary = item
				resultado.append(dict_item.duplicate(true))

	if ordenar_por_xp and resultado.size() > 1:
		resultado.sort_custom(_comparar_registros_por_xp)

	return resultado


func guardar_controles_usuario(mapa_controles: Dictionary) -> void:
	_asegurar_llaves_raiz()
	_datos["controles_usuario"] = mapa_controles.duplicate(true)
	guardar_datos()


func obtener_controles_usuario() -> Dictionary:
	_asegurar_llaves_raiz()
	var raw: Variant = _datos.get("controles_usuario", {})
	if raw is Dictionary:
		var dict_ctrl: Dictionary = raw
		return dict_ctrl.duplicate(true)
	return {}


func _crear_estructura_vacia() -> Dictionary:
	var lista_vacia: Array[Dictionary] = []
	var controles_vacios: Dictionary = {}
	return {
		"partida_activa": null,
		"partidas_museo": lista_vacia,
		"controles_usuario": controles_vacios,
	}


func _asegurar_llaves_raiz() -> void:
	if not _datos.has("partida_activa"):
		_datos["partida_activa"] = null
	if not _datos.has("partidas_museo") or not (_datos["partidas_museo"] is Array):
		var lista_vacia: Array[Dictionary] = []
		_datos["partidas_museo"] = lista_vacia
	if not _datos.has("controles_usuario") or not (_datos["controles_usuario"] is Dictionary):
		var dict_vacio: Dictionary = {}
		_datos["controles_usuario"] = dict_vacio


func _generar_siguiente_id_partida() -> String:
	var lista_museo: Array[Dictionary] = obtener_partidas_museo(false)
	var maximo_indice: int = lista_museo.size()

	for entrada: Dictionary in lista_museo:
		var id_existente: String = str(entrada.get("id_partida", ""))
		if id_existente.begins_with("run_"):
			var sufijo: String = id_existente.trim_prefix("run_")
			if sufijo.is_valid_int():
				var valor_id: int = sufijo.to_int()
				if valor_id > maximo_indice:
					maximo_indice = valor_id

	return "run_%03d" % (maximo_indice + 1)


func _comparar_registros_por_xp(a: Dictionary, b: Dictionary) -> bool:
	var xp_a: int = _extraer_xp_total(a)
	var xp_b: int = _extraer_xp_total(b)
	if xp_a != xp_b:
		return xp_a > xp_b
	var ronda_a: int = int(a.get("ronda_alcanzada", 0))
	var ronda_b: int = int(b.get("ronda_alcanzada", 0))
	return ronda_a > ronda_b


func _extraer_xp_total(registro: Dictionary) -> int:
	var personaje_raw: Variant = registro.get("personaje", {})
	if personaje_raw is Dictionary:
		var dict_personaje: Dictionary = personaje_raw
		if dict_personaje.has("xp_total_acumulada"):
			return int(dict_personaje.get("xp_total_acumulada", 0))
		if dict_personaje.has("xp_total"):
			return int(dict_personaje.get("xp_total", 0))
	return int(registro.get("xp_total_acumulada", 0))
```

### `autoloads/AudioManager.gd` — Gestión procedural y de buses de audio SFX/BGM

```gdscript
extends Node
## Gestor ligero de audio con buses lógicos independientes y pool de voces para SFX 2D y 3D.

const BUS_MASTER: String = "Master"
const BUS_MUSICA: String = "Music"
const BUS_SFX: String = "SFX"
const TAMANO_POOL_SFX: int = 12
const CARPETA_SFX: String = "res://assets/audio/sfx/"
const CARPETA_MUSICA: String = "res://assets/audio/music/"

var volumen_musica: float = 0.8:
	set(valor):
		volumen_musica = clampf(valor, 0.0, 1.0)
		_actualizar_volumenes_audio()

var volumen_sfx: float = 0.9:
	set(valor):
		volumen_sfx = clampf(valor, 0.0, 1.0)
		_actualizar_volumenes_audio()

var _bus_musica_activo: String = BUS_MASTER
var _bus_sfx_activo: String = BUS_MASTER
var _reproductor_musica: AudioStreamPlayer = null
var _pool_sfx: Array[AudioStreamPlayer] = []
var _pool_sfx_3d: Array[AudioStreamPlayer3D] = []
var _indice_sfx_2d: int = 0
var _indice_sfx_3d: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_configurar_buses_logicos()
	_instanciar_reproductores()
	_actualizar_volumenes_audio()


func reproducir_musica(ruta: String) -> void:
	if _reproductor_musica == null:
		return

	var ruta_valida: String = _resolver_ruta_audio(ruta, CARPETA_MUSICA)
	if ruta_valida.is_empty():
		return

	var recurso: Resource = ResourceLoader.load(ruta_valida)
	if not (recurso is AudioStream):
		return

	var stream_musica: AudioStream = recurso
	if _reproductor_musica.stream == stream_musica and _reproductor_musica.playing:
		return

	_reproductor_musica.stream = stream_musica
	_reproductor_musica.volume_db = _calcular_db_jugador(volumen_musica, _bus_musica_activo)
	_reproductor_musica.play()


func detener_musica() -> void:
	if _reproductor_musica != null and _reproductor_musica.playing:
		_reproductor_musica.stop()


func reproducir_sfx(ruta_o_nombre: String) -> void:
	if _pool_sfx.is_empty():
		return

	var ruta_valida: String = _resolver_ruta_audio(ruta_o_nombre, CARPETA_SFX)
	if ruta_valida.is_empty():
		return

	var recurso: Resource = ResourceLoader.load(ruta_valida)
	if not (recurso is AudioStream):
		return

	var stream_sfx: AudioStream = recurso
	var reproductor: AudioStreamPlayer = _obtener_reproductor_sfx_disponible()
	reproductor.stream = stream_sfx
	reproductor.volume_db = _calcular_db_jugador(volumen_sfx, _bus_sfx_activo)
	reproductor.pitch_scale = randf_range(0.96, 1.04)
	reproductor.play()


func reproducir_sfx_3d(ruta_o_nombre: String, posicion_global: Vector3) -> void:
	if _pool_sfx_3d.is_empty():
		return

	var ruta_valida: String = _resolver_ruta_audio(ruta_o_nombre, CARPETA_SFX)
	if ruta_valida.is_empty():
		return

	var recurso: Resource = ResourceLoader.load(ruta_valida)
	if not (recurso is AudioStream):
		return

	var stream_sfx: AudioStream = recurso
	var reproductor_3d: AudioStreamPlayer3D = _obtener_reproductor_sfx_3d_disponible()
	reproductor_3d.global_position = posicion_global
	reproductor_3d.stream = stream_sfx
	reproductor_3d.volume_db = _calcular_db_jugador(volumen_sfx, _bus_sfx_activo)
	reproductor_3d.pitch_scale = randf_range(0.95, 1.05)
	reproductor_3d.play()


func _configurar_buses_logicos() -> void:
	var idx_musica: int = AudioServer.get_bus_index(BUS_MUSICA)
	if idx_musica == -1:
		var nuevo_idx_musica: int = AudioServer.bus_count
		AudioServer.add_bus(nuevo_idx_musica)
		AudioServer.set_bus_name(nuevo_idx_musica, BUS_MUSICA)
		AudioServer.set_bus_send(nuevo_idx_musica, BUS_MASTER)
		idx_musica = AudioServer.get_bus_index(BUS_MUSICA)
	_bus_musica_activo = BUS_MUSICA if idx_musica != -1 else BUS_MASTER

	var idx_sfx: int = AudioServer.get_bus_index(BUS_SFX)
	if idx_sfx == -1:
		var nuevo_idx_sfx: int = AudioServer.bus_count
		AudioServer.add_bus(nuevo_idx_sfx)
		AudioServer.set_bus_name(nuevo_idx_sfx, BUS_SFX)
		AudioServer.set_bus_send(nuevo_idx_sfx, BUS_MASTER)
		idx_sfx = AudioServer.get_bus_index(BUS_SFX)
	_bus_sfx_activo = BUS_SFX if idx_sfx != -1 else BUS_MASTER


func _instanciar_reproductores() -> void:
	_reproductor_musica = AudioStreamPlayer.new()
	_reproductor_musica.name = "MusicPlayer"
	_reproductor_musica.bus = _bus_musica_activo
	add_child(_reproductor_musica)

	_pool_sfx.clear()
	_pool_sfx_3d.clear()

	for i: int in range(TAMANO_POOL_SFX):
		var player_2d: AudioStreamPlayer = AudioStreamPlayer.new()
		player_2d.name = "SFXPlayer2D_%02d" % i
		player_2d.bus = _bus_sfx_activo
		add_child(player_2d)
		_pool_sfx.append(player_2d)

		var player_3d: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		player_3d.name = "SFXPlayer3D_%02d" % i
		player_3d.bus = _bus_sfx_activo
		add_child(player_3d)
		_pool_sfx_3d.append(player_3d)


func _actualizar_volumenes_audio() -> void:
	var idx_musica: int = AudioServer.get_bus_index(BUS_MUSICA)
	if idx_musica != -1:
		AudioServer.set_bus_volume_db(idx_musica, _lineal_a_db(volumen_musica))
	elif _reproductor_musica != null:
		_reproductor_musica.volume_db = _lineal_a_db(volumen_musica)

	var idx_sfx: int = AudioServer.get_bus_index(BUS_SFX)
	if idx_sfx != -1:
		AudioServer.set_bus_volume_db(idx_sfx, _lineal_a_db(volumen_sfx))


func _calcular_db_jugador(volumen_lineal: float, bus_asignado: String) -> float:
	if bus_asignado == BUS_MASTER:
		return _lineal_a_db(volumen_lineal)
	return 0.0


func _lineal_a_db(valor_lineal: float) -> float:
	if valor_lineal <= 0.0001:
		return -80.0
	return linear_to_db(clampf(valor_lineal, 0.0001, 1.0))


func _obtener_reproductor_sfx_disponible() -> AudioStreamPlayer:
	for player: AudioStreamPlayer in _pool_sfx:
		if not player.playing:
			return player
	var seleccionado: AudioStreamPlayer = _pool_sfx[_indice_sfx_2d]
	_indice_sfx_2d = (_indice_sfx_2d + 1) % _pool_sfx.size()
	return seleccionado


func _obtener_reproductor_sfx_3d_disponible() -> AudioStreamPlayer3D:
	for player_3d: AudioStreamPlayer3D in _pool_sfx_3d:
		if not player_3d.playing:
			return player_3d
	var seleccionado_3d: AudioStreamPlayer3D = _pool_sfx_3d[_indice_sfx_3d]
	_indice_sfx_3d = (_indice_sfx_3d + 1) % _pool_sfx_3d.size()
	return seleccionado_3d


func _resolver_ruta_audio(ruta_o_nombre: String, carpeta_por_defecto: String) -> String:
	var limpia: String = ruta_o_nombre.strip_edges()
	if limpia.is_empty():
		return ""

	if limpia.begins_with("res://"):
		return limpia if ResourceLoader.exists(limpia) else ""

	var base: String = carpeta_por_defecto + limpia
	if ResourceLoader.exists(base):
		return base

	var extensiones: Array[String] = [".wav", ".ogg", ".mp3"]
	for ext: String in extensiones:
		var candidata: String = base + ext
		if ResourceLoader.exists(candidata):
			return candidata

	return ""
```

### `resources/EnemyStats.gd` — Resource EnemyStats

```gdscript
class_name EnemyStats
extends Resource
## Recurso de datos con las estadísticas base y propiedades tácticas de cada criatura del Bestiario.

@export var id: String = ""
@export var nombre: String = ""
@export_enum("Bosque", "Montanas", "Volcan") var bioma: String = "Bosque"
@export_range(1, 4) var categoria: int = 1
@export var vida_base: float = 30.0
@export var dano_base: float = 18.0
@export var velocidad_movimiento: float = 4.0
@export var xp_base: int = 25
@export var resistencia_parry: float = 0.0
@export var costo_agarre_energia: float = 15.0
@export var inmune_agarre: bool = false
@export var ataque_es_pesado: bool = false
@export var rol: String = "melee"
@export var parametros_especiales: Dictionary = {}


func _init() -> void:
	parametros_especiales = {}
```

### `resources/WeaponData.gd` — Resource WeaponData

```gdscript
class_name WeaponData
extends Resource
## Recurso de datos que define las estadísticas base, mejoras y efectos elementales de un arma.

@export var id: String = ""
@export var nombre: String = ""
@export_enum("Caballero", "Barbaro", "Hechicero") var clase_permitida: String = "Caballero"
@export_enum("Principal", "Secundaria", "Especial") var slot: String = "Principal"
@export var dano_base: float = 20.0
@export var velocidad_ataque: float = 1.0
@export var costo_recurso: float = 0.0
@export_enum("Ninguno", "Energia", "Mana", "PesoEnemigo") var tipo_recurso: String = "Energia"
@export var usa_escudo: bool = false
@export var mitigacion_bloqueo: float = 0.0
@export var enfriamiento_rotura_escudo: float = 4.0
@export var nivel: int = 1
@export var bonus_dano_pct: int = 0
@export var bonus_velocidad_pct: int = 0
@export var efectos_elementales: Dictionary = {
	"fuego": 0,
	"sangrado": 0,
	"veneno": 0,
	"electricidad": 0,
}
@export var parametros_especiales: Dictionary = {}


func _init() -> void:
	efectos_elementales = {
		"fuego": 0,
		"sangrado": 0,
		"veneno": 0,
		"electricidad": 0,
	}
	parametros_especiales = {}


func obtener_dano_actual() -> float:
	return dano_base * (1.0 + float(bonus_dano_pct) / 100.0)


func obtener_velocidad_actual() -> float:
	return velocidad_ataque * (1.0 + float(bonus_velocidad_pct) / 100.0)


func to_dict() -> Dictionary:
	return {
		"nombre": nombre,
		"nivel": nivel,
		"bonus_dano_pct": bonus_dano_pct,
		"bonus_velocidad_pct": bonus_velocidad_pct,
		"efectos_elementales": {
			"fuego": int(efectos_elementales.get("fuego", 0)),
			"sangrado": int(efectos_elementales.get("sangrado", 0)),
			"veneno": int(efectos_elementales.get("veneno", 0)),
			"electricidad": int(efectos_elementales.get("electricidad", 0)),
		},
	}


static func from_dict(data: Dictionary) -> WeaponData:
	var arma: WeaponData = WeaponData.new()
	arma.id = str(data.get("id", ""))
	arma.nombre = str(data.get("nombre", ""))
	arma.nivel = maxi(1, int(data.get("nivel", 1)))
	arma.bonus_dano_pct = int(data.get("bonus_dano_pct", 0))
	arma.bonus_velocidad_pct = int(data.get("bonus_velocidad_pct", 0))

	var efectos_raw: Variant = data.get("efectos_elementales", {})
	if efectos_raw is Dictionary:
		var dict_efectos: Dictionary = efectos_raw
		arma.efectos_elementales = {
			"fuego": int(dict_efectos.get("fuego", 0)),
			"sangrado": int(dict_efectos.get("sangrado", 0)),
			"veneno": int(dict_efectos.get("veneno", 0)),
			"electricidad": int(dict_efectos.get("electricidad", 0)),
		}
	return arma
```

### `resources/SpellData.gd` — Resource SpellData

```gdscript
class_name SpellData
extends Resource
## Recurso de datos que define un hechizo temporal obtenible durante una incursión.

@export var id: String = ""
@export var nombre: String = ""
@export var costo_mana: float = 30.0
@export var cooldown: float = 15.0
@export var duracion: float = 0.0
@export var radio: float = 0.0
@export var valor_efecto: float = 0.0
@export var descripcion: String = ""
@export var parametros_especiales: Dictionary = {}


func _init() -> void:
	parametros_especiales = {}


func calcular_costo_mana_efectivo(descuento_pct: float = 0.0) -> float:
	var factor: float = clampf(1.0 - descuento_pct, 0.0, 1.0)
	return costo_mana * factor
```

### `resources/RunRecord.gd` — Resource RunRecord

```gdscript
class_name RunRecord
extends Resource
## Estructura tipada que encapsula el estado o registro histórico de una incursión para JSON y Museo.

@export var id_partida: String = ""
@export var resultado: String = "EN_CURSO"
@export var ronda_alcanzada: int = 1
@export var mapa: String = "Bosque"
@export var dificultad: String = "Facil"
@export var multiplicador_xp_dificultad: float = 1.0
@export var tiempo_partida_segundos: int = 0
@export var tiempo_formateado: String = "00:00"
@export var personaje: Dictionary = {}
@export var equipamiento: Dictionary = {}
@export var hechizos_obtenidos: Array[String] = []


func _init() -> void:
	personaje = {}
	equipamiento = {}
	hechizos_obtenidos = []


func to_dict() -> Dictionary:
	var lista_hechizos: Array[String] = []
	for hechizo_id: String in hechizos_obtenidos:
		lista_hechizos.append(hechizo_id)

	return {
		"id_partida": id_partida,
		"resultado": resultado,
		"ronda_alcanzada": ronda_alcanzada,
		"mapa": mapa,
		"dificultad": dificultad,
		"multiplicador_xp_dificultad": multiplicador_xp_dificultad,
		"tiempo_partida_segundos": tiempo_partida_segundos,
		"tiempo_formateado": tiempo_formateado,
		"personaje": personaje.duplicate(true),
		"equipamiento": equipamiento.duplicate(true),
		"hechizos_obtenidos": lista_hechizos,
	}


static func from_dict(data: Dictionary) -> RunRecord:
	var registro: RunRecord = RunRecord.new()
	registro.id_partida = str(data.get("id_partida", ""))
	registro.resultado = str(data.get("resultado", "EN_CURSO"))
	registro.ronda_alcanzada = maxi(1, int(data.get("ronda_alcanzada", 1)))
	registro.mapa = str(data.get("mapa", "Bosque"))
	registro.dificultad = str(data.get("dificultad", "Facil"))
	registro.multiplicador_xp_dificultad = float(data.get("multiplicador_xp_dificultad", 1.0))
	registro.tiempo_partida_segundos = maxi(0, int(data.get("tiempo_partida_segundos", 0)))
	registro.tiempo_formateado = str(data.get("tiempo_formateado", "00:00"))

	var personaje_raw: Variant = data.get("personaje", {})
	if personaje_raw is Dictionary:
		var dict_personaje: Dictionary = personaje_raw
		registro.personaje = dict_personaje.duplicate(true)

	var equipamiento_raw: Variant = data.get("equipamiento", {})
	if equipamiento_raw is Dictionary:
		var dict_equipamiento: Dictionary = equipamiento_raw
		registro.equipamiento = dict_equipamiento.duplicate(true)

	var hechizos_raw: Variant = data.get("hechizos_obtenidos", [])
	var lista_tipada: Array[String] = []
	if hechizos_raw is Array:
		var arreglo_hechizos: Array = hechizos_raw
		for item: Variant in arreglo_hechizos:
			lista_tipada.append(str(item))
	registro.hechizos_obtenidos = lista_tipada

	return registro
```


---

## Sección 4: Arquitectura y código clave del sistema de Jugador (`res://scenes/player/`)

### Jerarquía de nodos de `PlayerBase.tscn`, subclases y nodos instanciados en ejecución

```text
PlayerBase [CharacterBody3D] (script=res://scenes/player/PlayerBase.gd; groups=["player"]; en runtime collision_mask = 1 | 4 normalmente y 0 en DASH/vuelo debug)
├── StandingCollision [CollisionShape3D]  # CapsuleShape3D (radius=0.4; ALTURA_CAPSULA_PIE=1.8 en y=0.9 / ALTURA_CAPSULA_SLIDE=0.9 en y=0.45)
├── VisualRoot [Node3D]                   # Referencia @onready raiz_visual
│   ├── BodyMesh [MeshInstance3D]         # Referencia @onready malla_cuerpo (oculta cuando se usa .glb; visible/material en fallback)
│   ├── ParryShieldVFX [MeshInstance3D]   # Nodo de PlayerBase.tscn (@onready vfx_escudo_parry, visible=false por defecto)
│   ├── CharacterGLBModel_<Clase> [Node3D] # Instanciado en runtime por instanciar_modelo_glb_clase(clase) dentro de VisualRoot (_modelo_clase_3d)
│   ├── SlideDustParticles [CPUParticles3D] # Instanciado en runtime (_particulas_deslizamiento_3d) al entrar en DESLIZAMIENTO
│   ├── WeaponAttachment3P [Node3D]       # Instanciado en runtime (anclaje_arma_3p): mano derecha 3P
│   ├── WeaponAttachmentLeft3P [Node3D]   # Instanciado en runtime (anclaje_mano_izq_3p): mano izquierda 3P
│   └── WeaponAttachmentSecondary3P [Node3D] # Instanciado en runtime (anclaje_reserva_3p): espalda/secundario 3P
├── HeadPivot [Node3D]                    # Referencia @onready pivote_cabeza (ALTURA_CABEZA_PIE=1.6 / ALTURA_CABEZA_SLIDE=0.8)
│   ├── FirstPersonCamera [Camera3D]      # Referencia @onready camara_1p (fov=90.0)
│   ├── InteractionRay [RayCast3D]        # Referencia @onready rayo_interaccion (target_position=(0,0,-3) en .tscn -> Vector3(0,0,-4.5) en _ready())
│   ├── WeaponAttachment1P [Node3D]       # Referencia @onready anclaje_arma_1p
│   ├── WeaponAttachmentLeft1P [Node3D]   # Instanciado en runtime (anclaje_mano_izq_1p): mano izquierda 1P
│   ├── MeleeHitbox [Area3D]              # Referencia @onready hitbox_melee
│   │   └── HitboxShape [CollisionShape3D]
│   └── SpringArm3D [SpringArm3D]         # Referencia @onready brazo_camara_3p (spring_length=3.5)
│       └── ThirdPersonCamera [Camera3D]  # Referencia @onready camara_3p (fov=75.0)
├── ElementalProcessor [Node]             # Instanciado en runtime si falta (script=res://scenes/weapons/ElementalProcessor.gd, procesador_elemental)
└── SpellCaster [Node]                    # Instanciado en runtime si falta (script=res://scenes/weapons/SpellCaster.gd, lanzador_hechizos)
```

**Escena hija `scenes/player/KnightPlayer.tscn`:**
```text
KnightPlayer [instance(res://scenes/player/PlayerBase.tscn)] (script=res://scenes/player/KnightController.gd)
│   ├── BodyMesh [Node]
```

**Escena hija `scenes/player/BarbarianPlayer.tscn`:**
```text
BarbarianPlayer [instance(res://scenes/player/PlayerBase.tscn)] (script=res://scenes/player/BarbarianController.gd)
│   ├── BodyMesh [Node]
```

**Escena hija `scenes/player/SorcererPlayer.tscn`:**
```text
SorcererPlayer [instance(res://scenes/player/PlayerBase.tscn)] (script=res://scenes/player/SorcererController.gd)
│   ├── BodyMesh [Node]
```

### Código fuente íntegro de shader GLB y cinemática corporal/manos en `PlayerBase.gd`

#### `PlayerBase._obtener_shader_articulacion_glb` (`scenes/player/PlayerBase.gd` L262–L400)

```gdscript
static func _obtener_shader_articulacion_glb() -> Shader:
	if _shader_articulacion_glb != null:
		return _shader_articulacion_glb
	var shader: Shader = Shader.new()
	shader.code = """shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform bool use_albedo_tex = false;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float roughness_val = 0.85;
uniform float metallic_val = 0.1;
uniform sampler2D orm_tex : hint_default_white, filter_nearest;
uniform bool use_orm_tex = false;
uniform sampler2D normal_tex : hint_normal, filter_nearest;
uniform bool use_normal_tex = false;

uniform vec3 model_min = vec3(-0.5, 0.0, -0.3);
uniform vec3 model_size = vec3(1.0, 1.78, 0.6);

uniform float walk_phase = 0.0;
uniform float walk_amount = 0.0;
uniform float air_amount = 0.0;
uniform float slide_amount = 0.0;
uniform float breathe_phase = 0.0;
uniform float torso_twist = 0.0;
uniform float torso_pitch = 0.0;

uniform vec3 right_arm_rot = vec3(0.54, -0.24, -0.72);
uniform vec3 left_arm_rot = vec3(0.46, 0.28, 0.72);

mat3 rot_x(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, c, -s), vec3(0.0, s, c));
}

mat3 rot_y(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat3(vec3(c, 0.0, s), vec3(0.0, 1.0, 0.0), vec3(-s, 0.0, c));
}

mat3 rot_z(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat3(vec3(c, -s, 0.0), vec3(s, c, 0.0), vec3(0.0, 0.0, 1.0));
}

void vertex() {
	vec3 sz = max(model_size, vec3(0.001));
	vec3 center = model_min + sz * 0.5;
	float h = clamp((VERTEX.y - model_min.y) / sz.y, 0.0, 1.0);
	float x_norm = (VERTEX.x - center.x) / (sz.x * 0.5);

	vec3 v = VERTEX;
	vec3 n = NORMAL;

	// 1. Articulación de piernas (h < 0.43) con transición suave central para túnicas
	if (h < 0.43) {
		float peso_pierna = clamp((0.43 - h) / 0.43, 0.0, 1.0);
		float lado_suave = smoothstep(-0.08, 0.08, x_norm);
		float peso_sep_centro = smoothstep(0.0, 0.14, abs(x_norm));
		float fase_pierna = mix(walk_phase + 3.14159265, walk_phase, lado_suave);
		float onda_paso = sin(fase_pierna);
		float elevacion_paso = max(0.0, cos(fase_pierna));
		float inv_slide = (1.0 - slide_amount);
		float z_zancada = onda_paso * 0.36 * sz.z * walk_amount * inv_slide * peso_pierna * peso_sep_centro;
		float y_paso = elevacion_paso * 0.08 * sz.y * walk_amount * inv_slide * peso_pierna * peso_sep_centro;
		float y_aire = air_amount * 0.08 * sz.y * inv_slide * peso_pierna * mix(0.45, 1.0, smoothstep(-0.10, 0.10, x_norm));

		// Postura de deslizamiento: pierna derecha (x_norm < 0) extendida al frente (+Z local),
		// pierna izquierda (x_norm > 0) flexionada hacia atrás y abierta lateralmente
		float z_slide = mix(0.34, -0.18, lado_suave) * sz.z * slide_amount * peso_pierna * peso_sep_centro;
		float y_slide = mix(0.06, 0.16, lado_suave) * sz.y * slide_amount * peso_pierna * mix(0.45, 1.0, peso_sep_centro);
		float x_slide = mix(-0.04, 0.12, lado_suave) * sz.x * slide_amount * peso_pierna * peso_sep_centro;

		v.x += x_slide;
		v.z += z_zancada + z_slide;
		v.y += y_paso + y_aire + y_slide;
	}

	// 2. Articulación de brazos desde los hombros (protegiendo cadera/túnica)
	float xa = abs(x_norm);
	float arm_min_h = mix(0.51, 0.39, smoothstep(0.34, 0.72, xa));
	float mascara_altura_brazo = smoothstep(arm_min_h - 0.04, arm_min_h + 0.05, h) * (1.0 - smoothstep(0.75, 0.84, h));
	float mascara_lateral_brazo = smoothstep(0.30, 0.48, xa);
	float peso_brazo = mascara_altura_brazo * mascara_lateral_brazo;

	if (peso_brazo > 0.001) {
		bool es_lado_pos = (x_norm > 0.0);
		vec3 rot_objetivo = es_lado_pos ? left_arm_rot : right_arm_rot;
		vec3 pivote_hombro = vec3(
			center.x + (es_lado_pos ? 1.0 : -1.0) * (sz.x * 0.20),
			model_min.y + sz.y * 0.64,
			center.z
		);
		mat3 m_brazo = rot_y(rot_objetivo.y * peso_brazo) * rot_x(rot_objetivo.x * peso_brazo) * rot_z(rot_objetivo.z * peso_brazo);
		v = pivote_hombro + m_brazo * (v - pivote_hombro);
		n = normalize(m_brazo * n);
	}

	// 3. Torsión e inclinación de torso superior (h > 0.38) acoplada a brazos extendidos
	float peso_torso = mix(smoothstep(0.38, 0.68, h), 0.96, peso_brazo);
	if (peso_torso > 0.001) {
		vec3 pivote_cintura = vec3(center.x, model_min.y + sz.y * 0.42, center.z);
		mat3 m_torso = rot_y(torso_twist * peso_torso) * rot_x(torso_pitch * peso_torso);
		v = pivote_cintura + m_torso * (v - pivote_cintura);
		n = normalize(m_torso * n);
		v.y += sin(breathe_phase) * 0.009 * sz.y * peso_torso;
	}

	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	vec4 base_col = albedo_color;
	if (use_albedo_tex) {
		vec4 tex_sample = texture(albedo_tex, UV);
		base_col.rgb *= tex_sample.rgb;
	}
	ALBEDO = base_col.rgb;
	float r_val = roughness_val;
	float m_val = metallic_val;
	if (use_orm_tex) {
		vec4 orm_sample = texture(orm_tex, UV);
		r_val *= orm_sample.g;
		m_val *= orm_sample.b;
	}
	ROUGHNESS = r_val;
	METALLIC = m_val;
	if (use_normal_tex) {
		NORMAL_MAP = texture(normal_tex, UV).xyz;
	}
}
"""
	_shader_articulacion_glb = shader
	return _shader_articulacion_glb
```

#### `PlayerBase.instanciar_modelo_glb_clase` (`scenes/player/PlayerBase.gd` L492–L582)

```gdscript
static func instanciar_modelo_glb_clase(
	nombre_clase: String,
	altura_objetivo: float = ALTURA_OBJETIVO_MODELO_CLASE,
	material_forzado: Material = null
) -> Node3D:
	var clave_clase: String = _normalizar_clave_clase_glb(nombre_clase)
	if clave_clase.is_empty():
		return null

	if not _cache_escenas_glb_clase.has(clave_clase):
		var rutas_raw: Variant = RUTAS_MODELOS_GLB_CLASE.get(clave_clase, [])
		if rutas_raw is Array:
			var rutas: Array = rutas_raw as Array
			for ruta_var: Variant in rutas:
				var ruta: String = str(ruta_var)
				if ResourceLoader.exists(ruta):
					var recurso: Resource = ResourceLoader.load(ruta)
					if recurso is PackedScene:
						_cache_escenas_glb_clase[clave_clase] = recurso as PackedScene
						break

	var escena_glb: PackedScene = _cache_escenas_glb_clase.get(clave_clase, null) as PackedScene
	if escena_glb == null:
		return null

	var nodo_raiz_glb: Node = escena_glb.instantiate()
	if not (nodo_raiz_glb is Node3D):
		if nodo_raiz_glb != null:
			nodo_raiz_glb.queue_free()
		return null

	var instancia_glb: Node3D = nodo_raiz_glb as Node3D
	var contenedor: Node3D = Node3D.new()
	contenedor.name = "CharacterGLBModel_%s" % clave_clase
	contenedor.add_child(instancia_glb)

	var estado_aabb: Dictionary = {
		"inicializado": false,
		"aabb": AABB(),
	}
	var lista_mallas: Array[MeshInstance3D] = []
	_recolectar_mallas_y_aabb_glb(instancia_glb, Transform3D.IDENTITY, estado_aabb, lista_mallas)

	var aabb_combinado: AABB = estado_aabb["aabb"] as AABB if bool(estado_aabb.get("inicializado", false)) else AABB(Vector3(-0.5, 0.0, -0.3), Vector3(1.0, ALTURA_OBJETIVO_MODELO_CLASE, 0.6))
	var lista_shader_mats: Array[ShaderMaterial] = []

	for mesh_inst: MeshInstance3D in lista_mallas:
		var aabb_malla: AABB = aabb_combinado
		if mesh_inst.mesh != null:
			var aabb_local: AABB = mesh_inst.get_aabb()
			if aabb_local.size.length_squared() > 0.000001:
				aabb_malla = aabb_local

		if material_forzado != null:
			var sm_forz: ShaderMaterial = _crear_shader_material_articulado_glb(null, aabb_malla, material_forzado)
			mesh_inst.material_override = sm_forz
			lista_shader_mats.append(sm_forz)
		elif mesh_inst.mesh != null:
			var num_superficies: int = mesh_inst.mesh.get_surface_count()
			var num_overrides: int = mesh_inst.get_surface_override_material_count()
			for idx: int in range(num_superficies):
				var mat_activo: Material = mesh_inst.get_active_material(idx)
				if mat_activo == null:
					mat_activo = mesh_inst.mesh.surface_get_material(idx)
				var sm_surf: ShaderMaterial = _crear_shader_material_articulado_glb(mat_activo, aabb_malla, null)
				if idx < num_overrides:
					mesh_inst.set_surface_override_material(idx, sm_surf)
				elif num_superficies == 1 and mesh_inst.material_override == null:
					mesh_inst.material_override = sm_surf
				lista_shader_mats.append(sm_surf)

	var escala_uniforme: float = 1.0
	if aabb_combinado.size.y > 0.001:
		escala_uniforme = altura_objetivo / aabb_combinado.size.y
		instancia_glb.scale = Vector3(escala_uniforme, escala_uniforme, escala_uniforme)
		# Los .glb exportados miran hacia +Z; rotamos PI sobre Y para alinear el frente con -Z de Godot.
		instancia_glb.rotation = Vector3(0.0, PI, 0.0)
		var centro_x: float = aabb_combinado.position.x + aabb_combinado.size.x * 0.5
		var centro_z: float = aabb_combinado.position.z + aabb_combinado.size.z * 0.5
		var min_y: float = aabb_combinado.position.y
		instancia_glb.position = Vector3(
			centro_x * escala_uniforme,
			-min_y * escala_uniforme,
			centro_z * escala_uniforme
		)

	contenedor.set_meta("shader_materials_articulados", lista_shader_mats)
	contenedor.set_meta("escala_normalizada", escala_uniforme)
	contenedor.set_meta("aabb_normalizado_size", aabb_combinado.size * escala_uniforme)

	return contenedor
```

#### `PlayerBase.aplicar_pose_modelo_glb` (`scenes/player/PlayerBase.gd` L603–L614)

```gdscript
static func aplicar_pose_modelo_glb(contenedor: Node3D, uniforms: Dictionary) -> void:
	if contenedor == null or not is_instance_valid(contenedor):
		return
	var mats_raw: Variant = contenedor.get_meta("shader_materials_articulados", [])
	if not (mats_raw is Array):
		return
	var mats: Array = mats_raw as Array
	for mat_var: Variant in mats:
		if mat_var is ShaderMaterial:
			var sm: ShaderMaterial = mat_var as ShaderMaterial
			for clave: Variant in uniforms.keys():
				sm.set_shader_parameter(str(clave), uniforms[clave])
```

#### `PlayerBase.calcular_posicion_mano_modelo_glb` (`scenes/player/PlayerBase.gd` L632–L658)

```gdscript
static func calcular_posicion_mano_modelo_glb(
	es_mano_derecha: bool,
	rot_brazo: Vector3,
	torso_twist: float,
	torso_pitch: float,
	tamano_modelo: Vector3 = Vector3(1.74, 1.78, 0.52),
	offset_hacia_antebrazo: float = 0.0
) -> Vector3:
	var sz: Vector3 = Vector3(
		maxf(0.5, tamano_modelo.x),
		maxf(0.5, tamano_modelo.y),
		maxf(0.2, tamano_modelo.z)
	)
	var signo_glb: float = -1.0 if es_mano_derecha else 1.0
	var pivote_hombro_glb: Vector3 = Vector3(signo_glb * sz.x * 0.20, sz.y * 0.64, 0.0)
	var alc_x: float = lerpf(0.440, 0.375, clampf(offset_hacia_antebrazo, 0.0, 1.0))
	var alc_y: float = lerpf(0.511, 0.560, clampf(offset_hacia_antebrazo, 0.0, 1.0))
	var mano_a_glb: Vector3 = Vector3(signo_glb * sz.x * alc_x, sz.y * alc_y, 0.03)
	var m_brazo: Basis = _rot_y_shader(rot_brazo.y) * _rot_x_shader(rot_brazo.x) * _rot_z_shader(rot_brazo.z)
	var pos_glb: Vector3 = pivote_hombro_glb + m_brazo * (mano_a_glb - pivote_hombro_glb)

	var pivote_cintura_glb: Vector3 = Vector3(0.0, sz.y * 0.42, 0.0)
	var peso_torso_brazo: float = 0.96
	var m_torso: Basis = _rot_y_shader(torso_twist * peso_torso_brazo) * _rot_x_shader(torso_pitch * peso_torso_brazo)
	pos_glb = pivote_cintura_glb + m_torso * (pos_glb - pivote_cintura_glb)

	return Vector3(-pos_glb.x, pos_glb.y, -pos_glb.z)
```

#### `PlayerBase._actualizar_animacion_corporal_y_manos_3p` (`scenes/player/PlayerBase.gd` L710–L944)

```gdscript
func _actualizar_animacion_corporal_y_manos_3p(delta: float) -> void:
	var en_estado_slide: bool = (estado_movimiento == EstadoMovimiento.DESLIZAMIENTO) or _en_postura_slide_visual
	var objetivo_slide: float = 1.0 if en_estado_slide else 0.0
	if delta > 0.0:
		_peso_deslizamiento_3p = move_toward(_peso_deslizamiento_3p, objetivo_slide, delta * 14.0)
	else:
		_peso_deslizamiento_3p = objetivo_slide

	if camara_1p != null:
		var factor_cam_slide: float = clampf(delta * 12.0, 0.0, 1.0) if delta > 0.0 else 1.0
		camara_1p.rotation.z = lerpf(camara_1p.rotation.z, deg_to_rad(-4.5) * _peso_deslizamiento_3p, factor_cam_slide)

	if _particulas_deslizamiento_3d != null and is_instance_valid(_particulas_deslizamiento_3d):
		_particulas_deslizamiento_3d.emitting = (en_estado_slide and is_on_floor())

	if _modelo_clase_3d == null or not is_instance_valid(_modelo_clase_3d):
		return

	if delta > 0.0:
		_fase_respiracion_3p = fmod(_fase_respiracion_3p + delta * 2.4, TAU)
		if _tiempo_anim_arma_restante > 0.0:
			_tiempo_anim_arma_restante = maxf(0.0, _tiempo_anim_arma_restante - delta)
			if _tiempo_anim_arma_restante <= 0.0:
				_tipo_anim_arma_activa = ""

	var vel_horiz: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var rapidez_horiz: float = vel_horiz.length()
	var en_suelo_o_reposo: bool = is_on_floor() or absf(velocity.y) <= 0.15
	var ratio_vel: float = clampf(rapidez_horiz / maxf(1.0, velocidad_movimiento_base), 0.0, 1.35)
	var objetivo_locomocion: float = ratio_vel if (en_suelo_o_reposo and not en_estado_slide) else 0.0

	if delta <= 0.0:
		_peso_locomocion_3p = objetivo_locomocion
	else:
		_peso_locomocion_3p = lerpf(_peso_locomocion_3p, objetivo_locomocion, minf(1.0, delta * 14.0))

	if delta > 0.0 and en_suelo_o_reposo and not en_estado_slide and rapidez_horiz > 0.2:
		_fase_ciclo_paso_3p = fmod(_fase_ciclo_paso_3p + delta * (4.8 + rapidez_horiz * 1.15), TAU)
	elif (en_suelo_o_reposo and rapidez_horiz <= 0.2 and _peso_locomocion_3p < 0.02) or _peso_deslizamiento_3p > 0.5:
		_fase_ciclo_paso_3p = 0.0

	var peso_caminar_efectivo: float = clampf(_peso_locomocion_3p, 0.0, 1.35) * (1.0 - _peso_deslizamiento_3p)
	var air_amount: float = 0.0 if (en_suelo_o_reposo or en_estado_slide) else clampf(absf(velocity.y) * 0.12 + 0.35, 0.0, 1.0)

	# Postura anatómica base (brazos relajados desde pose A hacia postura de combate)
	var rot_der: Vector3 = Vector3(0.56, -0.25, -0.72)
	var rot_izq: Vector3 = Vector3(0.46, 0.28, 0.72)
	var torso_twist: float = 0.0
	var torso_pitch: float = -0.10 * minf(1.0, peso_caminar_efectivo)

	var resp: float = sin(_fase_respiracion_3p) * 0.03
	rot_der.z -= resp * 0.5
	rot_izq.z += resp * 0.5

	var swing_caminar: float = sin(_fase_ciclo_paso_3p) * 0.42 * minf(1.0, peso_caminar_efectivo)
	rot_der.x += swing_caminar
	rot_izq.x -= swing_caminar

	if not en_suelo_o_reposo and _peso_deslizamiento_3p < 0.2:
		rot_der.z -= 0.18 * air_amount
		rot_izq.z += 0.18 * air_amount
		rot_der.x += 0.20 * air_amount
		rot_izq.x += 0.20 * air_amount

	if _peso_deslizamiento_3p > 0.001:
		rot_der += Vector3(-0.36, -0.10, -0.18) * _peso_deslizamiento_3p
		rot_izq += Vector3(-0.18, 0.08, 0.16) * _peso_deslizamiento_3p
		torso_pitch = lerpf(torso_pitch, -0.38, _peso_deslizamiento_3p)

	var defendiendo: bool = esta_bloqueando or ventana_parry_activa
	var objetivo_bloq: float = 1.0 if defendiendo else 0.0
	if delta <= 0.0:
		_peso_bloqueo_3p = objetivo_bloq
	else:
		_peso_bloqueo_3p = lerpf(_peso_bloqueo_3p, objetivo_bloq, minf(1.0, delta * 18.0))

	if _peso_bloqueo_3p > 0.001:
		var rot_izq_def: Vector3 = Vector3(1.32, 0.42, 0.52) if ventana_parry_activa else Vector3(1.15, 0.55, 0.58)
		rot_izq = rot_izq.lerp(rot_izq_def, _peso_bloqueo_3p)
		rot_der = rot_der.lerp(Vector3(0.92, -0.34, -0.66), _peso_bloqueo_3p * 0.85)
		torso_twist += 0.18 * _peso_bloqueo_3p

	var id_activa: String = arma_activa.id if arma_activa != null else ""
	var es_dos_manos: bool = id_activa in ["claymore", "martillo_dos_manos"]
	if es_dos_manos and _peso_bloqueo_3p < 0.25:
		rot_izq = rot_izq.lerp(Vector3(0.68, 0.46, 0.62), 0.7)

	if cargando_golpe_pesado_melee or cargando_golpe_melee:
		var prog_carga: float = obtener_progreso_carga_melee()
		var factor_c: float = 0.35 + 0.65 * prog_carga
		rot_der = rot_der.lerp(Vector3(1.45, 0.48, -0.95), factor_c)
		if es_dos_manos:
			rot_izq = rot_izq.lerp(Vector3(1.22, -0.35, 0.82), factor_c)
		torso_twist += 0.32 * factor_c
		torso_pitch += 0.14 * factor_c

	if get("tensando_arco") == true:
		rot_izq = Vector3(1.38, -0.15, 0.78)
		rot_der = Vector3(1.48, -0.68, -0.45)
		torso_twist += 0.25

	if get("canalizando_piroquinesis") == true:
		var pulso_fuego: float = sin(Time.get_ticks_msec() * 0.025) * 0.08
		rot_der = Vector3(1.32 + pulso_fuego, -0.18, -0.62)
		rot_izq = Vector3(1.28 - pulso_fuego, 0.18, 0.62)
		torso_pitch -= 0.08

	if _tiempo_anim_arma_restante > 0.0 and not _tipo_anim_arma_activa.is_empty():
		var dur: float = maxf(0.01, _duracion_anim_arma_actual)
		var p_norm: float = 1.0 - clampf(_tiempo_anim_arma_restante / dur, 0.0, 1.0)
		var onda_atq: float = sin((0.14 + 0.86 * p_norm) * PI)
		match _tipo_anim_arma_activa:
			"melee_swing", "swing":
				if _mano_alternada_dual:
					rot_izq += Vector3(1.02 * onda_atq, -0.68 * onda_atq, -0.28 * onda_atq)
					torso_twist += 0.36 * onda_atq
				else:
					rot_der += Vector3(1.05 * onda_atq, -0.72 * onda_atq, 0.30 * onda_atq)
					torso_twist -= 0.38 * onda_atq
					if es_dos_manos:
						rot_izq += Vector3(0.65 * onda_atq, -0.45 * onda_atq, -0.25 * onda_atq)
				torso_pitch -= 0.14 * onda_atq
			"melee_heavy":
				rot_der += Vector3(1.48 * onda_atq, -0.48 * onda_atq, 0.38 * onda_atq)
				if es_dos_manos:
					rot_izq += Vector3(1.15 * onda_atq, -0.55 * onda_atq, -0.22 * onda_atq)
				torso_pitch -= 0.22 * onda_atq
				torso_twist -= 0.30 * onda_atq
			"melee_thrust", "thrust":
				rot_der += Vector3(1.10 * onda_atq, -0.12 * onda_atq, 0.35 * onda_atq)
				torso_twist -= 0.26 * onda_atq
				torso_pitch -= 0.18 * onda_atq
			"cast":
				rot_der += Vector3(1.25 * onda_atq, 0.15 * onda_atq, 0.45 * onda_atq)
				rot_izq += Vector3(0.48 * onda_atq, -0.12 * onda_atq, -0.18 * onda_atq)
				torso_pitch += 0.08 * onda_atq
			"throw", "ranged_shoot":
				rot_der += Vector3(1.30 * onda_atq, -0.28 * onda_atq, 0.22 * onda_atq)
				torso_twist -= 0.28 * onda_atq
				torso_pitch -= 0.12 * onda_atq
			"bow_draw":
				rot_izq = Vector3(1.38, -0.15, 0.78)
				rot_der = Vector3(1.48, -0.68, -0.45)
				torso_twist += 0.22
			"parry":
				rot_izq = Vector3(1.32, 0.42, 0.52)
				torso_twist += 0.24 * onda_atq
			"block":
				rot_izq = Vector3(1.15, 0.55, 0.58)

	_ultima_rot_brazo_der_3p = rot_der
	_ultima_rot_brazo_izq_3p = rot_izq

	var yaw_deslizamiento_local: float = 0.0
	if _peso_deslizamiento_3p > 0.001 and direccion_deslizamiento.length_squared() > 0.001:
		var dir_local_slide: Vector3 = global_transform.basis.inverse() * direccion_deslizamiento
		yaw_deslizamiento_local = clampf(atan2(-dir_local_slide.x, -dir_local_slide.z), deg_to_rad(-40.0), deg_to_rad(40.0))

	var bob_y_paso: float = absf(cos(_fase_ciclo_paso_3p)) * 0.035 * minf(1.0, peso_caminar_efectivo) if peso_caminar_efectivo > 0.01 else 0.0
	var pos_normal_modelo: Vector3 = Vector3(0.0, bob_y_paso, 0.0)
	var pos_slide_modelo: Vector3 = OFFSET_POS_MODELO_DESLIZAMIENTO.rotated(Vector3.UP, yaw_deslizamiento_local)
	_modelo_clase_3d.scale = Vector3.ONE
	_modelo_clase_3d.position = pos_normal_modelo.lerp(pos_slide_modelo, _peso_deslizamiento_3p)
	_modelo_clase_3d.rotation = Vector3(
		lerpf(-0.08 * minf(1.0, peso_caminar_efectivo), PITCH_MODELO_DESLIZAMIENTO_RAD, _peso_deslizamiento_3p),
		lerpf(0.0, yaw_deslizamiento_local, _peso_deslizamiento_3p),
		lerpf(0.0, ROLL_MODELO_DESLIZAMIENTO_RAD, _peso_deslizamiento_3p)
	)

	PlayerBase.aplicar_pose_modelo_glb(_modelo_clase_3d, {
		"walk_phase": _fase_ciclo_paso_3p,
		"walk_amount": peso_caminar_efectivo,
		"air_amount": air_amount,
		"slide_amount": _peso_deslizamiento_3p,
		"breathe_phase": _fase_respiracion_3p,
		"torso_twist": torso_twist,
		"torso_pitch": torso_pitch,
		"right_arm_rot": rot_der,
		"left_arm_rot": rot_izq,
	})

	var tamano_var: Variant = _modelo_clase_3d.get_meta("aabb_normalizado_size", Vector3(1.74, 1.78, 0.52))
	var tamano_glb: Vector3 = tamano_var if tamano_var is Vector3 else Vector3(1.74, 1.78, 0.52)
	var xform_modelo: Transform3D = _modelo_clase_3d.transform
	var basis_modelo: Basis = xform_modelo.basis.orthonormalized()

	if anclaje_arma_3p != null and is_instance_valid(anclaje_arma_3p):
		var offset_antebrazo_der: float = 0.28 if id_activa == "manos_agarre" else 0.0
		var pos_mano_der: Vector3 = PlayerBase.calcular_posicion_mano_modelo_glb(
			true,
			rot_der,
			torso_twist,
			torso_pitch,
			tamano_glb,
			offset_antebrazo_der
		)
		anclaje_arma_3p.position = xform_modelo * pos_mano_der
		var rot_base_der: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(id_activa)
		var delta_hombro_der_deg: float = rad_to_deg(rot_der.x - 0.56) * 0.45
		var comp_pitch_slide_deg: float = -rad_to_deg(PITCH_MODELO_DESLIZAMIENTO_RAD) * 0.65 * _peso_deslizamiento_3p
		var giro_cintura_deg: float = rad_to_deg(torso_twist) * 0.75
		var rot_local_der_rad: Vector3 = Vector3(
			deg_to_rad(clampf(rot_base_der.x - delta_hombro_der_deg + comp_pitch_slide_deg, -112.0, -8.0 if id_activa == "ballesta" else -38.0)),
			deg_to_rad(rot_base_der.y + giro_cintura_deg + rad_to_deg(rot_der.y + 0.25) * 0.45),
			deg_to_rad(rot_base_der.z + rad_to_deg(rot_der.z + 0.72) * 0.35)
		)
		anclaje_arma_3p.rotation = (basis_modelo * Basis.from_euler(rot_local_der_rad)).get_euler()

	if anclaje_mano_izq_3p != null and is_instance_valid(anclaje_mano_izq_3p):
		var es_arma_dual_izq: bool = id_activa in ["dos_hachas", "manos_agarre"]
		var offset_antebrazo_izq: float = 0.0 if id_activa == "dos_hachas" else (0.28 if id_activa == "manos_agarre" else 0.48)
		var pos_mano_izq: Vector3 = PlayerBase.calcular_posicion_mano_modelo_glb(
			false,
			rot_izq,
			torso_twist,
			torso_pitch,
			tamano_glb,
			offset_antebrazo_izq
		)
		anclaje_mano_izq_3p.position = xform_modelo * pos_mano_izq
		var rot_local_izq_rad: Vector3 = Vector3.ZERO
		if es_arma_dual_izq:
			var rot_base_izq: Vector3 = PlayerBase._obtener_rot_base_arma_3p_deg(id_activa)
			var comp_izq_slide_deg: float = -rad_to_deg(PITCH_MODELO_DESLIZAMIENTO_RAD) * 0.65 * _peso_deslizamiento_3p
			rot_local_izq_rad = Vector3(
				deg_to_rad(clampf(rot_base_izq.x - rad_to_deg(rot_izq.x - 0.46) * 0.45 + comp_izq_slide_deg, -112.0, -38.0)),
				deg_to_rad(-rot_base_izq.y + rad_to_deg(torso_twist) * 0.75),
				deg_to_rad(-rot_base_izq.z)
			)
		else:
			var rot_escudo_reposo: Vector3 = Vector3(-8.0, 52.0, -8.0)
			var rot_escudo_def: Vector3 = Vector3(-4.0, 10.0, -4.0)
			var rot_escudo_deg: Vector3 = rot_escudo_reposo.lerp(rot_escudo_def, _peso_bloqueo_3p)
			rot_local_izq_rad = Vector3(deg_to_rad(rot_escudo_deg.x), deg_to_rad(rot_escudo_deg.y), deg_to_rad(rot_escudo_deg.z))
		anclaje_mano_izq_3p.rotation = (basis_modelo * Basis.from_euler(rot_local_izq_rad)).get_euler()
```

#### `PlayerBase._ajustar_postura_colision` (`scenes/player/PlayerBase.gd` L1586–L1609)

```gdscript
func _ajustar_postura_colision(en_slide: bool) -> void:
	if colision_pie != null:
		var forma: Shape3D = colision_pie.shape
		if forma is CapsuleShape3D:
			var capsula: CapsuleShape3D = forma
			capsula.height = ALTURA_CAPSULA_SLIDE if en_slide else ALTURA_CAPSULA_PIE
		colision_pie.position.y = POS_Y_CAPSULA_SLIDE if en_slide else POS_Y_CAPSULA_PIE

	if pivote_cabeza != null:
		pivote_cabeza.position.y = ALTURA_CABEZA_SLIDE if en_slide else ALTURA_CABEZA_PIE

	_en_postura_slide_visual = en_slide
	_peso_deslizamiento_3p = 1.0 if en_slide else 0.0
	if _modelo_clase_3d != null and is_instance_valid(_modelo_clase_3d):
		_modelo_clase_3d.scale = Vector3.ONE

	if malla_cuerpo != null:
		malla_cuerpo.scale.y = 0.5 if en_slide else 1.0
		malla_cuerpo.position.y = POS_Y_CAPSULA_SLIDE if en_slide else POS_Y_CAPSULA_PIE

	if _particulas_deslizamiento_3d != null and is_instance_valid(_particulas_deslizamiento_3d):
		_particulas_deslizamiento_3d.emitting = en_slide and is_on_floor()

	_actualizar_animacion_corporal_y_manos_3p(0.0)
```

#### `PlayerBase._actualizar_modelos_armas_3d` (`scenes/player/PlayerBase.gd` L2718–L2830)

```gdscript
func _actualizar_modelos_armas_3d() -> void:
	# 1. Limpieza de todos los anclajes
	if anclaje_arma_1p != null:
		for c: Node in anclaje_arma_1p.get_children():
			c.queue_free()
	if anclaje_mano_izq_1p != null:
		for c: Node in anclaje_mano_izq_1p.get_children():
			c.queue_free()
	if anclaje_arma_3p != null:
		for c: Node in anclaje_arma_3p.get_children():
			c.queue_free()
	if anclaje_mano_izq_3p != null:
		for c: Node in anclaje_mano_izq_3p.get_children():
			c.queue_free()

	# 2. Anclaje de reserva en espalda 3P: siempre vacío y oculto
	if anclaje_reserva_3p != null:
		for c: Node in anclaje_reserva_3p.get_children():
			c.queue_free()
		anclaje_reserva_3p.visible = false
	if anclaje_secundaria_3p != null and anclaje_secundaria_3p != anclaje_reserva_3p:
		for c: Node in anclaje_secundaria_3p.get_children():
			c.queue_free()
		anclaje_secundaria_3p.visible = false

	if arma_activa == null:
		if anclaje_arma_1p != null: anclaje_arma_1p.visible = false
		if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
		if anclaje_arma_3p != null: anclaje_arma_3p.visible = false
		if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false
		return

	if anclaje_arma_1p != null:
		anclaje_arma_1p.visible = es_primera_persona
	if anclaje_arma_3p != null:
		anclaje_arma_3p.visible = not es_primera_persona

	var id_activa: String = arma_activa.id

	if clase_actual == "Caballero":
		var es_arma_con_escudo: bool = arma_activa.usa_escudo or id_activa in ["espada_escudo_inicial", "escudo_magico", "escudo_madera", "espada_esgrima"]
		if id_activa == "claymore" or bool(arma_activa.parametros_especiales.get("deshabilita_escudo", false)):
			es_arma_con_escudo = false

		# Mano derecha: únicamente la espada / arma
		if anclaje_arma_1p != null:
			anclaje_arma_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_arma_3p != null:
			anclaje_arma_3p.add_child(_crear_malla_arma_procedural(arma_activa))

		if es_arma_con_escudo:
			var escudo: WeaponData = _obtener_escudo_para_mano_izquierda()
			if escudo != null:
				if anclaje_mano_izq_1p != null:
					anclaje_mano_izq_1p.visible = es_primera_persona
					anclaje_mano_izq_1p.add_child(_crear_malla_escudo_procedural(escudo))
				if anclaje_mano_izq_3p != null:
					anclaje_mano_izq_3p.visible = not es_primera_persona
					anclaje_mano_izq_3p.add_child(_crear_malla_escudo_procedural(escudo))
			else:
				if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
				if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false
		else:
			if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
			if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false

	elif clase_actual == "Barbaro":
		if anclaje_arma_1p != null:
			anclaje_arma_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_arma_3p != null:
			anclaje_arma_3p.scale = Vector3.ONE * 0.64 if id_activa == "manos_agarre" else Vector3.ONE * 0.74
			anclaje_arma_3p.add_child(_crear_malla_arma_procedural(arma_activa))

		if id_activa == "dos_hachas":
			if anclaje_mano_izq_1p != null:
				anclaje_mano_izq_1p.position = Vector3(-0.38, -0.34, -0.44)
				anclaje_mano_izq_1p.rotation_degrees = Vector3(10.0, 18.0, 0.0)
				anclaje_mano_izq_1p.scale = Vector3.ONE * 0.38
				anclaje_mano_izq_1p.visible = es_primera_persona
				anclaje_mano_izq_1p.add_child(_crear_malla_arma_procedural("dos_hachas_izq", "Hacha Izquierda"))
			if anclaje_mano_izq_3p != null:
				anclaje_mano_izq_3p.position = Vector3(-0.44, 0.78, -0.29)
				anclaje_mano_izq_3p.rotation_degrees = Vector3(-68.0, 8.0, -6.0)
				anclaje_mano_izq_3p.scale = Vector3.ONE * 0.72
				anclaje_mano_izq_3p.visible = not es_primera_persona
				anclaje_mano_izq_3p.add_child(_crear_malla_arma_procedural("dos_hachas_izq", "Hacha Izquierda"))
		elif id_activa == "manos_agarre":
			if anclaje_mano_izq_1p != null:
				anclaje_mano_izq_1p.position = Vector3(-0.38, -0.32, -0.44)
				anclaje_mano_izq_1p.rotation_degrees = Vector3(-12.0, 20.0, -8.0)
				anclaje_mano_izq_1p.scale = Vector3.ONE * 0.36
				anclaje_mano_izq_1p.visible = es_primera_persona
				anclaje_mano_izq_1p.add_child(_crear_malla_arma_procedural("manos_agarre_izq", "Guantelete Izquierdo"))
			if anclaje_mano_izq_3p != null:
				anclaje_mano_izq_3p.position = Vector3(-0.42, 0.80, -0.26)
				anclaje_mano_izq_3p.rotation_degrees = Vector3(-68.0, 4.0, -4.0)
				anclaje_mano_izq_3p.scale = Vector3.ONE * 0.64
				anclaje_mano_izq_3p.visible = not es_primera_persona
				anclaje_mano_izq_3p.add_child(_crear_malla_arma_procedural("manos_agarre_izq", "Guantelete Izquierdo"))
		else:
			if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
			if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false
	else:
		# Hechicero u otros
		if anclaje_arma_1p != null:
			anclaje_arma_1p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_arma_3p != null:
			anclaje_arma_3p.scale = Vector3.ONE * 0.74
			anclaje_arma_3p.add_child(_crear_malla_arma_procedural(arma_activa))
		if anclaje_mano_izq_1p != null: anclaje_mano_izq_1p.visible = false
		if anclaje_mano_izq_3p != null: anclaje_mano_izq_3p.visible = false

	_actualizar_animacion_corporal_y_manos_3p(0.0)
```

### `scenes/player/PlayerBase.gd` (Controlador base del jugador)

- **Declaración:** `class_name PlayerBase` · `extends CharacterBody3D` (`3797` líneas totales)

**Enums:**
```gdscript
enum EstadoMovimiento {
	NORMAL,
	CORRIENDO,
	DASH,
	DESLIZAMIENTO,
}
```

**Constantes:**
```gdscript
const RUTA_PROYECTIL_ARMA: String = "res://scenes/weapons/WeaponProjectile.tscn"
const ESCENAS_POR_CLASE: Dictionary = {
	"Caballero": "res://scenes/player/KnightPlayer.tscn",
	"Barbaro": "res://scenes/player/BarbarianPlayer.tscn",
	"Hechicero": "res://scenes/player/SorcererPlayer.tscn",
}
const RUTAS_MODELOS_GLB_CLASE: Dictionary = {
	"Caballero": [
		"res://assets/models/caballero.glb",
		"res://assets/models/caballero_shaded.glb",
	],
	"Barbaro": [
		"res://assets/models/barbaro.glb",
		"res://assets/models/barbaro_shaded.glb",
	],
	"Hechicero": [
		"res://assets/models/mago.glb",
		"res://assets/models/mago_shaded.glb",
	],
}
const ALTURA_OBJETIVO_MODELO_CLASE: float = 1.78
const FOV_PRIMERA_PERSONA: float = 90.0
const FOV_TERCERA_PERSONA: float = 75.0
const LIMITE_PITCH_RAD: float = deg_to_rad(80.0)
const VELOCIDAD_SALTO: float = 6.5
const ACELERACION_SUELO: float = 18.0
const ACELERACION_AIRE: float = 8.0
const FRICCION_SUELO: float = 20.0
const UMBRAL_PULSACION_CORTA: float = 0.20
const DISTANCIA_DASH: float = 4.0
const DURACION_DASH: float = 0.15
const VELOCIDAD_DASH: float = DISTANCIA_DASH / DURACION_DASH
const TIEMPO_RECARGA_DASH: float = 2.5
const MULTIPLICADOR_SALTO_DESLIZAMIENTO: float = 1.38
const MULTIPLICADOR_IMPULSO_HORIZONTAL_SLIDE_JUMP: float = 1.85
const FOV_BOOST_DASH: float = 10.0
const ROLL_CAMARA_DASH_RAD: float = deg_to_rad(4.8)
const MULTIPLICADOR_SPRINT: float = 1.40
const COSTO_ENERGIA_SPRINT_SEG: float = 8.0
const DURACION_DESLIZAMIENTO: float = 0.80
const MULTIPLICADOR_VEL_DESLIZAMIENTO: float = 2.15
const ALTURA_CAPSULA_PIE: float = 1.8
const POS_Y_CAPSULA_PIE: float = 0.9
const ALTURA_CAPSULA_SLIDE: float = 0.9
const POS_Y_CAPSULA_SLIDE: float = 0.45
const ALTURA_CABEZA_PIE: float = 1.6
const ALTURA_CABEZA_SLIDE: float = 0.8
const PITCH_MODELO_DESLIZAMIENTO_RAD: float = deg_to_rad(52.0)
const ROLL_MODELO_DESLIZAMIENTO_RAD: float = deg_to_rad(-8.0)
const OFFSET_POS_MODELO_DESLIZAMIENTO: Vector3 = Vector3(0.0, 0.08, -0.52)
const DURACION_VENTANA_PARRY: float = 0.20
const ENERGIA_GANADA_PARRY_EXITOSO: float = 30.0
const PENALIZACION_ENERGIA_PARRY_FALLIDO: float = 20.0
const COSTO_ENERGIA_BLOQUEO_SEG: float = 10.0
const COSTO_ENERGIA_IMPACTO_BLOQUEO: float = 12.0
const MITIGACION_GUARDIA_SIN_ESCUDO: float = 0.50
const MULTIPLICADOR_COSTO_BERSERKER: float = 1.25
const MULTIPLICADOR_DANO_BERSERKER: float = 1.50
const BONUS_DEFENSA_BERSERKER: float = 0.30
const DELAY_REGEN_ENERGIA: float = 1.0
const TASA_REGEN_ENERGIA_SEG: float = 18.0
const MANA_POR_GOLPE_BASICO: float = 4.0
const RABIA_POR_BAJA_ENEMIGA: float = 10.0
const COOLDOWN_CAMBIO_ARMA: float = 0.30
const DURACION_INVULNERABILIDAD_REVIVIR: float = 3.0
const UMBRAL_INICIO_CARGA_MELEE_S: float = 0.12
const TIEMPO_MAX_CARGA_MELEE_S: float = 0.85
const COOLDOWN_POST_TAJO_CARGADO_S: float = 0.08
const COSTO_ENERGIA_CARGA_MELEE_SEG: float = 16.0
const MULTIPLICADOR_MAX_GOLPE_CARGADO: float = 2.25
const RADIO_BASE_TAJO_CARGADO_M: float = 4.2
const RADIO_MAX_TAJO_CARGADO_M: float = 5.6
const EMPUJE_TAJO_CARGADO: float = 9.5
const DELAY_REGEN_SALUD_TRAS_DANO: float = 4.0
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
static var _cache_escenas_glb_clase: Dictionary = {}
static var _shader_articulacion_glb: Shader = null
@export var sensibilidad_raton: float = 0.0022
@export var multiplicador_gravedad: float = 1.0
@onready var colision_pie: CollisionShape3D = $StandingCollision
@onready var raiz_visual: Node3D = $VisualRoot
@onready var malla_cuerpo: MeshInstance3D = $VisualRoot/BodyMesh
@onready var vfx_escudo_parry: Node3D = $VisualRoot/ParryShieldVFX
@onready var pivote_cabeza: Node3D = $HeadPivot
@onready var camara_1p: Camera3D = $HeadPivot/FirstPersonCamera
@onready var rayo_interaccion: RayCast3D = $HeadPivot/InteractionRay
@onready var anclaje_arma_1p: Node3D = $HeadPivot/WeaponAttachment1P
@onready var hitbox_melee: Area3D = $HeadPivot/MeleeHitbox
@onready var brazo_camara_3p: SpringArm3D = $HeadPivot/SpringArm3D
@onready var camara_3p: Camera3D = $HeadPivot/SpringArm3D/ThirdPersonCamera
var anclaje_mano_izq_1p: Node3D = null
var anclaje_arma_3p: Node3D = null
var anclaje_mano_izq_3p: Node3D = null
var anclaje_reserva_3p: Node3D = null
var anclaje_secundaria_3p: Node3D = null
var _tween_anim_arma: Tween = null
var _modelo_clase_3d: Node3D = null
var _clase_modelo_3d_cargada: String = ""
var _fase_ciclo_paso_3p: float = 0.0
var _fase_respiracion_3p: float = 0.0
var _peso_locomocion_3p: float = 0.0
var _peso_bloqueo_3p: float = 0.0
var _peso_deslizamiento_3p: float = 0.0
var _en_postura_slide_visual: bool = false
var _particulas_deslizamiento_3d: CPUParticles3D = null
var _tipo_anim_arma_activa: String = ""
var _tiempo_anim_arma_restante: float = 0.0
var _duracion_anim_arma_actual: float = 0.22
var _mano_alternada_dual: bool = false
var _ultima_rot_brazo_der_3p: Vector3 = Vector3(0.54, -0.24, -0.72)
var _ultima_rot_brazo_izq_3p: Vector3 = Vector3(0.46, 0.28, 0.72)
var procesador_elemental: ElementalProcessor = null
var lanzador_hechizos: SpellCaster = null
var _escena_proyectil_cache: PackedScene = null
var es_primera_persona: bool = true
var _pitch_actual: float = 0.0
var estado_movimiento: EstadoMovimiento = EstadoMovimiento.NORMAL
var cargas_dash_max: int = 2
var cargas_dash_actuales: int = 2
var saltos_aire_max: int = 0
var saltos_aire_restantes: int = 0
var temporizador_recarga_dash: float = 0.0
var tiempo_restante_dash: float = 0.0
var direccion_dash: Vector3 = Vector3.FORWARD
var es_invulnerable_dash: bool = false
var tiempo_shift_presionado: float = 0.0
var shift_mantenido: bool = false
var tiempo_restante_deslizamiento: float = 0.0
var direccion_deslizamiento: Vector3 = Vector3.FORWARD
var _velocidad_aerea_slide_jump: float = 0.0
var _direccion_aerea_slide_jump: Vector3 = Vector3.ZERO
var _offset_fov_dash: float = 0.0
var _roll_camara_actual: float = 0.0
var _intervalo_fantasma_dash: float = 0.0
var clase_actual: String = "Caballero"
var salud_max: float = 100.0
var salud_actual: float = 100.0
var energia_max: float = 100.0
var energia_actual: float = 100.0
var tipo_recurso_especial: String = "Mana"
var recurso_especial_max: float = 100.0
var recurso_especial_actual: float = 100.0
var regen_mana_por_seg: float = 5.0
var velocidad_movimiento_base: float = 5.0
var defensa_base_clase: float = 0.25
var descuento_mana_hechizos: float = 0.0
var cargas_dash_base_clase: int = 2
var regen_salud_por_seg: float = 1.5
var temporizador_espera_regen_salud: float = 0.0
var temporizador_espera_regen_energia: float = 0.0
var tiempo_invulnerabilidad_revivir: float = 0.0
var esta_muerto: bool = false
var _mano_ataque_alternada: bool = false
var modo_berserker_activo: bool = false
var tiempo_restante_berserker: float = 0.0
var duracion_total_berserker_actual: float = 10.0
var tiempo_buff_velocidad_interminable: float = 0.0
var tiempo_buff_boost_dano: float = 0.0
var tiempo_buff_invisibilidad: float = 0.0
var tiempo_quemadura_jefe: float = 0.0
var dps_quemadura_jefe: float = 0.0
var _acum_tick_quemadura_jefe: float = 0.0
var tiempo_escarcha_jefe: float = 0.0
var factor_lentitud_escarcha: float = 0.0
var usando_arma_principal: bool = true
var arma_activa: WeaponData = null
var arma_secundaria_reserva: WeaponData = null
var cooldown_ataque_restante: float = 0.0
var cooldown_cambio_arma: float = 0.0
var _emitiendo_arma_cambiada_local: bool = false
var tiempo_clic_derecho: float = 0.0
var clic_derecho_mantenido: bool = false
var ventana_parry_activa: bool = false
var tiempo_restante_ventana_parry: float = 0.0
var parry_conectado_en_ventana: bool = false
var esta_bloqueando: bool = false
var tiempo_bloqueo_inhabilitado: float = 0.0
var cargando_golpe_melee: bool = false
var cargando_golpe_pesado_melee: bool = false
var tiempo_carga_melee_actual: float = 0.0
var _clic_izquierdo_melee_retenido: bool = false
var _tiempo_clic_izquierdo_melee: float = 0.0
var _multiplicador_golpe_cargado_activo: float = 1.0
var indice_hechizo_seleccionado: int = 0
```

**Catálogo completo de métodos (121 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `static func instanciar_jugador_segun_clase(clase: String) -> PlayerBase:` | L234-L247 | Método de lógica interna del módulo. |
| `static func _normalizar_clave_clase_glb(nombre_clase: String) -> String:` | L248-L261 | Método de lógica interna del módulo. |
| `static func _obtener_shader_articulacion_glb() -> Shader:` | L262-L402 | Método de lógica interna del módulo. |
| `static func _crear_shader_material_articulado_glb( mat_origen: Material, aabb_ref: AABB, material_forzado: Material ) -> ShaderMaterial:` | L403-L464 | Método de lógica interna del módulo. |
| `static func _recolectar_mallas_y_aabb_glb( nodo: Node, transform_local_glb: Transform3D, estado_aabb: Dictionary, lista_mallas: Array[MeshInstance3D] ) -> void:` | L465-L491 | Método de lógica interna del módulo. |
| `static func instanciar_modelo_glb_clase( nombre_clase: String, altura_objetivo: float = ALTURA_OBJETIVO_MODELO_CLASE, material_forzado: Material = null ) -> Node3D:` | L492-L584 | [nodos(.name)="CharacterGLBModel_%s"] |
| `static func _rot_x_shader(a: float) -> Basis:` | L585-L590 | Método de lógica interna del módulo. |
| `static func _rot_y_shader(a: float) -> Basis:` | L591-L596 | Método de lógica interna del módulo. |
| `static func _rot_z_shader(a: float) -> Basis:` | L597-L602 | Método de lógica interna del módulo. |
| `static func aplicar_pose_modelo_glb(contenedor: Node3D, uniforms: Dictionary) -> void:` | L603-L616 | Método de lógica interna del módulo. |
| `static func aplicar_pose_brazos_modelo_glb( contenedor: Node3D, rot_brazo_der: Vector3, rot_brazo_izq: Vector3, torso_twist: float = 0.0, torso_pitch: float = 0.0 ) -> void:` | L617-L631 | Método de lógica interna del módulo. |
| `static func calcular_posicion_mano_modelo_glb( es_mano_derecha: bool, rot_brazo: Vector3, torso_twist: float, torso_pitch: float, tamano_modelo: Vector3 = Vector3(1.74, 1.78, 0.52), offset_hacia_antebrazo: float = 0.0 ) -> Vector3:` | L632-L660 | Método de lógica interna del módulo. |
| `func _actualizar_modelo_personaje_clase() -> void:` | L661-L695 | Método de lógica interna del módulo. |
| `static func _obtener_rot_base_arma_3p_deg(id_arma: String) -> Vector3:` | L696-L709 | Método de lógica interna del módulo. |
| `func _actualizar_animacion_corporal_y_manos_3p(delta: float) -> void:` | L710-L946 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L947-L1086 | [nodos(.name)="WeaponAttachmentLeft1P", "WeaponAttachment3P", "WeaponAttachmentLeft3P", "WeaponAttachmentSecondary3P"] |
| `func _inicializar_componentes_armas_y_hechizos() -> void:` | L1087-L1103 | [nodos(.name)="ElementalProcessor", "SpellCaster"] |
| `func _asegurar_captura_raton_inicial() -> void:` | L1104-L1108 | Método de lógica interna del módulo. |
| `func _ningun_modal_hud_abierto() -> bool:` | L1109-L1126 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L1127-L1146 | Método de lógica interna del módulo. |
| `func _unhandled_input(event: InputEvent) -> void:` | L1147-L1165 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L1166-L1205 | Método de lógica interna del módulo. |
| `func sincronizar_estado_debug() -> void:` | L1206-L1212 | [emite=SignalBus.salud_cambiada] |
| `func _procesar_movimiento_vuelo_debug(_delta: float) -> void:` | L1213-L1232 | Método de lógica interna del módulo. |
| `func alternar_camara() -> void:` | L1233-L1237 | Método de lógica interna del módulo. |
| `func _aplicar_estado_camara(emitir_senal: bool) -> void:` | L1238-L1270 | [emite=SignalBus.camara_alternada] |
| `func obtener_camara_activa() -> Camera3D:` | L1271-L1276 | Método de lógica interna del módulo. |
| `func obtener_direccion_apuntado_camara() -> Vector3:` | L1277-L1285 | Método de lógica interna del módulo. |
| `func obtener_origen_disparo() -> Vector3:` | L1286-L1293 | Método de lógica interna del módulo. |
| `func obtener_punto_apuntado_mundo(distancia_max: float = 40.0) -> Vector3:` | L1294-L1312 | Método de lógica interna del módulo. |
| `func instanciar_proyectil( modo_proyectil: WeaponProjectile.ModoProyectil, origen: Vector3, direccion: Vector3, dano: float, arma_ref: WeaponData = null, radio_area: float = 0.0 ) -> WeaponProjectile:` | L1313-L1344 | Método de lógica interna del módulo. |
| `func esta_en_el_aire() -> bool:` | L1345-L1348 | Método de lógica interna del módulo. |
| `func es_invisible() -> bool:` | L1349-L1352 | Método de lógica interna del módulo. |
| `func cancelar_invisibilidad() -> void:` | L1353-L1357 | Método de lógica interna del módulo. |
| `func activar_buff_hechizo(tipo_buff: String, duracion: float) -> void:` | L1358-L1367 | Método de lógica interna del módulo. |
| `func aplicar_efecto_estado_jefe(tipo_efecto: String, duracion: float, potencia: float = 6.0) -> void:` | L1368-L1386 | Método de lógica interna del módulo. |
| `func obtener_velocidad_movimiento_actual() -> float:` | L1387-L1402 | Método de lógica interna del módulo. |
| `func _obtener_direccion_movimiento_mundo() -> Vector3:` | L1403-L1412 | Método de lógica interna del módulo. |
| `func _procesar_detector_shift_y_estados(delta: float, direccion_input: Vector3) -> void:` | L1413-L1472 | Método de lógica interna del módulo. |
| `func _finalizar_dash(direccion_input: Vector3) -> void:` | L1473-L1490 | Método de lógica interna del módulo. |
| `func _intentar_iniciar_dash(direccion_input: Vector3) -> void:` | L1491-L1519 | [emite=SignalBus.cargas_dash_cambiadas] |
| `func _iniciar_deslizamiento(direccion_input: Vector3) -> void:` | L1520-L1534 | Método de lógica interna del módulo. |
| `func _ejecutar_salto_grande_deslizamiento(direccion_input: Vector3) -> void:` | L1535-L1561 | Método de lógica interna del módulo. |
| `func ejecutar_salto_en_aire(direccion_input: Vector3 = Vector3.ZERO) -> bool:` | L1562-L1576 | Método de lógica interna del módulo. |
| `func _finalizar_deslizamiento() -> void:` | L1577-L1585 | Método de lógica interna del módulo. |
| `func _ajustar_postura_colision(en_slide: bool) -> void:` | L1586-L1611 | Método de lógica interna del módulo. |
| `func _procesar_movimiento_fisico(delta: float, direccion_input: Vector3) -> void:` | L1612-L1665 | Método de lógica interna del módulo. |
| `func _actualizar_efectos_camara_movimiento(delta: float) -> void:` | L1666-L1689 | Método de lógica interna del módulo. |
| `func _instanciar_vfx_impulso_suelo(pos: Vector3, color_impulso: Color) -> void:` | L1690-L1727 | [nodos(.name)="GroundImpulseVFX", "ImpulseRing"] |
| `func _instanciar_vfx_dash_impulso() -> void:` | L1728-L1795 | [nodos(.name)="DashBurstVFX", "WindRing", "DashParticles"] |
| `func _instanciar_fantasma_dash() -> void:` | L1796-L1832 | [nodos(.name)="DashAfterimageGhost"] |
| `func _aplicar_gravedad(delta: float) -> void:` | L1833-L1842 | Método de lógica interna del módulo. |
| `func _procesar_accion_secundaria(delta: float) -> void:` | L1843-L1911 | [emite=SignalBus.parry_ejecutado] |
| `func _activar_ventana_parry() -> void:` | L1912-L1925 | Método de lógica interna del módulo. |
| `func intentar_resolver_parry_contra_ataque(enemigo: Node, dano_enemigo: float, resistencia_enemigo: float) -> bool:` | L1927-L1956 | [emite=SignalBus.dano_infligido, SignalBus.parry_ejecutado] |
| `func _puede_bloquear_continuo() -> bool:` | L1957-L1966 | Método de lógica interna del módulo. |
| `func _obtener_arma_defensiva_bloqueo() -> WeaponData:` | L1967-L1970 | Método de lógica interna del módulo. |
| `func _obtener_costo_bloqueo_continuo() -> float:` | L1971-L1981 | Método de lógica interna del módulo. |
| `func obtener_multiplicador_dano_global() -> float:` | L1982-L1988 | Método de lógica interna del módulo. |
| `func obtener_dano_arma_activa() -> float:` | L1989-L1993 | Método de lógica interna del módulo. |
| `func es_arma_melee_cargable() -> bool:` | L1994-L2013 | Método de lógica interna del módulo. |
| `func obtener_progreso_carga_melee() -> float:` | L2014-L2019 | Método de lógica interna del módulo. |
| `func calcular_multiplicador_carga_melee(progreso: float = -1.0) -> float:` | L2020-L2024 | Método de lógica interna del módulo. |
| `func _actualizar_pose_arma_carga_melee(progreso: float) -> void:` | L2025-L2039 | Método de lógica interna del módulo. |
| `func _cancelar_carga_melee() -> void:` | L2040-L2051 | Método de lógica interna del módulo. |
| `func _soltar_golpe_melee_cargado() -> void:` | L2052-L2071 | Método de lógica interna del módulo. |
| `func _ejecutar_tajo_cargado_en_area(progreso: float, mult_cargado: float) -> int:` | L2072-L2137 | Método de lógica interna del módulo. |
| `func _instanciar_vfx_tajo_cargado_area(progreso: float) -> Node3D:` | L2138-L2227 | [nodos(.name)="ChargedSweepSlashVFX", "ChargedSweepSlashVFX_Prev", "SweepArc_%d", "SweepSparksParticles"] |
| `func _procesar_combate_primario(delta: float = 0.016) -> void:` | L2228-L2277 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_primario() -> void:` | L2278-L2321 | Método de lógica interna del módulo. |
| `func _obtener_velocidad_ataque_efectiva() -> float:` | L2322-L2327 | Método de lógica interna del módulo. |
| `func intentar_cambiar_arma() -> bool:` | L2328-L2366 | [emite=SignalBus.arma_cambiada] |
| `func _consumir_recurso_arma(arma: WeaponData) -> bool:` | L2367-L2395 | Método de lógica interna del módulo. |
| `func _obtener_objetivos_en_hitbox_melee() -> Array[Node]:` | L2396-L2416 | Método de lógica interna del módulo. |
| `func _aplicar_dano_a_objetivo(objetivo: Node, cantidad: float, es_critico_parry: bool) -> void:` | L2417-L2428 | Método de lógica interna del módulo. |
| `func modificar_salud(delta_salud: float) -> void:` | L2429-L2433 | [emite=SignalBus.salud_cambiada] |
| `func modificar_energia(delta_energia: float) -> void:` | L2434-L2438 | [emite=SignalBus.energia_cambiada] |
| `func modificar_recurso_especial(delta_recurso: float) -> void:` | L2439-L2443 | [emite=SignalBus.recurso_especial_cambiado] |
| `func _procesar_regeneracion_recursos(delta: float) -> void:` | L2444-L2474 | [emite=SignalBus.cargas_dash_cambiadas] |
| `func recibir_dano(cantidad: float, es_ataque_pesado: bool = false, atacante: Node = null) -> void:` | L2475-L2544 | [emite=SignalBus.escudo_inhabilitado, SignalBus.jugador_sin_salud] |
| `func revivir_con_vida_extra() -> void:` | L2545-L2554 | [emite=SignalBus.jugador_revivido, SignalBus.salud_cambiada] |
| `func _on_nivel_subido_restaurar_jugador(_nuevo_nivel: int, _puntos_disponibles: int) -> void:` | L2555-L2567 | [emite=SignalBus.energia_cambiada, SignalBus.salud_cambiada] |
| `func _procesar_interaccion_o_hechizo() -> void:` | L2568-L2587 | Método de lógica interna del módulo. |
| `func _buscar_interactuable_cercano(radio_max: float = 2.8) -> Node:` | L2588-L2622 | Método de lógica interna del módulo. |
| `func _procesar_accion_tecla_e_sin_interactuable() -> void:` | L2623-L2627 | Método de lógica interna del módulo. |
| `func _buscar_nodo_interactuable(colisionador: Object) -> Node:` | L2628-L2641 | Método de lógica interna del módulo. |
| `func _lanzar_hechizo_activo() -> void:` | L2642-L2648 | Método de lógica interna del módulo. |
| `func _cambiar_indice_hechizo(desplazamiento: int) -> void:` | L2649-L2657 | [emite=SignalBus.hechizo_seleccionado] |
| `func _verificar_atajos_numericos_hechizos(event: InputEvent) -> void:` | L2658-L2673 | [emite=SignalBus.hechizo_seleccionado] |
| `func _procesar_habilidad_clase(delta: float) -> void:` | L2675-L2678 | Método de lógica interna del módulo. |
| `func _ejecutar_accion_secundaria_clase(delta: float) -> void:` | L2680-L2683 | Método de lógica interna del módulo. |
| `func _al_matar_enemigo(stats: EnemyStats) -> void:` | L2685-L2689 | Método de lógica interna del módulo. |
| `func _al_bloquear_impacto(es_ataque_pesado: bool, atacante: Node) -> void:` | L2691-L2694 | Método de lógica interna del módulo. |
| `func _al_acertar_golpe_melee(objetivo: Node, dano_infligido: float) -> void:` | L2696-L2699 | Método de lógica interna del módulo. |
| `func _al_cambiar_arma_activa() -> void:` | L2700-L2704 | Método de lógica interna del módulo. |
| `func _actualizar_postura_escudo_1p(delta: float) -> void:` | L2705-L2717 | Método de lógica interna del módulo. |
| `func _actualizar_modelos_armas_3d() -> void:` | L2718-L2832 | Método de lógica interna del módulo. |
| `func _obtener_escudo_para_mano_izquierda() -> WeaponData:` | L2833-L2842 | Método de lógica interna del módulo. |
| `func _crear_malla_escudo_procedural(escudo: WeaponData) -> Node3D:` | L2843-L2881 | [nodos(.name)="ProcShield_"] |
| `func _crear_malla_arma_procedural(arma_o_id: Variant, nombre_arma_fallback: String = "") -> Node3D:` | L2882-L3148 | [nodos(.name)="ProcWeapon_", "WeaponElementalVFX", "FireEmbersParticles", "PoisonDripsParticles"] |
| `func _agregar_proc_caja(padre: Node3D, n: String, tam: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:` | L3149-L3160 | [nodos(.name)=n] |
| `func _agregar_proc_cilindro(padre: Node3D, n: String, r_top: float, r_bot: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> MeshInstance3D:` | L3161-L3177 | [nodos(.name)=n] |
| `func _agregar_proc_esfera(padre: Node3D, n: String, r: float, pos: Vector3, mat: Material) -> MeshInstance3D:` | L3178-L3192 | [nodos(.name)=n] |
| `func reproducir_animacion_arma(tipo_anim: String, duracion: float = 0.22) -> void:` | L3193-L3332 | Método de lógica interna del módulo. |
| `func _mostrar_slash_arc_vfx(nodo_anclaje: Node3D, tipo_anim: String) -> void:` | L3333-L3375 | [nodos(.name)="SlashArcVFX"] |
| `func obtener_alcance_efectivo_arma_actual() -> float:` | L3376-L3400 | Método de lógica interna del módulo. |
| `func _extraer_enemigo_vivo_desde_colisionador(col_obj: Variant) -> Node3D:` | L3401-L3414 | Método de lógica interna del módulo. |
| `func evaluar_objetivo_en_crosshair() -> Dictionary:` | L3415-L3501 | Método de lógica interna del módulo. |
| `func exportar_estado_exacto_jugador() -> Dictionary:` | L3502-L3530 | Método de lógica interna del módulo. |
| `func restaurar_estado_exacto_jugador(estado: Dictionary) -> void:` | L3531-L3535 | Método de lógica interna del módulo. |
| `func _aplicar_diccionario_estado_exacto(estado: Dictionary) -> void:` | L3536-L3607 | [emite=SignalBus.arma_cambiada, SignalBus.cargas_dash_cambiadas, SignalBus.energia_cambiada, SignalBus.recurso_especial_cambiado, SignalBus.salud_cambiada] |
| `func sincronizar_desde_game_manager(restaurar_recursos_al_maximo: bool = false) -> void:` | L3608-L3659 | [emite=SignalBus.arma_cambiada, SignalBus.cargas_dash_cambiadas, SignalBus.energia_cambiada, SignalBus.recurso_especial_cambiado, SignalBus.salud_cambiada] |
| `func registrar_eliminacion_enemigo(stats: EnemyStats, posicion_enemigo: Vector3 = Vector3.ZERO) -> void:` | L3660-L3667 | [emite=SignalBus.enemigo_eliminado] |
| `func _on_enemigo_eliminado_global(enemy_stats: EnemyStats, _en_aire: bool, _posicion: Vector3) -> void:` | L3668-L3673 | Método de lógica interna del módulo. |
| `func _on_arma_cambiada_externa(nueva_principal: WeaponData, nueva_secundaria: WeaponData) -> void:` | L3674-L3697 | Método de lógica interna del módulo. |
| `func _recalcular_cargas_dash_maximas() -> void:` | L3698-L3710 | [emite=SignalBus.cargas_dash_cambiadas] |
| `func recalcular_saltos_aire_maximos() -> void:` | L3711-L3719 | Método de lógica interna del módulo. |
| `func _tiene_arma_equipada_o_activa(id_buscado: String) -> bool:` | L3720-L3727 | Método de lógica interna del módulo. |
| `func _obtener_costo_energia_ajustado(costo_base: float) -> float:` | L3728-L3733 | Método de lógica interna del módulo. |
| `func _extraer_resistencia_parry_atacante(atacante: Node) -> float:` | L3734-L3750 | Método de lógica interna del módulo. |
| `func _actualizar_temporizadores_generales(delta: float) -> void:` | L3751-L3797 | [emite=SignalBus.jugador_sin_salud, SignalBus.modo_berserker_estado, SignalBus.recurso_especial_cambiado] |

### `scenes/player/KnightController.gd` (Controlador del Caballero)

- **Declaración:** `class_name KnightController` · `extends PlayerBase` (`195` líneas totales)

**Constantes:**
```gdscript
const TIEMPO_CARGA_MAX_ARCO: float = 1.2
const DANO_MIN_ARCO: float = 15.0
const DANO_MAX_ARCO: float = 45.0
const COSTO_MANA_ARCO: float = 10.0
const BLOQUEOS_REQUERIDOS_ESCUDO_MAGICO: int = 5
const BONUS_DANO_ESCUDO_MAGICO: float = 1.30
const DURACION_BUFF_ESCUDO_MAGICO: float = 6.0
const TAMANO_HITBOX_ESTANDAR: Vector3 = Vector3(1.6, 1.4, 2.2)
const TAMANO_HITBOX_CLAYMORE: Vector3 = Vector3(3.0, 1.5, 2.5)
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var bloqueos_escudo_magico: int = 0
var tiempo_buff_escudo_magico: float = 0.0
var tensando_arco: bool = false
var tiempo_carga_arco: float = 0.0
```

**Catálogo completo de métodos (13 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L24-L31 | Método de lógica interna del módulo. |
| `func obtener_multiplicador_dano_global() -> float:` | L32-L38 | Método de lógica interna del módulo. |
| `func _obtener_arma_defensiva_bloqueo() -> WeaponData:` | L39-L48 | Método de lógica interna del módulo. |
| `func _al_bloquear_impacto(es_ataque_pesado: bool, _atacante: Node) -> void:` | L49-L59 | Método de lógica interna del módulo. |
| `func _al_acertar_golpe_melee(objetivo: Node, _dano_infligido: float) -> void:` | L60-L67 | Método de lógica interna del módulo. |
| `func _al_cambiar_arma_activa() -> void:` | L68-L74 | Método de lógica interna del módulo. |
| `func _procesar_habilidad_clase(delta: float) -> void:` | L75-L97 | Método de lógica interna del módulo. |
| `func _procesar_combate_primario(delta: float = 0.016) -> void:` | L98-L107 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_primario() -> void:` | L108-L120 | Método de lógica interna del módulo. |
| `func _disparar_arco_cargado() -> void:` | L121-L150 | Método de lógica interna del módulo. |
| `func _disparar_ballesta() -> void:` | L151-L165 | Método de lógica interna del módulo. |
| `func _lanzar_bomba() -> void:` | L166-L182 | Método de lógica interna del módulo. |
| `func _actualizar_escala_hitbox_claymore() -> void:` | L183-L195 | Método de lógica interna del módulo. |

### `scenes/player/BarbarianController.gd` (Controlador del Bárbaro)

- **Declaración:** `class_name BarbarianController` · `extends PlayerBase` (`260` líneas totales)

**Constantes:**
```gdscript
const DURACION_BASE_BERSERKER: float = 10.0
const DURACION_STUN_MARTILLO: float = 1.5
const BONUS_POR_GOLPE_DOS_HACHAS: float = 0.05
const MAX_STACKS_DOS_HACHAS: int = 8
const EXPIRACION_COMBO_DOS_HACHAS: float = 2.5
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var combo_dos_hachas: int = 0
var tiempo_combo_dos_hachas: float = 0.0
var enemigo_sujetado: Node3D = null
```

**Catálogo completo de métodos (17 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L18-L24 | Método de lógica interna del módulo. |
| `func obtener_dano_arma_activa() -> float:` | L25-L32 | Método de lógica interna del módulo. |
| `func _obtener_velocidad_ataque_efectiva() -> float:` | L33-L40 | Método de lógica interna del módulo. |
| `func activar_modo_berserker() -> void:` | L41-L52 | [emite=SignalBus.modo_berserker_estado, SignalBus.recurso_especial_cambiado] |
| `func _al_matar_enemigo(_stats: EnemyStats) -> void:` | L53-L60 | Método de lógica interna del módulo. |
| `func _procesar_accion_tecla_e_sin_interactuable() -> void:` | L61-L66 | Método de lógica interna del módulo. |
| `func _al_cambiar_arma_activa() -> void:` | L67-L75 | Método de lógica interna del módulo. |
| `func _procesar_habilidad_clase(delta: float) -> void:` | L76-L89 | Método de lógica interna del módulo. |
| `func _procesar_combate_primario(delta: float = 0.016) -> void:` | L90-L100 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_primario() -> void:` | L101-L118 | Método de lógica interna del módulo. |
| `func _al_acertar_golpe_melee(objetivo: Node, _dano_infligido: float) -> void:` | L119-L135 | Método de lógica interna del módulo. |
| `func _lanzar_tomahawk(modo_proyectil: WeaponProjectile.ModoProyectil) -> void:` | L136-L150 | Método de lógica interna del módulo. |
| `func _ejecutar_agarre_o_lanzamiento() -> void:` | L151-L209 | Método de lógica interna del módulo. |
| `func _buscar_enemigo_para_agarre() -> Node3D:` | L210-L236 | Método de lógica interna del módulo. |
| `func _obtener_stats_de_enemigo(enemigo: Node) -> EnemyStats:` | L237-L247 | Método de lógica interna del módulo. |
| `func _obtener_arma_secundaria_para_explosion() -> WeaponData:` | L248-L255 | Método de lógica interna del módulo. |
| `func _soltar_enemigo_sin_lanzar() -> void:` | L256-L260 | Método de lógica interna del módulo. |

### `scenes/player/SorcererController.gd` (Controlador del Hechicero)

- **Declaración:** `class_name SorcererController` · `extends PlayerBase` (`275` líneas totales)

**Constantes:**
```gdscript
const DANO_PESADO_BASTON_VARITA: float = 55.0
const COSTO_MANA_PESADO_BASTON_VARITA: float = 20.0
const RADIO_PESADO_BASTON_VARITA: float = 3.5
const IMPACTOS_REQUERIDOS_VARITA: int = 5
const DANO_ESPECIAL_VARITA: float = 40.0
const DANO_LIBRO_MAGICO: float = 85.0
const COSTO_MANA_LIBRO_MAGICO: float = 25.0
const RADIO_LIBRO_MAGICO: float = 5.0
const PIROQUINESIS_DPS: float = 18.0
const PIROQUINESIS_MANA_POR_SEG: float = 12.0
const PIROQUINESIS_ALCANCE_M: float = 5.0
const PIROQUINESIS_COS_ANGULO: float = 0.78
const INTERVALO_TICK_PIROQUINESIS: float = 0.25
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var impactos_varita: int = 0
var canalizando_piroquinesis: bool = false
var _acumulador_tick_piro: float = 0.0
var _malla_cono_piro: MeshInstance3D = null
```

**Catálogo completo de métodos (14 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L28-L35 | Método de lógica interna del módulo. |
| `func _al_cambiar_arma_activa() -> void:` | L36-L40 | Método de lógica interna del módulo. |
| `func _procesar_combate_primario(delta: float = 0.016) -> void:` | L41-L47 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_primario() -> void:` | L48-L64 | Método de lógica interna del módulo. |
| `func _ejecutar_accion_secundaria_clase(delta: float) -> void:` | L66-L81 | Método de lógica interna del módulo. |
| `func _procesar_habilidad_clase(delta: float) -> void:` | L82-L110 | Método de lógica interna del módulo. |
| `func _disparar_magia_ligera(dano_base_hechizo: float, costo_mana: float, es_varita: bool) -> void:` | L111-L138 | Método de lógica interna del módulo. |
| `func _on_impacto_varita_confirmado(_objetivo: Node, _modo_proyectil: int) -> void:` | L139-L148 | Método de lógica interna del módulo. |
| `func _disparar_proyectil_potenciado_varita() -> void:` | L149-L165 | Método de lógica interna del módulo. |
| `func _disparar_magia_pesada_area(dano_base_area: float, costo_mana: float, radio: float) -> void:` | L166-L194 | Método de lógica interna del módulo. |
| `func _aplicar_pulso_piroquinesis(dt_tick: float) -> void:` | L195-L227 | Método de lógica interna del módulo. |
| `func _construir_efectos_piroquinesis() -> Dictionary:` | L228-L243 | Método de lógica interna del módulo. |
| `func _detener_piroquinesis() -> void:` | L244-L250 | Método de lógica interna del módulo. |
| `func _crear_vfx_cono_piroquinesis() -> void:` | L251-L275 | [nodos(.name)="PyroFlameConeVFX"] |


---

## Sección 5: Sistema de Armas, Proyectiles, Hechizos y Procesador Elemental (`res://scenes/weapons/`)

### Arquitectura elemental y nodos VFX de estado (`ElementalProcessor.gd` y `WeaponProjectile.tscn`)

- `ElementalProcessor` instancia en cada enemigo/objetivo afectado un nodo hijo llamado `_ElementalStatusTracker` (`class RastreadorElemental` dentro de `ElementalProcessor.gd`).
- Dicho rastreador adjunta al visual del objetivo la jerarquía VFX de estado:
  - `ElementalStatusVFXRoot [Node3D]`
    - `FireStatusParticles [CPUParticles3D]` (partículas de quemadura por Fuego)
    - `PoisonStatusParticles [CPUParticles3D]` (partículas de intoxicación por Veneno)
    - `BleedStackOrb_1 [MeshInstance3D]` (orbe orbital 1 de Sangrado)
    - `BleedStackOrb_2 [MeshInstance3D]` (orbe orbital 2 de Sangrado)
- Efectos transitorios en escena activa (`get_tree().current_scene`):
  - `ChainLightningArcVFX [MeshInstance3D]` (arco eléctrico encadenado de Rayo con duración breve)
  - `BleedBurstVFX [MeshInstance3D]` (estallido carmesí al detonar 3 acumulaciones de Sangrado)

### `scenes/weapons/ElementalProcessor.gd` (Procesador de estados elementales)

- **Declaración:** `class_name ElementalProcessor` · `extends Node` (`611` líneas totales)

**Constantes:**
```gdscript
const NOMBRE_RASTREADOR: String = "_ElementalStatusTracker"
const INTERVALO_TICK_DOT: float = 0.50
const VENENO_DPS_POR_CARGA: float = 4.0
const VENENO_DURACION: float = 5.0
const ELECTRICIDAD_RADIO_CADENA: float = 4.0
const ELECTRICIDAD_DANO_BASE_PCT: float = 0.30
const ELECTRICIDAD_DANO_EXTRA_POR_PAR: float = 0.10
const FUEGO_DPS_BASE: float = 8.0
const FUEGO_DURACION: float = 3.0
const FUEGO_REDUCCION_DEFENSA_POR_CARGA: float = 0.10
const SANGRADO_IMPACTOS_REQUERIDOS: int = 3
const SANGRADO_PCT_VIDA_MAX_BASE: float = 0.12
const SANGRADO_PCT_EXTRA_POR_CARGA: float = 0.04
```

**Catálogo completo de métodos (12 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `static func aplicar_efectos_arma(objetivo: Node, arma: WeaponData, dano_base_impacto: float, arbol: SceneTree, atacante: Node = null) -> void:` | L174-L179 | Método de lógica interna del módulo. |
| `static func aplicar_diccionario_elemental(objetivo: Node, efectos: Dictionary, dano_base_impacto: float, arbol: SceneTree, atacante: Node = null) -> void:` | L180-L230 | Método de lógica interna del módulo. |
| `static func propagar_explosion_elemental(posicion: Vector3, radio: float, arma: WeaponData, arbol: SceneTree, atacante: Node = null) -> void:` | L231-L253 | Método de lógica interna del módulo. |
| `static func infligir_dano_contrato(objetivo: Node, cantidad: float, tipo_ataque: String, atacante: Node = null) -> void:` | L254-L274 | [emite=SignalBus.dano_infligido] |
| `static func obtener_vida_maxima_enemigo(objetivo: Node) -> float:` | L275-L299 | Método de lógica interna del módulo. |
| `static func obtener_vida_actual_enemigo(objetivo: Node) -> float:` | L300-L313 | Método de lógica interna del módulo. |
| `static func _ejecutar_cadena_electrica(origen: Node, stacks: int, dano_impacto: float, arbol: SceneTree, atacante: Node) -> void:` | L314-L357 | Método de lógica interna del módulo. |
| `static func _instanciar_arco_electrico_vfx(arbol: SceneTree, inicio: Vector3, fin: Vector3) -> void:` | L358-L419 | [nodos(.name)="ChainLightningArcVFX"] |
| `static func _instanciar_estallido_sangrado_vfx(arbol: SceneTree, objetivo: Node) -> void:` | L420-L480 | [nodos(.name)="BleedBurstVFX"] |
| `static func _obtener_o_crear_rastreador(objetivo: Node) -> RastreadorElemental:` | L481-L492 | [nodos(.name)=NOMBRE_RASTREADOR] |
| `static func _objetivo_esta_muerto(objetivo: Node) -> bool:` | L493-L503 | Método de lógica interna del módulo. |
| `static func instanciar_efecto_explosion_3d( arbol: SceneTree, posicion: Vector3, radio: float = 3.5, tipo: String = "fuego" ) -> Node3D:` | L504-L611 | [nodos(.name)="ExplosionVFX3D", "ExplosionCoreSphere", "ExplosionShockwaveRing", "ExplosionSparksParticles"] |

#### `class RastreadorElemental extends Node`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var tiempo_veneno: float = 0.0
var cargas_veneno: int = 0
var acumulador_tick_veneno: float = 0.0
var tiempo_fuego: float = 0.0
var cargas_fuego: int = 0
var acumulador_tick_fuego: float = 0.0
var impactos_sangrado: int = 0
var ultimo_atacante: Node = null
var _raiz_vfx_estado: Node3D = null
var _particulas_fuego: CPUParticles3D = null
var _particulas_veneno: CPUParticles3D = null
var _orbe_sangrado_1: MeshInstance3D = null
var _orbe_sangrado_2: MeshInstance3D = null
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _notification(what: int) -> void:` | L42-L46 | Método de lógica interna del módulo. |
| `func _inicializar_vfx_si_es_necesario(portador: Node) -> void:` | L47-L124 | [nodos(.name)="ElementalStatusVFXRoot", "FireStatusParticles", "PoisonStatusParticles", "BleedStackOrb_1"] |
| `func _process(delta: float) -> void:` | L125-L173 | Método de lógica interna del módulo. |

### `scenes/weapons/WeaponProjectile.gd` (Proyectiles de armas y hechizos)

**Jerarquía exacta de nodos en `scenes/weapons/WeaponProjectile.tscn`:**
```text
WeaponProjectile [Area3D] (script=res://scenes/weapons/WeaponProjectile.gd; monitoring=true, monitorable=false)
├── CollisionShape3D [CollisionShape3D]
├── MeshInstance3D [MeshInstance3D]
```

- **Declaración:** `class_name WeaponProjectile` · `extends Area3D` (`386` líneas totales)

**Señales:**
```gdscript
signal impacto_enemigo_confirmado(objetivo: Node, modo_proyectil: int)
```

**Enums:**
```gdscript
enum ModoProyectil {
	FLECHA_ARCO,
	VIROTE_BALLESTA,
	TOMAHAWK,
	MAGIA_LIGERA,
	MAGIA_POTENCIADA,
	BOMBA,
	MAGIA_PESADA_AREA,
	METEORITO,
	TOMAHAWK_CADENA,
	ENEMIGO_ARROJADO,
}
```

**Constantes:**
```gdscript
const TIEMPO_VIDA_MAXIMO: float = 6.0
const RADIO_IMPACTO_ARROJADO: float = 2.8
const RADIO_EXPLOSION_CADAVER_ELEMENTAL: float = 5.0
const DURACION_STUN_CADENA: float = 1.0
const VULNERABILIDAD_CADENA_PCT: float = 0.25
const DURACION_STUN_ARROJADO: float = 1.5
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@onready var colision_proyectil: CollisionShape3D = $CollisionShape3D
@onready var malla_proyectil: MeshInstance3D = $MeshInstance3D
var modo: ModoProyectil = ModoProyectil.FLECHA_ARCO
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = 28.0
var gravedad_proyectil: float = 0.0
var dano_impacto: float = 20.0
var radio_explosion: float = 0.0
var tiempo_vida_restante: float = TIEMPO_VIDA_MAXIMO
var atacante: Node3D = null
var arma_origen: WeaponData = null
var arma_secundaria_explosion: WeaponData = null
var enemigo_arrojado: Node3D = null
var _velocidad_actual: Vector3 = Vector3.ZERO
var _ya_impacto: bool = false
```

**Catálogo completo de métodos (12 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L48-L57 | Método de lógica interna del módulo. |
| `func configurar_proyectil( nuevo_modo: ModoProyectil, origen_global: Vector3, direccion: Vector3, dano: float, nodo_atacante: Node3D, arma_ref: WeaponData = null, radio_area_opcional: float = 0.0 ) -> void:` | L58-L123 | Método de lógica interna del módulo. |
| `func asignar_datos_enemigo_arrojado(objetivo_arrojado: Node3D, arma_secundaria_barbaro: WeaponData) -> void:` | L124-L130 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L131-L156 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L157-L167 | Método de lógica interna del módulo. |
| `func _on_area_entered(area: Area3D) -> void:` | L168-L185 | Método de lógica interna del módulo. |
| `func _procesar_colision_contra_nodo(objetivo: Node) -> void:` | L186-L203 | Método de lógica interna del módulo. |
| `func _resolver_impacto_directo(objetivo: Node) -> void:` | L204-L216 | [emite=impacto_enemigo_confirmado] |
| `func _resolver_explosion_area() -> void:` | L217-L250 | [emite=impacto_enemigo_confirmado] |
| `func _resolver_impacto_tomahawk_cadena(objetivo: Node) -> void:` | L251-L302 | [emite=impacto_enemigo_confirmado] |
| `func _resolver_choque_enemigo_arrojado(nodo_colisionado: Node) -> void:` | L303-L347 | Método de lógica interna del módulo. |
| `func _aplicar_apariencia_segun_modo() -> void:` | L348-L386 | Método de lógica interna del módulo. |

### `scenes/weapons/SpellCaster.gd` (Lanzador y enfriamientos de hechizos)

- **Declaración:** `class_name SpellCaster` · `extends Node` (`249` líneas totales)

**Constantes:**
```gdscript
const RUTA_ESCENA_PROYECTIL: String = "res://scenes/weapons/WeaponProjectile.tscn"
const DESCUENTO_HECHICERO: float = 0.30
const DISTANCIA_OBJETIVO_METEORITOS: float = 14.0
const ALTURA_ORIGEN_METEORITOS: float = 14.0
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var cooldowns_activos: Dictionary = {}
var _escena_proyectil: PackedScene = null
```

**Catálogo completo de métodos (11 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L14-L20 | Método de lógica interna del módulo. |
| `func _process(delta: float) -> void:` | L21-L34 | Método de lógica interna del módulo. |
| `func obtener_cooldown_restante(id_hechizo: String) -> float:` | L35-L38 | Método de lógica interna del módulo. |
| `func intentar_lanzar_hechizo(lanzador: CharacterBody3D, indice_seleccionado: int) -> bool:` | L39-L78 | [emite=SignalBus.hechizo_lanzado] |
| `func _ejecutar_efecto_hechizo(lanzador: CharacterBody3D, hechizo: SpellData) -> void:` | L79-L108 | Método de lógica interna del módulo. |
| `func _aplicar_congelacion_area(centro: Vector3, radio: float, duracion_stun: float) -> void:` | L109-L125 | Método de lógica interna del módulo. |
| `func _notificar_invisibilidad_a_enemigos() -> void:` | L126-L135 | Método de lógica interna del módulo. |
| `func _aplicar_efecto_aleatorio_area(lanzador: CharacterBody3D, radio: float, dano_referencia: float) -> void:` | L136-L163 | Método de lógica interna del módulo. |
| `func _aplicar_debilitar_area(centro: Vector3, radio: float, reduccion_pct: float, duracion: float) -> void:` | L164-L182 | Método de lógica interna del módulo. |
| `func _invocar_lluvia_meteoritos(lanzador: CharacterBody3D, cantidad: int, dano_meteorito: float) -> void:` | L183-L218 | Método de lógica interna del módulo. |
| `func _ejecutar_caida_rayos(lanzador: CharacterBody3D, max_objetivos: int, dano_electrico: float, duracion_stun: float) -> void:` | L219-L249 | Método de lógica interna del módulo. |


---

## Sección 6: Sistema de Enemigos, IA Steering y Jefes de Ronda 10 (`res://scenes/enemies/`)

### Jerarquía de `EnemyBase.tscn` y nodos procedurales creados en tiempo de ejecución

```text
EnemyBase [CharacterBody3D] (script=res://scenes/enemies/EnemyBase.gd; groups=["enemies"])
├── CollisionShape3D [CollisionShape3D]           # CapsuleShape3D (radius=0.45, height=1.8)
├── VisualRoot [Node3D]                           # Referencia @onready raiz_visual (escala base anatómica = Vector3.ONE * escala_base_anatomica)
│   ├── BodyMesh [MeshInstance3D]                 # Referencia @onready malla_cuerpo (CapsuleMesh radius=0.42, height=1.75; flash blanco DURACION_FLASH_DANO = 0.12 s)
│   ├── ParryFlashVFX [MeshInstance3D]            # Nodo de EnemyBase.tscn (@onready vfx_destello_parry) ampliado en runtime (_construir_vfx_destello_parry_mejorado)
│   │   ├── ParryStarCore [Node3D]                # Estrella brillante de 4 puntas durante la ventana de parry
│   │   └── ParryTimingRing [MeshInstance3D]      # Anillo convergente de timing de parry
│   ├── StunStarsVFX [MeshInstance3D]             # Nodo de EnemyBase.tscn (@onready vfx_estrellas_stun) visible durante aturdimiento
│   └── ChampionCrown3D [Node3D]                  # Construido en runtime (_construir_corona_3d_campeon) al promover a Campeón
│       └── CrownPeak_0..4 [MeshInstance3D]       # Picos dorados de corona de Campeón
├── AttackArea [Area3D]                           # Referencia @onready area_ataque
│   └── AttackCollision [CollisionShape3D]        # BoxShape3D(1.4, 1.4, 1.8) en (0, 0.9, -1)
├── NavigationSensors [Node3D]                    # Construido en runtime (_construir_sensores_navegacion) para steering IA
│   ├── RayFront [RayCast3D]                      # collision_mask = 1
│   ├── RayLeft [RayCast3D]                       # collision_mask = 1
│   ├── RayRight [RayCast3D]                      # collision_mask = 1
│   └── RayFloorHazard [RayCast3D]                # collision_mask = 1 | 2 | 4 (detección de suelo / peligros)
└── TacticalStateLabel3D [Label3D]                # Etiqueta flotante de orden táctica / miedo de Campeón
```

> **Nota sobre números flotantes de daño:** `_mostrar_dano_flotante(cantidad, tipo_dano)` instancia un `Label3D` temporal directamente sobre `get_tree().current_scene` (sin asignar un `.name` personalizado como `DamageLabel3D`), que parte en `global_position + Vector3(±0.35, 1.65, ±0.25)`, asciende `0.85 m` y se desvanece en `0.55 s`.

### Contrato unificado de estructuras destructibles y proyectiles/trampas internos

| Clase interna | Archivo | Grupos asignados | Capas (`collision_layer` / `mask`) | Contrato de daño |
|---|---|---|---|---|
| `GoblinHutStructure` | `ForestEnemies.gd` | `enemies`, `destructible_platforms`, `goblin_huts` | `layer = 1 \| 2` (sólido mundo + hitbox enemigo) | `recibir_dano(cantidad, _tipo_ataque = "Fisico", _atacante = null)` |
| `DwarfMineStructure` | `MountainEnemies.gd` | `enemies`, `destructible_platforms`, `dwarf_mines` | `layer = 1 \| 2` | `recibir_dano(cantidad, _tipo_ataque = "Fisico", _atacante = null)` |
| `BonePileStructure` | `VolcanoEnemies.gd` | `enemies`, `destructible_platforms`, `bone_piles` | `layer = 1 \| 2` | `recibir_dano(cantidad, _tipo_ataque = "Fisico", _atacante = null)` |
| Estructuras/proyectiles internos adicionales | `ForestEnemies.gd`, `MountainEnemies.gd`, `VolcanoEnemies.gd`, `BossDragon.gd`, `BossIceGolem.gd`, `BossSkeletalSerpent.gd` | Ver catálogo de clases internas por archivo abajo | Configurado por cada subclase (`Area3D` / `RigidBody3D` / `StaticBody3D`) | Según subclase (daño por contacto/explosión o `recibir_dano`) |

### `scenes/enemies/EnemyBase.gd` (Base de enemigos, IA steering, parry, campeones y órdenes tácticas)

**Jerarquía exacta de nodos en `scenes/enemies/EnemyBase.tscn`:**
```text
EnemyBase [CharacterBody3D] (script=res://scenes/enemies/EnemyBase.gd; groups=["enemies"])
├── CollisionShape3D [CollisionShape3D]
├── VisualRoot [Node3D]
│   ├── BodyMesh [MeshInstance3D]
│   ├── ParryFlashVFX [MeshInstance3D]
│   ├── StunStarsVFX [MeshInstance3D]
├── AttackArea [Area3D] (monitoring=true, monitorable=false)
│   ├── AttackCollision [CollisionShape3D]
```

- **Declaración:** `class_name EnemyBase` · `extends CharacterBody3D` (`1746` líneas totales)

**Enums:**
```gdscript
enum EstadoIA {
	PATRULLA,
	PERSECUCION,
	PREPARANDO_ATAQUE_PARRY,
	ATACANDO,
	ATURDIDO,
	AGARRADO,
	MUERTO,
}

enum OrdenTacticaCampeon {
	NINGUNA,
	PROTEGER_CAMPEON,
	ATAQUE_EN_GRUPO,
	FLANQUEO_PINZA,
}
```

**Constantes:**
```gdscript
const DURACION_DESTELLO_PARRY: float = 0.35
const DURACION_ESTADO_ATACANDO: float = 0.20
const DURACION_STUN_PARRY_PROPIO: float = 2.0
const DURACION_STUN_PARRY_COLATERAL: float = 1.5
const RADIO_STUN_PARRY_COLATERAL: float = 2.5
const RADIO_ALCANCE_PARRY_JUGADOR: float = 3.8
const DURACION_FLASH_DANO: float = 0.12
const RADIO_DETECCION_JUGADOR: float = 38.0
const RADIO_PATRULLA_M: float = 4.5
const DISTANCIA_ATAQUE_BASE: float = 2.0
const MARGEN_CONEXION_GOLPE: float = 0.85
const INTERVALO_ATAQUE_BASE: float = 1.35
const RADIO_SOPORTE_ALIADO_CERCANO: float = 8.0
const RESISTENCIA_SOPORTE_ALIADO: float = 0.20
const GRUPO_CAMPEONES: StringName = &"champion_enemies"
const RADIO_COMANDO_CAMPEON_M: float = 12.0
const RADIO_ORDEN_CAMPEON_M: float = 16.0
const DURACION_MIEDO_MUERTE_CAMPEON: float = 4.0
const REDUCCION_STATS_MIEDO_PCT: float = 0.35
const GRUPO_ARBUSTOS_NO_BLOQUEANTES: StringName = &"non_blocking_bushes"
const DISTANCIA_SENSOR_FRONTAL: float = 2.4
const DISTANCIA_SENSOR_LATERAL: float = 2.0
const ANGULO_SENSOR_LATERAL_RAD: float = deg_to_rad(38.0)
const RADIO_SEPARACION_ALIADOS: float = 1.35
const PESO_SEPARACION_ALIADOS: float = 1.6
const UMBRAL_TIEMPO_ATASCO: float = 0.45
const DISTANCIA_MINIMA_AVANCE_ATASCO: float = 0.18
const DURACION_MANIOBRA_DESATASCO: float = 0.60
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var enemy_id: String = "gnomos"
@export var stats: EnemyStats
@onready var colision_cuerpo: CollisionShape3D = $CollisionShape3D
@onready var raiz_visual: Node3D = $VisualRoot
@onready var malla_cuerpo: MeshInstance3D = $VisualRoot/BodyMesh
@onready var vfx_destello_parry: MeshInstance3D = $VisualRoot/ParryFlashVFX
@onready var vfx_estrellas_stun: Node3D = $VisualRoot/StunStarsVFX
@onready var area_ataque: Area3D = $AttackArea
var _tiempo_flash_dano: float = 0.0
var _escala_base_visual: Vector3 = Vector3.ONE
var escala_base_anatomica: Vector3 = Vector3.ONE
var _material_flash_dano: StandardMaterial3D = null
var _parry_star_core: Node3D = null
var _parry_timing_ring: MeshInstance3D = null
var estado_ia: EstadoIA = EstadoIA.PATRULLA
var salud_maxima: float = 30.0
var salud_actual: float = 30.0
var dano_actual: float = 18.0
var velocidad_base: float = 4.0
var en_ventana_parry: bool = false
var esta_muerto: bool = false
var reduccion_defensa_pct: float = 0.0
var tiempo_debuff_defensa: float = 0.0
var reduccion_dano_pct: float = 0.0
var tiempo_debuff_dano: float = 0.0
var bonus_buff_aliado_pct: float = 0.0
var tiempo_buff_aliado: float = 0.0
var vulnerabilidad_proximo_golpe: float = 0.0
var tiempo_stun_restante: float = 0.0
var tiempo_sin_rastro: float = 0.0
var cooldown_ataque_restante: float = 0.0
var _tiempo_estado_ataque: float = 0.0
var _origen_patrulla: Vector3 = Vector3.ZERO
var _objetivo_patrulla: Vector3 = Vector3.ZERO
var _espera_patrulla: float = 0.0
var _gravedad: float = 9.8
var _inicializado: bool = false
var _jefe_anunciado: bool = false
var _nodo_sensores_nav: Node3D = null
var _rayo_nav_centro: RayCast3D = null
var _rayo_nav_izq: RayCast3D = null
var _rayo_nav_der: RayCast3D = null
var _rayo_suelo_peligro: RayCast3D = null
var nivel_ascension_jefe: int = 1
var efecto_dano_jefe_actual: String = ""
var multiplicador_agresividad_jefe: float = 1.0
var es_campeon: bool = false
var nivel_tactico_campeon: int = 1
var prob_parry_campeon: float = 0.25
var bonus_aura_campeon: float = 0.20
var postura_defensiva_campeon: bool = false
var postura_parry_campeon: bool = false
var _nodo_corona_campeon: Node3D = null
var _temporizador_comando_escuadron: float = 0.0
var _cooldown_habilidad_campeon: float = 0.0
var _tiempo_postura_campeon: float = 0.0
var _lider_campeon_asignado: Node3D = null
var _offset_escolta_campeon: Vector3 = Vector3.ZERO
var orden_recibida_de_campeon: OrdenTacticaCampeon = OrdenTacticaCampeon.NINGUNA
var tiempo_orden_campeon_restante: float = 0.0
var indice_escuadron_campeon: int = 0
var total_escuadron_campeon: int = 1
var tiempo_miedo_restante: float = 0.0
var origen_miedo_mundo: Vector3 = Vector3.ZERO
var _vfx_estado_tactico_3d: Label3D = null
var _direccion_evasion_suavizada: Vector3 = Vector3.FORWARD
var _ultima_posicion_control_atasco: Vector3 = Vector3.ZERO
var _temporizador_chequeo_atasco: float = 0.0
var _tiempo_maniobra_desatasco: float = 0.0
var _direccion_desatasco: Vector3 = Vector3.ZERO
var _signo_giro_preferido: float = 1.0
var _temporizador_excepciones_colision: float = 0.0
```

**Catálogo completo de métodos (74 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L147-L189 | [emite=SignalBus.jefe_aparecido, SignalBus.jefe_salud_cambiada] |
| `func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:` | L190-L195 | Método de lógica interna del módulo. |
| `func inicializar_con_stats(nuevas_stats: EnemyStats, multiplicador_dificultad: float) -> void:` | L196-L219 | [emite=SignalBus.jefe_aparecido, SignalBus.jefe_salud_cambiada] |
| `func _physics_process(delta: float) -> void:` | L220-L284 | Método de lógica interna del módulo. |
| `func obtener_enemy_stats() -> EnemyStats:` | L285-L288 | Método de lógica interna del módulo. |
| `func obtener_salud_actual() -> float:` | L289-L292 | Método de lógica interna del módulo. |
| `func obtener_salud_maxima() -> float:` | L293-L296 | Método de lógica interna del módulo. |
| `func esta_muerto_enemigo() -> bool:` | L297-L300 | Método de lógica interna del módulo. |
| `func esta_en_ventana_parry() -> bool:` | L301-L304 | Método de lógica interna del módulo. |
| `func obtener_dano_efectivo() -> float:` | L305-L309 | Método de lógica interna del módulo. |
| `func obtener_velocidad_efectiva() -> float:` | L310-L313 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:` | L314-L365 | [emite=SignalBus.dano_infligido, SignalBus.jefe_salud_cambiada] |
| `func fijar_escala_base_visual(nueva_escala: Vector3) -> void:` | L366-L380 | Método de lógica interna del módulo. |
| `func _ajustar_dimensiones_shape_fisico(escala_ref: Vector3) -> void:` | L381-L398 | Método de lógica interna del módulo. |
| `func _mostrar_feedback_visual_dano(dano_final: float, tipo_ataque: String, es_critico: bool) -> void:` | L399-L431 | Método de lógica interna del módulo. |
| `func _instanciar_texto_dano_flotante(dano: float, color_tipo: Color, es_critico: bool) -> void:` | L432-L471 | Método de lógica interna del módulo. |
| `func aplicar_stun(duracion: float) -> void:` | L472-L483 | Método de lógica interna del módulo. |
| `func aplicar_debuff_defensa(reduccion_pct: float, duracion: float) -> void:` | L484-L490 | Método de lógica interna del módulo. |
| `func aplicar_debuff_dano(reduccion_pct: float, duracion: float) -> void:` | L491-L497 | Método de lógica interna del módulo. |
| `func aplicar_debilitar(reduccion_pct: float, duracion: float) -> void:` | L498-L502 | Método de lógica interna del módulo. |
| `func aplicar_vulnerabilidad_proximo_golpe(bonus_pct: float) -> void:` | L503-L506 | Método de lógica interna del módulo. |
| `func aplicar_buff_aliado(bonus_pct: float, duracion: float) -> void:` | L507-L513 | Método de lógica interna del módulo. |
| `func notificar_agarre(agarrado: bool) -> void:` | L514-L529 | Método de lógica interna del módulo. |
| `func perder_rastro_jugador(duracion: float = 5.0) -> void:` | L530-L545 | Método de lógica interna del módulo. |
| `func _procesar_estado_aturdido(delta: float) -> void:` | L546-L560 | Método de lógica interna del módulo. |
| `func _procesar_estado_patrulla(delta: float) -> void:` | L561-L580 | Método de lógica interna del módulo. |
| `func _procesar_estado_persecucion(delta: float) -> void:` | L581-L614 | Método de lógica interna del módulo. |
| `func _iniciar_preparacion_ataque_parry() -> void:` | L615-L630 | Método de lógica interna del módulo. |
| `func _procesar_estado_preparando_parry(delta: float) -> void:` | L631-L665 | Método de lógica interna del módulo. |
| `func _procesar_estado_atacando(delta: float) -> void:` | L666-L673 | Método de lógica interna del módulo. |
| `func _intentar_consumir_parry_jugador(jugador: Node3D) -> bool:` | L674-L701 | Método de lógica interna del módulo. |
| `func _conectar_golpe_contra_jugador(jugador: Node3D = null) -> void:` | L702-L730 | Método de lógica interna del módulo. |
| `func _aturdir_aliados_melee_cercanos(radio: float, duracion: float) -> void:` | L731-L759 | Método de lógica interna del módulo. |
| `func _morir(_atacante: Node = null) -> void:` | L761-L801 | [emite=SignalBus.enemigo_eliminado, SignalBus.nivel_subido] |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L803-L806 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_especial() -> void:` | L807-L810 | Método de lógica interna del módulo. |
| `func _usar_ia_terrestre_estandar() -> bool:` | L811-L814 | Método de lógica interna del módulo. |
| `func _obtener_duracion_destello_parry() -> float:` | L815-L818 | Método de lógica interna del módulo. |
| `func _obtener_intervalo_ataque() -> float:` | L819-L822 | Método de lógica interna del módulo. |
| `func _cancelar_ventana_parry() -> void:` | L823-L828 | Método de lógica interna del módulo. |
| `func _obtener_resistencia_soporte_aliado() -> float:` | L829-L865 | Método de lógica interna del módulo. |
| `func _obtener_nodo_jugador() -> Node3D:` | L866-L876 | Método de lógica interna del módulo. |
| `func _jugador_es_visible(jugador: Node3D) -> bool:` | L877-L889 | Método de lógica interna del módulo. |
| `func _obtener_jugador_detectable() -> Node3D:` | L890-L900 | Método de lógica interna del módulo. |
| `func _obtener_distancia_ataque() -> float:` | L901-L910 | Método de lógica interna del módulo. |
| `func _orientar_hacia_direccion(dir_xz: Vector3, peso: float) -> void:` | L911-L917 | Método de lógica interna del módulo. |
| `func _elegir_nuevo_punto_patrulla() -> void:` | L918-L924 | Método de lógica interna del módulo. |
| `func _actualizar_temporizadores_estados(delta: float) -> void:` | L925-L972 | Método de lógica interna del módulo. |
| `func _aplicar_apariencia_segun_stats() -> void:` | L973-L1009 | Método de lógica interna del módulo. |
| `func _construir_vfx_destello_parry_mejorado() -> void:` | L1010-L1091 | [nodos(.name)="ParryStarCore", "ParryTimingRing"] |
| `func _construir_sensores_navegacion() -> void:` | L1092-L1150 | [nodos(.name)="NavigationSensors", "RayFront", "RayLeft", "RayRight"] |
| `func debe_evitar_lava() -> bool:` | L1151-L1154 | Método de lógica interna del módulo. |
| `func _hay_lava_o_vacio_en_direccion(dir_deseada_xz: Vector3) -> bool:` | L1155-L1170 | Método de lógica interna del módulo. |
| `func detecta_peligro_lava_adelante() -> bool:` | L1171-L1190 | Método de lógica interna del módulo. |
| `func _registrar_excepciones_colision_entorno() -> void:` | L1191-L1210 | Método de lógica interna del módulo. |
| `func _rayo_detecta_obstaculo_solido(rayo: RayCast3D) -> bool:` | L1211-L1231 | Método de lógica interna del módulo. |
| `func _calcular_vector_separacion_aliados() -> Vector3:` | L1232-L1256 | Método de lógica interna del módulo. |
| `func calcular_direccion_con_evasion(dir_deseada_xz: Vector3, delta: float) -> Vector3:` | L1257-L1339 | Método de lógica interna del módulo. |
| `func _verificar_y_corregir_atasco(dir_deseada: Vector3, velocidad: float, delta: float) -> Vector3:` | L1340-L1364 | Método de lógica interna del módulo. |
| `func aplicar_movimiento_con_evasion(dir_deseada: Vector3, velocidad: float, delta: float) -> void:` | L1365-L1387 | Método de lógica interna del módulo. |
| `func promover_a_campeon(dificultad: String = "") -> void:` | L1388-L1420 | Método de lógica interna del módulo. |
| `func _construir_corona_campeon_3d() -> void:` | L1421-L1424 | Método de lógica interna del módulo. |
| `func _construir_corona_3d_campeon() -> void:` | L1425-L1499 | [nodos(.name)="ChampionCrown3D", "CrownPeak_%d", "CrownGem_%d", "ChampionCommandRing3D"] |
| `func _procesar_ia_campeon(delta: float) -> void:` | L1500-L1518 | Método de lógica interna del módulo. |
| `func _ejecutar_pulso_comando_campeon() -> void:` | L1519-L1582 | Método de lógica interna del módulo. |
| `func recibir_orden_de_campeon(campeon: Node3D, orden: OrdenTacticaCampeon, indice: int, total: int, bonus_aura: float, duracion: float) -> void:` | L1583-L1598 | Método de lógica interna del módulo. |
| `func obtener_posicion_tactica_objetivo(jugador: Node3D) -> Vector3:` | L1599-L1637 | Método de lógica interna del módulo. |
| `func _mostrar_etiqueta_estado_tactico(texto: String, color: Color, duracion: float) -> void:` | L1638-L1664 | [nodos(.name)="TacticalStateLabel3D"] |
| `func aplicar_miedo_por_muerte_campeon(pos_caida_campeon: Vector3, duracion: float = 4.0) -> void:` | L1665-L1683 | Método de lógica interna del módulo. |
| `func esta_en_estado_miedo() -> bool:` | L1684-L1687 | Método de lógica interna del módulo. |
| `func configurar_ascension_jefe(ciclo: int) -> void:` | L1688-L1706 | [emite=SignalBus.jefe_aparecido, SignalBus.jefe_salud_cambiada] |
| `func _al_configurar_ascension_jefe(_ciclo: int) -> void:` | L1707-L1710 | Método de lógica interna del módulo. |
| `func _intentar_salto_tactico_campeon() -> bool:` | L1711-L1729 | Método de lógica interna del módulo. |
| `func _evaluar_habilidad_tactica_campeon() -> void:` | L1730-L1746 | Método de lógica interna del módulo. |

### `scenes/enemies/ForestEnemies.gd` (Enemigos del Bosque y choza goblin)

- **Declaración:** `class_name ForestEnemies` · `extends EnemyBase` (`1149` líneas totales)

**Constantes:**
```gdscript
const GNOMO_DISTANCIA_SALTO_MIN: float = 2.5
const GNOMO_DISTANCIA_SALTO_MAX: float = 4.5
const GNOMO_IMPULSO_VERTICAL: float = 5.5
const GNOMO_MULTIPLICADOR_IMPULSO_XZ: float = 1.65
const GNOMO_COOLDOWN_SALTO: float = 3.2
const GOBLIN_RADIO_COORDINACION: float = 8.0
const GOBLIN_RADIO_RODEO: float = 2.1
const GOBLIN_DISTANCIA_LISTO_ATAQUE: float = 3.2
const GOBLIN_PACIENCIA_SOLITARIO_MAX: float = 2.2
const GOBLIN_INTERVALO_DISPARO_TIRADOR: float = 2.4
const GOBLIN_DISTANCIA_TIRADOR_MIN: float = 8.0
const GOBLIN_DISTANCIA_TIRADOR_MAX: float = 14.0
const GOBLIN_COOLDOWN_CONSTRUCCION_INGENIERO: float = 14.0
const CHOZA_GOBLIN_VIDA_BASE: float = 140.0
const CHOZA_GOBLIN_INTERVALO_SPAWN: float = 9.0
const CHOZA_GOBLIN_RADIO_BUFF: float = 8.0
const GRUPO_CHOZAS_GOBLIN: StringName = &"goblin_huts"
const ARBOL_ESCALA_VISUAL: Vector3 = Vector3(1.5, 1.8, 1.5)
const ARBOL_VELOCIDAD_PESADA: float = 2.4
const ARBOL_DURACION_TELEGRAFO_PESADO: float = 0.60
const ARBOL_INTERVALO_ATAQUE_PESADO: float = 2.1
const BRUJO_DISTANCIA_OPTIMA_MIN: float = 8.0
const BRUJO_DISTANCIA_OPTIMA_MAX: float = 12.0
const BRUJO_INTERVALO_DISPARO: float = 2.6
const BRUJO_VELOCIDAD_PROYECTIL: float = 14.5
const BRUJO_INTERVALO_PULSO_APOYO: float = 6.0
const BRUJO_RADIO_PULSO_APOYO: float = 8.0
const BRUJO_BONUS_APOYO_PCT: float = 0.25
const BRUJO_DURACION_APOYO_S: float = 5.0
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var rol_goblin: String = "melee"
var _cooldown_tiro_goblin: float = 1.5
var _cooldown_construir_choza: float = 6.0
var _temporizador_chequeo_ingeniero_goblin: float = 2.5
var _accesorios_goblin_root: Node3D = null
var _cooldown_salto_gnomo: float = 0.8
var _en_salto_gnomo: bool = false
var _impulso_horizontal_salto: Vector3 = Vector3.ZERO
var _tiempo_espera_solitario_goblin: float = 0.0
var _direccion_strafe_brujo: float = 1.0
var _cooldown_disparo_brujo: float = 1.4
var _temporizador_pulso_apoyo: float = BRUJO_INTERVALO_PULSO_APOYO
var _tiempo_vfx_pulso: float = 0.0
var _vfx_aura_apoyo: MeshInstance3D = null
var _silueta_construida: bool = false
var multiplicador_dificultad: float = 1.0
```

**Catálogo completo de métodos (29 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func inicializar_con_stats(nuevas_stats: EnemyStats, mult_dif: float) -> void:` | L336-L348 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L349-L357 | Método de lógica interna del módulo. |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L358-L378 | Método de lógica interna del módulo. |
| `func _procesar_estado_persecucion(delta: float) -> void:` | L379-L402 | Método de lógica interna del módulo. |
| `func _obtener_duracion_destello_parry() -> float:` | L403-L408 | Método de lógica interna del módulo. |
| `func _obtener_intervalo_ataque() -> float:` | L409-L418 | Método de lógica interna del módulo. |
| `func _procesar_especial_gnomo(delta: float) -> void:` | L419-L453 | Método de lógica interna del módulo. |
| `func _procesar_posicionamiento_goblin_tirador(delta: float) -> void:` | L454-L487 | Método de lógica interna del módulo. |
| `func _lanzar_jabalina_tirador(jugador: Node3D) -> void:` | L488-L504 | Método de lógica interna del módulo. |
| `func _procesar_especial_goblin_ingeniero(delta: float) -> void:` | L505-L517 | Método de lógica interna del módulo. |
| `func _construir_choza_in_situ() -> void:` | L518-L528 | Método de lógica interna del módulo. |
| `func _procesar_chequeo_promocion_ingeniero(delta: float) -> void:` | L529-L537 | Método de lógica interna del módulo. |
| `func _verificar_transformacion_goblin_ingeniero() -> void:` | L538-L552 | Método de lógica interna del módulo. |
| `func transformar_en_goblin_ingeniero() -> void:` | L553-L567 | Método de lógica interna del módulo. |
| `func _procesar_tactica_goblin_ingeniero(delta: float) -> void:` | L568-L580 | Método de lógica interna del módulo. |
| `func _procesar_persecucion_tactica_goblin(delta: float) -> void:` | L581-L648 | Método de lógica interna del módulo. |
| `func recibir_orden_ataque_sincronizado() -> void:` | L649-L662 | Método de lógica interna del módulo. |
| `func _obtener_goblins_cercanos_ordenados(radio: float) -> Array[Node3D]:` | L663-L699 | Método de lógica interna del módulo. |
| `func _procesar_especial_arbol_viviente(delta: float) -> void:` | L700-L712 | Método de lógica interna del módulo. |
| `func _procesar_especial_brujo(delta: float) -> void:` | L713-L735 | Método de lógica interna del módulo. |
| `func _procesar_posicionamiento_brujo(delta: float) -> void:` | L736-L765 | Método de lógica interna del módulo. |
| `func _disparar_proyectil_pesado_brujo(jugador: Node3D) -> void:` | L766-L785 | Método de lógica interna del módulo. |
| `func _emitir_pulso_apoyo_brujo() -> void:` | L786-L812 | Método de lógica interna del módulo. |
| `func _construir_silueta_bosque() -> void:` | L813-L928 | [nodos(.name)="GnomeCapMesh", "TreeCrownMesh", "WarlockStaffMesh", "WarlockStaffOrbMesh"] |
| `func _agregar_lanza_modelo(padre: Node3D) -> void:` | L929-L958 | [nodos(.name)="SpearShaftMesh", "SpearBladeMesh"] |
| `func _agregar_cuchillo_modelo(padre: Node3D) -> void:` | L959-L989 | [nodos(.name)="KnifeHandle", "KnifeBlade"] |
| `func _agregar_orejas_goblin(padre: Node3D, mat_cuerpo: StandardMaterial3D) -> void:` | L990-L1017 | [nodos(.name)="GoblinLeftEar", "GoblinRightEar"] |
| `func _reconstruir_silueta_goblin() -> void:` | L1018-L1027 | Método de lógica interna del módulo. |
| `func _construir_accesorios_goblin(mat_cuerpo: StandardMaterial3D) -> void:` | L1028-L1149 | [nodos(.name)="GoblinAccessories", "PlumeMesh", "QuiverMesh", "GoblinJavelinRoot"] |

#### `class ProyectilJabalinaGoblin extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = 17.0
var dano_impacto: float = 16.0
var emisor: Node3D = null
var tiempo_vida: float = 4.0
var _impactado: bool = false
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L47-L72 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L73-L81 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L82-L97 | Método de lógica interna del módulo. |

#### `class GoblinHutStructure extends StaticBody3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var stats_choza: EnemyStats = null
var salud_maxima: float = CHOZA_GOBLIN_VIDA_BASE
var salud_actual: float = CHOZA_GOBLIN_VIDA_BASE
var multiplicador_dificultad: float = 1.0
var _destruida: bool = false
var _temporizador_spawn: float = CHOZA_GOBLIN_INTERVALO_SPAWN
var _temporizador_buff: float = 1.0
```

**Catálogo completo de métodos (11 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func configurar_choza(mult_dif: float) -> void:` | L107-L122 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L123-L134 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L135-L148 | Método de lógica interna del módulo. |
| `func _emitir_buff_aliados() -> void:` | L149-L161 | Método de lógica interna del módulo. |
| `func _invocar_goblin() -> void:` | L162-L184 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, _tipo_ataque: Variant = "normal", atacante: Variant = null) -> void:` | L185-L203 | [emite=SignalBus.dano_infligido, SignalBus.enemigo_eliminado] |
| `func obtener_salud_actual() -> float:` | L204-L206 | Método de lógica interna del módulo. |
| `func obtener_salud_maxima() -> float:` | L207-L209 | Método de lógica interna del módulo. |
| `func obtener_enemy_stats() -> EnemyStats:` | L210-L212 | Método de lógica interna del módulo. |
| `func esta_muerto_enemigo() -> bool:` | L213-L215 | Método de lógica interna del módulo. |
| `func _construir_geometria() -> void:` | L216-L253 | Método de lógica interna del módulo. |

#### `class ProyectilHostilBrujo extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = 14.5
var dano_impacto: float = 20.0
var emisor: Node3D = null
var tiempo_vida: float = 4.5
var _impactado: bool = false
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L262-L287 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L288-L296 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L297-L315 | Método de lógica interna del módulo. |

### `scenes/enemies/MountainEnemies.gd` (Enemigos de la Montaña y mina enana)

- **Declaración:** `class_name MountainEnemies` · `extends EnemyBase` (`1166` líneas totales)

**Constantes:**
```gdscript
const GRUPO_MINAS_ENANOS: StringName = &"dwarf_mines"
const GRUPO_ARBUSTOS_NEVADOS: StringName = &"snow_bushes"
const GOLEMITA_ESCALA: Vector3 = Vector3(0.75, 0.75, 0.75)
const GOLEMITA_RADIO_ALERTA_GRUPO: float = 6.5
const ENANO_DISTANCIA_BALLESTA_MIN: float = 7.0
const ENANO_DISTANCIA_BALLESTA_MAX: float = 11.0
const ENANO_INTERVALO_BALLESTA: float = 2.2
const ENANO_VELOCIDAD_VIROTE: float = 19.0
const ENANO_INTERVALO_CHEQUEO_INGENIERO: float = 2.0
const ENANO_RADIO_GRUPO_INGENIERO: float = 9.0
const ENANO_MINIMO_PARA_INGENIERO: int = 4
const ENANO_MAX_MINAS_ACTIVAS_MAPA: int = 2
const MINA_VIDA_BASE: float = 150.0
const MINA_RADIO_AURA_M: float = 12.0
const MINA_BONUS_AURA_PCT: float = 0.25
const MINA_DURACION_BUFF_S: float = 3.0
const MINA_INTERVALO_PULSO_AURA: float = 1.0
const MINA_INTERVALO_SPAWN_ENANO: float = 12.0
const MINA_MAX_ENEMIGOS_VIVOS_ESCENA: int = 16
const RUTA_ESCENA_ENEMIGO_BASE_MINA: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_SCRIPT_MOUNTAIN_ENEMIES: String = "res://scenes/enemies/MountainEnemies.gd"
const YETI_ESCALA: Vector3 = Vector3(1.6, 1.85, 1.6)
const YETI_DURACION_FRENESI: float = 6.0
const YETI_DURACION_EXHAUSTO: float = 4.0
const YETI_BONUS_VELOCIDAD_FRENESI: float = 0.45
const YETI_BONUS_CADENCIA_FRENESI: float = 0.50
const YETI_DISTANCIA_JUGADOR_LEJOS: float = 12.0
const YETI_RADIO_HOSTILIDAD_COLATERAL: float = 6.0
const WENDIGO_DISTANCIA_OPTIMA_MIN: float = 6.5
const WENDIGO_DISTANCIA_OPTIMA_MAX: float = 11.5
const WENDIGO_INTERVALO_DISPARO_MAGICO: float = 2.4
const WENDIGO_VELOCIDAD_PROYECTIL: float = 16.5
const WENDIGO_INTERVALO_SOPORTE: float = 7.0
const WENDIGO_RADIO_SOPORTE_M: float = 9.0
const WENDIGO_BONUS_SOPORTE_PCT: float = 0.25
const WENDIGO_DURACION_SOPORTE_S: float = 4.0
const WENDIGO_RADIO_ARBUSTO_CAMUFLAJE: float = 3.0
const WENDIGO_DISTANCIA_MIN_JUGADOR_CAMUFLAJE: float = 5.0
const WENDIGO_ALFA_CAMUFLADO: float = 0.18
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var rol_enano: String = "MELEE_HACHA"
var multiplicador_dificultad_aplicado: float = 1.0
var mina_asignada: DwarfMineStructure = null
var en_frenesi_yeti: bool = true
var exhausto_yeti: bool = false
var tiempo_ciclo_yeti: float = YETI_DURACION_FRENESI
var ha_recibido_dano_previo: bool = false
var esta_camuflado: bool = false
var _rol_enano_asignado: bool = false
var _temporizador_chequeo_ingeniero: float = ENANO_INTERVALO_CHEQUEO_INGENIERO
var _cooldown_disparo_distancia: float = 1.1
var _direccion_strafe: float = 1.0
var _temporizador_soporte_wendigo: float = WENDIGO_INTERVALO_SOPORTE
var _tiempo_revelado_post_ataque: float = 0.0
var _materiales_silueta: Array[StandardMaterial3D] = []
var _nodo_arma_enano: Node3D = null
var _nodo_casco_ingeniero: MeshInstance3D = null
var _silueta_montana_construida: bool = false
```

**Catálogo completo de métodos (29 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func inicializar_con_stats(nuevas_stats: EnemyStats, multiplicador_dificultad: float) -> void:` | L446-L451 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L452-L459 | Método de lógica interna del módulo. |
| `func obtener_velocidad_efectiva() -> float:` | L460-L469 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:` | L470-L477 | Método de lógica interna del módulo. |
| `func _obtener_intervalo_ataque() -> float:` | L478-L483 | Método de lógica interna del módulo. |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L484-L503 | Método de lógica interna del módulo. |
| `func _procesar_estado_patrulla(delta: float) -> void:` | L504-L511 | Método de lógica interna del módulo. |
| `func _procesar_estado_persecucion(delta: float) -> void:` | L512-L538 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_especial() -> void:` | L539-L548 | Método de lógica interna del módulo. |
| `func _configurar_parametros_iniciales_por_especie() -> void:` | L549-L575 | Método de lógica interna del módulo. |
| `func _asignar_rol_enano(nuevo_rol: String) -> void:` | L576-L597 | Método de lógica interna del módulo. |
| `func _procesar_especial_golemita() -> void:` | L598-L622 | Método de lógica interna del módulo. |
| `func _procesar_especial_enano(delta: float) -> void:` | L623-L632 | Método de lógica interna del módulo. |
| `func _verificar_transformacion_ingeniero_y_mina() -> DwarfMineStructure:` | L633-L669 | Método de lógica interna del módulo. |
| `func _construir_mini_mina_destructible() -> DwarfMineStructure:` | L670-L701 | [nodos(.name)="DwarfMine_%d"] |
| `func _procesar_posicionamiento_ballestero_enano(delta: float) -> void:` | L702-L732 | Método de lógica interna del módulo. |
| `func _procesar_posicionamiento_ingeniero_enano(delta: float) -> void:` | L733-L757 | Método de lógica interna del módulo. |
| `func _procesar_especial_yeti(delta: float) -> void:` | L758-L789 | Método de lógica interna del módulo. |
| `func _intentar_procesar_hostilidad_colateral_yeti(delta: float) -> bool:` | L790-L828 | Método de lógica interna del módulo. |
| `func _buscar_enemigo_colateral_mas_cercano(radio_max: float) -> Node3D:` | L829-L853 | Método de lógica interna del módulo. |
| `func _procesar_especial_wendigo(delta: float) -> void:` | L854-L868 | Método de lógica interna del módulo. |
| `func _procesar_posicionamiento_wendigo(delta: float) -> void:` | L869-L901 | Método de lógica interna del módulo. |
| `func _emitir_soporte_wendigo() -> void:` | L902-L920 | Método de lógica interna del módulo. |
| `func _actualizar_camuflaje_wendigo() -> void:` | L921-L940 | Método de lógica interna del módulo. |
| `func _esta_cerca_arbusto_nevado(radio_m: float) -> bool:` | L941-L968 | Método de lógica interna del módulo. |
| `func _establecer_estado_camuflaje(activo: bool) -> void:` | L969-L993 | Método de lógica interna del módulo. |
| `func _disparar_proyectil_montana( jugador: Node3D, velocidad_proy: float, pesado: bool, magico: bool ) -> void:` | L994-L1031 | Método de lógica interna del módulo. |
| `func _construir_silueta_montana() -> void:` | L1032-L1159 | [nodos(.name)="IceGolemiteShardMesh", "DwarfBeardMesh", "DwarfWeaponRoot", "DwarfEngineerHelmetMesh"] |
| `func _crear_material_montana(color: Color, rugosidad: float) -> StandardMaterial3D:` | L1160-L1166 | Método de lógica interna del módulo. |

#### `class ProyectilHostilMontana extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = 18.0
var dano_impacto: float = 18.0
var es_ataque_pesado: bool = false
var es_magico: bool = false
var emisor: Node3D = null
var tiempo_vida: float = 4.5
var _impactado: bool = false
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L61-L98 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L99-L107 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L108-L125 | Método de lógica interna del módulo. |

#### `class DwarfMineStructure extends StaticBody3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var stats_mina: EnemyStats = null
var salud_maxima: float = MINA_VIDA_BASE
var salud_actual: float = MINA_VIDA_BASE
var multiplicador_dificultad: float = 1.0
var reduccion_defensa_pct: float = 0.0
var tiempo_debuff_defensa: float = 0.0
var vulnerabilidad_proximo_golpe: float = 0.0
var _destruida: bool = false
var _temporizador_aura: float = 0.10
var _temporizador_spawn: float = MINA_INTERVALO_SPAWN_ENANO
var _malla_cristal: MeshInstance3D = null
```

**Catálogo completo de métodos (21 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func configurar_mina(mult_dificultad: float) -> void:` | L141-L162 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L163-L177 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L178-L199 | Método de lógica interna del módulo. |
| `func obtener_enemy_stats() -> EnemyStats:` | L200-L202 | Método de lógica interna del módulo. |
| `func obtener_salud_actual() -> float:` | L203-L205 | Método de lógica interna del módulo. |
| `func obtener_salud_maxima() -> float:` | L206-L208 | Método de lógica interna del módulo. |
| `func esta_muerto_enemigo() -> bool:` | L209-L211 | Método de lógica interna del módulo. |
| `func esta_en_ventana_parry() -> bool:` | L212-L214 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, _tipo_ataque: Variant = "normal", _atacante: Variant = null) -> void:` | L216-L235 | [emite=SignalBus.dano_infligido] |
| `func aplicar_stun(_duracion: float) -> void:` | L237-L239 | Método de lógica interna del módulo. |
| `func aplicar_debuff_defensa(reduccion_pct: float, duracion: float) -> void:` | L240-L245 | Método de lógica interna del módulo. |
| `func aplicar_debuff_dano(_reduccion_pct: float, _duracion: float) -> void:` | L247-L249 | Método de lógica interna del módulo. |
| `func aplicar_debilitar(reduccion_pct: float, duracion: float) -> void:` | L250-L252 | Método de lógica interna del módulo. |
| `func aplicar_vulnerabilidad_proximo_golpe(bonus_pct: float) -> void:` | L253-L255 | Método de lógica interna del módulo. |
| `func aplicar_buff_aliado(_bonus_pct: float, _duracion: float) -> void:` | L257-L259 | Método de lógica interna del módulo. |
| `func notificar_agarre(_agarrado: bool) -> void:` | L261-L263 | Método de lógica interna del módulo. |
| `func perder_rastro_jugador(_duracion: float = 5.0) -> void:` | L265-L267 | Método de lógica interna del módulo. |
| `func _emitir_aura_enanos_cercanos() -> void:` | L268-L294 | Método de lógica interna del módulo. |
| `func _intentar_generar_enano_refuerzo() -> Node3D:` | L295-L356 | Método de lógica interna del módulo. |
| `func _destruir_mina() -> void:` | L357-L367 | [emite=SignalBus.enemigo_eliminado] |
| `func _construir_geometria_mina() -> void:` | L368-L421 | [nodos(.name)="MineRockBaseMesh", "MineTimberFrameMesh", "MineCrystalBeaconMesh"] |

### `scenes/enemies/VolcanoEnemies.gd` (Enemigos del Volcán y pila de huesos)

- **Declaración:** `class_name VolcanoEnemies` · `extends EnemyBase` (`1408` líneas totales)

**Constantes:**
```gdscript
const GRUPO_PILAS_HUESOS: StringName = &"bone_piles"
const CANGREJO_ESCALA: Vector3 = Vector3(1.1, 0.7, 1.1)
const CANGREJO_RADIO_DETECCION_CALDERA: float = 85.0
const ESQUELETO_DISTANCIA_TIRO_MIN: float = 7.5
const ESQUELETO_DISTANCIA_TIRO_MAX: float = 11.5
const ESQUELETO_INTERVALO_TIRO_HUESO: float = 2.1
const ESQUELETO_VELOCIDAD_HUESO: float = 18.5
const ESQUELETO_INTERVALO_CHEQUEO_INGENIERO: float = 2.0
const ESQUELETO_RADIO_GRUPO_INGENIERO: float = 10.0
const ESQUELETO_MINIMO_PARA_INGENIERO: int = 5
const ESQUELETO_MAX_PILAS_ACTIVAS_MAPA: int = 2
const PILA_VIDA_BASE: float = 160.0
const PILA_RADIO_AURA_M: float = 12.0
const PILA_BONUS_AURA_PCT: float = 0.25
const PILA_DURACION_BUFF_S: float = 3.0
const PILA_INTERVALO_PULSO_AURA: float = 1.0
const PILA_INTERVALO_SPAWN_ESQUELETO: float = 11.0
const PILA_MAX_ENEMIGOS_VIVOS_ESCENA: int = 16
const RUTA_ESCENA_ENEMIGO_BASE_PILA: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_SCRIPT_VOLCANO_ENEMIES: String = "res://scenes/enemies/VolcanoEnemies.gd"
const WYRM_ALTURA_LEVITACION_M: float = 1.4
const WYRM_VELOCIDAD_AGIL: float = 5.8
const WYRM_INTERVALO_ESCUPIR_LAVA: float = 3.6
const WYRM_DURACION_ACOMETIDA_MELEE: float = 3.2
const WYRM_MULTIPLICADOR_ACOMETIDA: float = 1.30
const WYRM_RADIO_IMPACTO_BOLA_LAVA: float = 2.2
const WYRM_DURACION_CHARCO_ARDIENTE: float = 2.5
const WYRM_RADIO_CHARCO_ARDIENTE: float = 2.0
const WYRM_DPS_CHARCO_ARDIENTE: float = 18.0
const REAPER_INTERVALO_SOPORTE_OSCURO: float = 6.5
const REAPER_RADIO_SOPORTE_M: float = 9.0
const REAPER_BONUS_SOPORTE_PCT: float = 0.25
const REAPER_DURACION_SOPORTE_S: float = 4.5
const REAPER_DISTANCIA_MIN_CALAVERA: float = 5.5
const REAPER_INTERVALO_CALAVERA: float = 3.0
const REAPER_RADIO_EXPLOSION_CALAVERA: float = 3.0
const REAPER_VELOCIDAD_CALAVERA: float = 15.5
const REAPER_COOLDOWN_TELETRANSPORTE: float = 8.0
const REAPER_ALCANCE_TAJO_GUADANA: float = 3.8
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var es_resistente_al_calor: bool = false
var rol_esqueleto: String = "MELEE_ESPADA"
var multiplicador_dificultad_aplicado: float = 1.0
var pila_huesos_asignada: BonePileStructure = null
var wyrm_en_acometida_melee: bool = false
var _rol_esqueleto_asignado: bool = false
var _temporizador_chequeo_ingeniero: float = ESQUELETO_INTERVALO_CHEQUEO_INGENIERO
var _cooldown_proyectil_volcan: float = 1.2
var _direccion_strafe: float = 1.0
var _altura_suelo_wyrm: float = 0.0
var _temporizador_modo_wyrm: float = WYRM_INTERVALO_ESCUPIR_LAVA
var _tiempo_ondulacion_wyrm: float = 0.0
var _temporizador_soporte_reaper: float = REAPER_INTERVALO_SOPORTE_OSCURO
var _cooldown_teletransporte_reaper: float = REAPER_COOLDOWN_TELETRANSPORTE
var _nodo_corona_ingeniero: MeshInstance3D = null
var _silueta_volcan_construida: bool = false
```

**Catálogo completo de métodos (31 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func inicializar_con_stats(nuevas_stats: EnemyStats, multiplicador_dificultad: float) -> void:` | L691-L696 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L697-L707 | Método de lógica interna del módulo. |
| `func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:` | L708-L714 | Método de lógica interna del módulo. |
| `func es_inmune_a_lava() -> bool:` | L715-L718 | Método de lógica interna del módulo. |
| `func obtener_velocidad_efectiva() -> float:` | L719-L725 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:` | L726-L737 | Método de lógica interna del módulo. |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L738-L758 | Método de lógica interna del módulo. |
| `func _procesar_estado_persecucion(delta: float) -> void:` | L759-L783 | Método de lógica interna del módulo. |
| `func _configurar_parametros_iniciales_volcan() -> void:` | L784-L812 | Método de lógica interna del módulo. |
| `func _asignar_rol_esqueleto(nuevo_rol: String) -> void:` | L813-L834 | Método de lógica interna del módulo. |
| `func _procesar_persecucion_implacable_cangrejo() -> void:` | L835-L847 | Método de lógica interna del módulo. |
| `func _procesar_especial_esqueleto(delta: float) -> void:` | L848-L878 | Método de lógica interna del módulo. |
| `func _buscar_plataforma_lava_cercana(radio_max: float) -> Node3D:` | L879-L892 | Método de lógica interna del módulo. |
| `func _verificar_transformacion_ingeniero_y_pila() -> BonePileStructure:` | L893-L929 | Método de lógica interna del módulo. |
| `func _construir_pila_huesos_destructible() -> BonePileStructure:` | L930-L961 | [nodos(.name)="BonePile_%d"] |
| `func _procesar_posicionamiento_tirador_esqueleto(delta: float) -> void:` | L962-L992 | Método de lógica interna del módulo. |
| `func _procesar_posicionamiento_ingeniero_esqueleto(delta: float) -> void:` | L993-L1013 | Método de lógica interna del módulo. |
| `func _lanzar_hueso_proyectil(jugador: Node3D) -> BoneProjectile:` | L1014-L1038 | Método de lógica interna del módulo. |
| `func _mantener_levitacion_wyrm(delta: float) -> void:` | L1039-L1052 | Método de lógica interna del módulo. |
| `func _procesar_especial_wyrm_magma(delta: float) -> void:` | L1053-L1062 | Método de lógica interna del módulo. |
| `func _procesar_persecucion_wyrm_magma(delta: float) -> void:` | L1063-L1086 | Método de lógica interna del módulo. |
| `func escupir_bola_lava_wyrm(destino_suelo: Vector3) -> WyrmLavaBallProjectile:` | L1087-L1109 | [nodos(.name)="WyrmLavaBall_%d"] |
| `func _procesar_especial_reaper(delta: float) -> void:` | L1110-L1131 | Método de lógica interna del módulo. |
| `func _procesar_persecucion_reaper(delta: float) -> void:` | L1132-L1159 | Método de lógica interna del módulo. |
| `func _emitir_soporte_oscuro_reaper() -> void:` | L1160-L1178 | Método de lógica interna del módulo. |
| `func lanzar_calavera_explosiva_reaper(objetivo_mundo: Vector3) -> ExplosiveSkullProjectile:` | L1179-L1205 | [nodos(.name)="ReaperExplosiveSkull_%d"] |
| `func teletransportar_humo_negro_hacia_jugador(jugador: Node3D) -> BlackSmokeVFX:` | L1206-L1243 | Método de lógica interna del módulo. |
| `func _crear_vfx_humo_negro(posicion_mundo: Vector3) -> BlackSmokeVFX:` | L1244-L1254 | [nodos(.name)="ReaperBlackSmokeVFX"] |
| `func _obtener_contenedor_proyectiles() -> Node:` | L1255-L1265 | Método de lógica interna del módulo. |
| `func _construir_silueta_volcan() -> void:` | L1266-L1400 | [nodos(.name)="MagmaCrabCarapaceMesh", "MagmaCrabPincerL", "SkeletonSkullMesh", "SkeletonWeaponMesh"] |
| `func _crear_material_volcan(color: Color, rugosidad: float, sin_sombreado: bool) -> StandardMaterial3D:` | L1401-L1408 | Método de lógica interna del módulo. |

#### `class BoneProjectile extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = ESQUELETO_VELOCIDAD_HUESO
var dano_impacto: float = 22.0
var emisor: Node3D = null
var tiempo_vida: float = 4.5
var _impactado: bool = false
var _malla_hueso: MeshInstance3D = null
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L60-L83 | [nodos(.name)="ThrownBoneMesh"] |
| `func _physics_process(delta: float) -> void:` | L84-L94 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L95-L110 | Método de lógica interna del módulo. |

#### `class LavaPoolHazard extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var radio_charco: float = WYRM_RADIO_CHARCO_ARDIENTE
var duracion_restante: float = WYRM_DURACION_CHARCO_ARDIENTE
var dps_fuego: float = WYRM_DPS_CHARCO_ARDIENTE
var emisor: Node3D = null
var _acumulador_tick: float = 0.0
```

**Catálogo completo de métodos (2 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L118-L139 | [nodos(.name)="WyrmLavaPuddleMesh"] |
| `func _physics_process(delta: float) -> void:` | L140-L163 | Método de lógica interna del módulo. |

#### `class WyrmLavaBallProjectile extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var posicion_origen: Vector3 = Vector3.ZERO
var posicion_destino: Vector3 = Vector3.ZERO
var dano_impacto: float = 45.0
var es_ataque_pesado: bool = true
var duracion_vuelo_total: float = 0.65
var emisor: Node3D = null
var _tiempo_vuelo: float = 0.0
var _impactado: bool = false
```

**Catálogo completo de métodos (4 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L175-L206 | [nodos(.name)="WyrmLavaBallMesh"] |
| `func _physics_process(delta: float) -> void:` | L207-L217 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L218-L225 | Método de lógica interna del módulo. |
| `func detonar_bola_lava() -> LavaPoolHazard:` | L226-L259 | [nodos(.name)="WyrmLavaPool_%d"] |

#### `class ExplosiveSkullProjectile extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = REAPER_VELOCIDAD_CALAVERA
var dano_explosion: float = 50.0
var radio_explosion: float = REAPER_RADIO_EXPLOSION_CALAVERA
var es_ataque_pesado: bool = true
var distancia_maxima: float = 16.0
var emisor: Node3D = null
var _distancia_recorrida: float = 0.0
var _detonada: bool = false
```

**Catálogo completo de métodos (4 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L272-L295 | [nodos(.name)="ExplosiveSkullMesh"] |
| `func _physics_process(delta: float) -> void:` | L296-L304 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L305-L312 | Método de lógica interna del módulo. |
| `func detonar_calavera() -> bool:` | L313-L334 | Método de lógica interna del módulo. |

#### `class BlackSmokeVFX extends Node3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var duracion_total: float = 0.55
var _tiempo_restante: float = 0.55
var _material_humo: StandardMaterial3D = null
var _nubes: Array[MeshInstance3D] = []
```

**Catálogo completo de métodos (2 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L341-L368 | [nodos(.name)="SmokePuff_%d"] |
| `func _process(delta: float) -> void:` | L369-L384 | Método de lógica interna del módulo. |

#### `class BonePileStructure extends StaticBody3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var stats_pila: EnemyStats = null
var salud_maxima: float = PILA_VIDA_BASE
var salud_actual: float = PILA_VIDA_BASE
var multiplicador_dificultad: float = 1.0
var reduccion_defensa_pct: float = 0.0
var tiempo_debuff_defensa: float = 0.0
var vulnerabilidad_proximo_golpe: float = 0.0
var _destruida: bool = false
var _temporizador_aura: float = 0.10
var _temporizador_spawn: float = PILA_INTERVALO_SPAWN_ESQUELETO
var _malla_calavera_cima: MeshInstance3D = null
```

**Catálogo completo de métodos (22 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func configurar_pila(mult_dificultad: float) -> void:` | L400-L421 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L422-L436 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L437-L458 | Método de lógica interna del módulo. |
| `func es_inmune_a_lava() -> bool:` | L459-L461 | Método de lógica interna del módulo. |
| `func obtener_enemy_stats() -> EnemyStats:` | L462-L464 | Método de lógica interna del módulo. |
| `func obtener_salud_actual() -> float:` | L465-L467 | Método de lógica interna del módulo. |
| `func obtener_salud_maxima() -> float:` | L468-L470 | Método de lógica interna del módulo. |
| `func esta_muerto_enemigo() -> bool:` | L471-L473 | Método de lógica interna del módulo. |
| `func esta_en_ventana_parry() -> bool:` | L474-L476 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, _tipo_ataque: Variant = "normal", _atacante: Variant = null) -> void:` | L478-L497 | [emite=SignalBus.dano_infligido] |
| `func aplicar_stun(_duracion: float) -> void:` | L499-L501 | Método de lógica interna del módulo. |
| `func aplicar_debuff_defensa(reduccion_pct: float, duracion: float) -> void:` | L502-L507 | Método de lógica interna del módulo. |
| `func aplicar_debuff_dano(_reduccion_pct: float, _duracion: float) -> void:` | L509-L511 | Método de lógica interna del módulo. |
| `func aplicar_debilitar(reduccion_pct: float, duracion: float) -> void:` | L512-L514 | Método de lógica interna del módulo. |
| `func aplicar_vulnerabilidad_proximo_golpe(bonus_pct: float) -> void:` | L515-L517 | Método de lógica interna del módulo. |
| `func aplicar_buff_aliado(_bonus_pct: float, _duracion: float) -> void:` | L519-L521 | Método de lógica interna del módulo. |
| `func notificar_agarre(_agarrado: bool) -> void:` | L523-L525 | Método de lógica interna del módulo. |
| `func perder_rastro_jugador(_duracion: float = 5.0) -> void:` | L527-L529 | Método de lógica interna del módulo. |
| `func _emitir_aura_esqueletos_cercanos() -> void:` | L530-L555 | Método de lógica interna del módulo. |
| `func _intentar_generar_esqueleto_refuerzo() -> Node3D:` | L556-L616 | Método de lógica interna del módulo. |
| `func _destruir_pila() -> void:` | L617-L627 | [emite=SignalBus.enemigo_eliminado] |
| `func _construir_geometria_pila() -> void:` | L628-L668 | [nodos(.name)="BoneMoundMesh", "BonePileBeaconSkullMesh"] |

### `scenes/enemies/BossDragon.gd` (Jefe Ronda 10 Bosque: Dragón Escupefuego)

- **Declaración:** `class_name BossDragon` · `extends EnemyBase` (`488` líneas totales)

**Enums:**
```gdscript
enum FaseDragon {
	VUELO,
	TIERRA,
}
```

**Constantes:**
```gdscript
const DURACION_FASE_VUELO: float = 20.0
const DURACION_FASE_TIERRA: float = 8.0
const ALTURA_VUELO_M: float = 6.5
const VELOCIDAD_VUELO_PASADA: float = 14.0
const VELOCIDAD_ASCENSO_Y: float = 11.0
const LONGITUD_SEMIPASADA_M: float = 20.0
const INTERVALO_FUEGO_PASADA: float = 0.45
const RADIO_ZONA_FUEGO_M: float = 3.2
const DURACION_ZONA_QUEMADA_S: float = 3.5
const INTERVALO_TICK_QUEMADURA_SUELO: float = 0.50
const RADIO_BARRIDO_FISICO_TIERRA: float = 3.6
const LIMITE_ARENA_DRAGON_XZ: float = 42.0
const ALTURA_MIN_DRAGON_Y: float = 0.0
const ALTURA_MAX_DRAGON_Y: float = 12.0
const DISTANCIA_MAX_AL_JUGADOR_M: float = 34.0
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var iniciar_en_vuelo: bool = true
var fase_actual: FaseDragon = FaseDragon.VUELO
var tiempo_restante_fase: float = DURACION_FASE_VUELO
var _altura_suelo_base: float = 0.0
var _destino_pasada_xz: Vector3 = Vector3.ZERO
var _direccion_pasada_xz: Vector3 = Vector3.FORWARD
var _direccion_pasada: Vector3 = Vector3.FORWARD
var _pasada_activa: bool = false
var _temporizador_fuego_vuelo: float = 0.0
var _tiempo_aleteo: float = 0.0
var _ala_izquierda: Node3D = null
var _ala_derecha: Node3D = null
var _modelo_dragon_construido: bool = false
```

**Catálogo completo de métodos (17 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L134-L145 | Método de lógica interna del módulo. |
| `func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:` | L146-L152 | Método de lógica interna del módulo. |
| `func _usar_ia_terrestre_estandar() -> bool:` | L153-L156 | Método de lógica interna del módulo. |
| `func notificar_agarre(_agarrado: bool) -> void:` | L157-L161 | Método de lógica interna del módulo. |
| `func entrar_fase_vuelo() -> void:` | L162-L171 | Método de lógica interna del módulo. |
| `func entrar_fase_tierra() -> void:` | L172-L199 | Método de lógica interna del módulo. |
| `func _al_configurar_ascension_jefe(_ciclo: int) -> void:` | L200-L205 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L206-L211 | Método de lógica interna del módulo. |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L212-L232 | Método de lógica interna del módulo. |
| `func _aplicar_confinamiento_arena_dragon(delta: float = 0.016) -> void:` | L233-L281 | Método de lógica interna del módulo. |
| `func _procesar_vuelo_y_aliento(delta: float) -> void:` | L282-L325 | Método de lógica interna del módulo. |
| `func _preparar_siguiente_pasada_recta() -> void:` | L326-L345 | Método de lógica interna del módulo. |
| `func _crear_zona_fuego_bajo_trayectoria() -> void:` | L346-L361 | Método de lógica interna del módulo. |
| `func _crear_zona_fuego_adicional_offset(offset_dist: float) -> void:` | L362-L375 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_especial() -> void:` | L376-L410 | Método de lógica interna del módulo. |
| `func _animar_aleteo(delta: float) -> void:` | L411-L419 | Método de lógica interna del módulo. |
| `func _construir_silueta_dragon() -> void:` | L420-L488 | [nodos(.name)="DragonSnoutMesh", "DragonTailMesh", "LeftWingPivot", "LeftWingMesh"] |

#### `class ZonaFuegoDragon extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var dano_base_fuego: float = 50.0
var radio_zona: float = 3.2
var duracion_restante: float = 3.5
var dragon_emisor: Node3D = null
var _acumulador_tick: float = 0.0
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L35-L59 | [nodos(.name)="DragonScorchMesh"] |
| `func _physics_process(delta: float) -> void:` | L60-L70 | Método de lógica interna del módulo. |
| `func _aplicar_dano_en_radio(cantidad_dano: float) -> void:` | L71-L115 | Método de lógica interna del módulo. |

### `scenes/enemies/BossIceGolem.gd` (Jefe Ronda 10 Montaña: Gólem de Hielo)

- **Declaración:** `class_name BossIceGolem` · `extends EnemyBase` (`847` líneas totales)

**Constantes:**
```gdscript
const CANTIDAD_ESPINAS_GOLPE: int = 4
const LONGITUD_LINEA_ESPINAS_M: float = 8.0
const RADIO_IMPACTO_ESPINA_M: float = 1.65
const DURACION_ESPINA_ACTIVA_S: float = 1.35
const INTERVALO_ROCA_HIELO_S: float = 9.0
const DISTANCIA_MIN_LANZAR_ROCA_M: float = 5.0
const RADIO_IMPACTO_ROCA_M: float = 3.5
const VELOCIDAD_VUELO_ROCA_M_S: float = 16.0
const ALTURA_ARCO_ROCA_M: float = 4.2
const RADIO_CHARCO_RESBALADIZO_M: float = 4.0
const DURACION_CHARCO_RESBALADIZO_S: float = 10.0
const VELOCIDAD_MIN_RESBALON_CHARCO: float = 4.6
const COOLDOWN_LANZAR_UNIDAD_S: float = 11.0
const RADIO_AGARRE_UNIDAD_MENOR_M: float = 4.5
const VELOCIDAD_UNIDAD_ARROJADA_M_S: float = 18.0
const RADIO_IMPACTO_UNIDAD_ARROJADA_M: float = 2.6
const INTERVALO_EMBESTIDA_ROCA_S: float = 14.0
const DURACION_EMBESTIDA_ROCA_S: float = 3.5
const VELOCIDAD_EMBESTIDA_ROCA_M_S: float = 15.0
const RADIO_ARROLLAMIENTO_EMBESTIDA_M: float = 2.6
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var en_forma_roca_rodante: bool = false
var tiempo_restante_embestida: float = 0.0
var direccion_embestida_xz: Vector3 = Vector3.FORWARD
var temporizador_roca_hielo: float = INTERVALO_ROCA_HIELO_S
var cooldown_lanzar_unidad: float = COOLDOWN_LANZAR_UNIDAD_S
var temporizador_embestida_roca: float = INTERVALO_EMBESTIDA_ROCA_S
var _altura_suelo_referencia: float = 0.0
var _malla_roca_rodante: MeshInstance3D = null
var _pivote_torso_humanoide: Node3D = null
var _objetivos_arrollados_embestida: Dictionary = {}
var _silueta_golem_construida: bool = false
```

**Catálogo completo de métodos (18 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L426-L432 | Método de lógica interna del módulo. |
| `func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:` | L433-L437 | Método de lógica interna del módulo. |
| `func _usar_ia_terrestre_estandar() -> bool:` | L438-L441 | Método de lógica interna del módulo. |
| `func _obtener_duracion_destello_parry() -> float:` | L442-L445 | Método de lógica interna del módulo. |
| `func notificar_agarre(_agarrado: bool) -> void:` | L447-L451 | Método de lógica interna del módulo. |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L452-L507 | Método de lógica interna del módulo. |
| `func _ejecutar_ataque_especial() -> void:` | L508-L516 | Método de lógica interna del módulo. |
| `func generar_hilera_espinas_hielo() -> Array[IceSpikeHazard]:` | L517-L560 | [nodos(.name)="IceSpikeHazard_%d_%d_%d"] |
| `func _al_configurar_ascension_jefe(_ciclo: int) -> void:` | L561-L566 | Método de lógica interna del módulo. |
| `func lanzar_roca_gigante_hacia(destino_suelo: Vector3) -> GiantIceRockProjectile:` | L567-L588 | [nodos(.name)="GiantIceRock_%d"] |
| `func lanzar_unidad_menor_hacia_jugador(unidad: Node3D, destino_suelo: Vector3) -> UnidadArrojadaGolemProjectile:` | L589-L617 | [nodos(.name)="ThrownMinion_%d"] |
| `func iniciar_embestida_rodatoria(direccion_objetivo: Vector3 = Vector3.ZERO) -> void:` | L618-L656 | Método de lógica interna del módulo. |
| `func finalizar_embestida_rodatoria() -> void:` | L657-L673 | Método de lógica interna del módulo. |
| `func _procesar_embestida_rodatoria(delta: float) -> void:` | L674-L701 | Método de lógica interna del módulo. |
| `func _aplicar_dano_arrollamiento_embestida() -> void:` | L702-L736 | Método de lógica interna del módulo. |
| `func _buscar_unidad_menor_cercana(radio_max: float) -> Node3D:` | L737-L771 | Método de lógica interna del módulo. |
| `func _obtener_contenedor_efectos_mundo() -> Node:` | L772-L778 | Método de lógica interna del módulo. |
| `func _construir_silueta_golem_hielo() -> void:` | L779-L847 | [nodos(.name)="IceGolemLimbsRoot", "GolemPauldronL", "GolemArmL", "GolemFrostCrownMesh"] |

#### `class IceSpikeHazard extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var dano_espina: float = 55.0
var radio_impacto: float = RADIO_IMPACTO_ESPINA_M
var duracion_restante: float = DURACION_ESPINA_ACTIVA_S
var emisor: Node3D = null
var registro_golpeados_rafaga: Dictionary = {}
var _malla_espina: MeshInstance3D = null
var _progreso_emergencia: float = 0.0
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L41-L71 | [nodos(.name)="IceSpikeMesh"] |
| `func _physics_process(delta: float) -> void:` | L72-L84 | Método de lógica interna del módulo. |
| `func _aplicar_dano_emergente() -> void:` | L85-L117 | Método de lógica interna del módulo. |

#### `class SlipperyWaterPuddle extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var radio_charco: float = RADIO_CHARCO_RESBALADIZO_M
var duracion_restante: float = DURACION_CHARCO_RESBALADIZO_S
var _velocidades_previas_xz: Dictionary = {}
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L123-L152 | [nodos(.name)="SlipperyPuddleMesh"] |
| `func _physics_process(delta: float) -> void:` | L153-L178 | Método de lógica interna del módulo. |
| `func aplicar_deslizamiento_a_cuerpo(cuerpo: CharacterBody3D, delta: float) -> void:` | L179-L215 | Método de lógica interna del módulo. |

#### `class GiantIceRockProjectile extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var posicion_origen: Vector3 = Vector3.ZERO
var posicion_destino: Vector3 = Vector3.ZERO
var dano_impacto: float = 55.0
var radio_impacto: float = RADIO_IMPACTO_ROCA_M
var duracion_vuelo_total: float = 0.85
var emisor: Node3D = null
var _tiempo_vuelo: float = 0.0
var _impactado: bool = false
var _malla_roca: MeshInstance3D = null
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L228-L258 | [nodos(.name)="GiantIceRockMesh"] |
| `func _physics_process(delta: float) -> void:` | L259-L275 | Método de lógica interna del módulo. |
| `func detonar_en_suelo() -> SlipperyWaterPuddle:` | L276-L321 | [nodos(.name)="SlipperyWaterPuddle_%d"] |

#### `class UnidadArrojadaGolemProjectile extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var unidad_arrojada: Node3D = null
var posicion_origen: Vector3 = Vector3.ZERO
var posicion_destino: Vector3 = Vector3.ZERO
var dano_impacto: float = 55.0
var duracion_vuelo_total: float = 0.65
var emisor: Node3D = null
var _tiempo_vuelo: float = 0.0
var _impactado: bool = false
```

**Catálogo completo de métodos (4 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L333-L349 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L350-L365 | Método de lógica interna del módulo. |
| `func _on_body_entered(body: Node3D) -> void:` | L366-L371 | Método de lógica interna del módulo. |
| `func resolver_choque_unidad() -> void:` | L372-L410 | Método de lógica interna del módulo. |

### `scenes/enemies/BossSkeletalSerpent.gd` (Jefe Ronda 10 Volcán: Serpiente Esquelética)

- **Declaración:** `class_name BossSkeletalSerpent` · `extends EnemyBase` (`761` líneas totales)

**Enums:**
```gdscript
enum FaseSerpiente {
	EMERGIDA_DISPARANDO,
	EMBISTIENDO_MORDIDA,
	ATURDIDA_EN_PLATAFORMA,
	NADANDO_BAJO_LAVA,
}
```

**Constantes:**
```gdscript
const DURACION_FASE_DISPAROS_S: float = 4.2
const INTERVALO_BOLA_FUEGO_S: float = 1.15
const RAFAGA_BOLAS_POR_FASE: int = 3
const VELOCIDAD_BOLA_FUEGO: float = 21.0
const RADIO_IMPACTO_MORDIDA_M: float = 3.2
const RADIO_ALCANCE_PARRY_SERPIENTE_M: float = 5.2
const DURACION_ATURDIDA_PLATAFORMA_S: float = 6.0
const UMBRAL_DANO_ROTURA_ATURDIDA_PCT: float = 0.22
const DURACION_NADANDO_BAJO_LAVA_S: float = 7.0
const DURACION_AVISO_ROJO_PLATAFORMA_S: float = 1.5
const VELOCIDAD_NADO_SUBMARINO: float = 9.5
const RADIO_COLAPSO_PLATAFORMA_M: float = 5.2
const DANO_LAVA_COLAPSO_MINIMO: float = 260.0
const IMPULSO_ERUPCION_JUGADOR_Y: float = 9.0
const ALTURA_EMERGIDA_OFFSET_Y: float = 0.55
const ALTURA_ATURDIDA_OFFSET_Y: float = 0.15
const ALTURA_SUMERGIDA_LAVA_Y: float = -1.85
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var fase_actual: FaseSerpiente = FaseSerpiente.EMERGIDA_DISPARANDO
var es_resistente_al_calor: bool = true
var tiempo_fase_restante: float = DURACION_FASE_DISPAROS_S
var temporizador_rafaga_fuego: float = 0.65
var bolas_restantes_en_fase: int = RAFAGA_BOLAS_POR_FASE
var tiempo_ventana_mordida: float = 0.0
var punto_impacto_mordida: Vector3 = Vector3.ZERO
var plataforma_mordida_actual: Node3D = null
var dano_recibido_en_aturdimiento: float = 0.0
var plataforma_objetivo_submarina: Node3D = null
var aviso_rojo_submarino_emitido: bool = false
var _altura_plataforma_referencia: float = 0.0
var _pivote_mandibula_craneo: Node3D = null
var _pivote_columna_costillas: Node3D = null
var _silueta_serpiente_construida: bool = false
```

**Catálogo completo de métodos (27 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L144-L152 | Método de lógica interna del módulo. |
| `func establecer_posicion_spawn(posicion_mundo: Vector3) -> void:` | L153-L159 | Método de lógica interna del módulo. |
| `func es_inmune_a_lava() -> bool:` | L160-L163 | Método de lógica interna del módulo. |
| `func _usar_ia_terrestre_estandar() -> bool:` | L164-L167 | Método de lógica interna del módulo. |
| `func _obtener_duracion_destello_parry() -> float:` | L168-L171 | Método de lógica interna del módulo. |
| `func notificar_agarre(_agarrado: bool) -> void:` | L173-L177 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, tipo_ataque: String = "normal", atacante: Node = null) -> void:` | L178-L202 | Método de lógica interna del módulo. |
| `func _procesar_comportamiento_especial(delta: float) -> void:` | L203-L221 | Método de lógica interna del módulo. |
| `func entrar_emergida_disparando() -> void:` | L222-L238 | Método de lógica interna del módulo. |
| `func _procesar_fase_emergida_disparando(delta: float) -> void:` | L239-L274 | Método de lógica interna del módulo. |
| `func disparar_bola_fuego_serpiente(destino: Vector3) -> SerpentFireballProjectile:` | L275-L297 | Método de lógica interna del módulo. |
| `func iniciar_embestida_mordida(plataforma_objetivo: Node3D = null, punto_mordida_forzado: Vector3 = Vector3.INF) -> void:` | L298-L338 | Método de lógica interna del módulo. |
| `func _procesar_fase_embistiendo_mordida(delta: float) -> void:` | L339-L352 | Método de lógica interna del módulo. |
| `func _intentar_parry_contra_mordida(jugador: Node3D) -> bool:` | L353-L379 | Método de lógica interna del módulo. |
| `func resolver_mordida_en_plataforma(fallo_forzado: bool = false) -> bool:` | L380-L411 | Método de lógica interna del módulo. |
| `func entrar_aturdida_en_plataforma(plataforma: Node3D = null) -> void:` | L412-L440 | Método de lógica interna del módulo. |
| `func _al_configurar_ascension_jefe(_ciclo: int) -> void:` | L441-L446 | Método de lógica interna del módulo. |
| `func _procesar_fase_aturdida_en_plataforma(delta: float) -> void:` | L447-L457 | Método de lógica interna del módulo. |
| `func _romper_plataforma_bajo_serpiente_y_sumergirse() -> void:` | L458-L477 | Método de lógica interna del módulo. |
| `func entrar_nadando_bajo_lava() -> void:` | L478-L494 | Método de lógica interna del módulo. |
| `func _procesar_fase_nadando_bajo_lava(delta: float) -> void:` | L495-L535 | Método de lógica interna del módulo. |
| `func emerger_destruyendo_plataforma(plataforma: Node3D) -> int:` | L536-L578 | Método de lógica interna del módulo. |
| `func _hundir_enemigos_no_resistentes_sobre_plataforma(centro_plataforma: Vector3, radio_plataforma: float) -> int:` | L579-L609 | Método de lógica interna del módulo. |
| `func _buscar_plataforma_destructible_objetivo(jugador: Node3D) -> Node3D:` | L610-L635 | Método de lógica interna del módulo. |
| `func _obtener_contenedor_efectos_mundo() -> Node:` | L636-L645 | Método de lógica interna del módulo. |
| `func _construir_silueta_serpiente_esqueletica() -> void:` | L646-L752 | [nodos(.name)="SerpentSkullJawRoot", "SkullUpperMesh", "SkullLowerJawMesh", "SerpentFang_%s"] |
| `func _crear_material_serpiente(color: Color, rugosidad: float, metalico: float, sin_sombreado: bool) -> StandardMaterial3D:` | L753-L761 | Método de lógica interna del módulo. |

#### `class SerpentFireballProjectile extends Area3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var direccion_vuelo: Vector3 = Vector3.FORWARD
var velocidad_lineal: float = VELOCIDAD_BOLA_FUEGO
var dano_impacto: float = 65.0
var es_ataque_pesado: bool = true
var emisor: Node3D = null
var tiempo_vida: float = 4.5
var _impactado: bool = false
var _nucleo_visual: MeshInstance3D = null
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L45-L87 | [nodos(.name)="SerpentFireballMesh", "SerpentFireballCoreMesh"] |
| `func _physics_process(delta: float) -> void:` | L88-L100 | Método de lógica interna del módulo. |
| `func _on_body_entered(cuerpo: Node3D) -> void:` | L101-L122 | Método de lógica interna del módulo. |


---

## Sección 7: Niveles, Generación Procedural 3x3, Oleadas, Altares, Recursos y Museo (`res://scenes/levels/`)

### `scenes/levels/ProceduralMapBuilder.gd` (Constructor procedural de mapas 3x3 (108x108 m))

- **Declaración:** `class_name ProceduralMapBuilder` · `extends Node3D` (`4313` líneas totales)

**Constantes:**
```gdscript
const TAMANO_TOTAL_MAPA: float = 108.0
const TAMANO_CELDA: float = 36.0
const CANTIDAD_FILAS: int = 3
const CANTIDAD_COLUMNAS: int = 3
const ANCHO_CAMINO_CONEXION: float = 6.0
const LIMITE_MURO_PERIMETRAL: float = 54.0
const ALTURA_MURO_PERIMETRAL: float = 6.0
const PRESETS_PARED_BORDE: Dictionary = {
	"Bosque": [
		"cascada_bosque_acantilado",
		"cueva_acantilado_bosque",
		"mina_excavada_bosque",
		"mirador_abismo_bosque",
	],
	"Montanas": [
		"cascada_hielo_acantilado",
		"cueva_acantilado_montana",
		"mina_abandonada",
		"mirador_abismo_montana",
	],
	"Volcan": [
		"cascada_lava_acantilado",
		"cueva_acantilado_volcan",
		"mina_magmatica_volcan",
		"mirador_abismo_volcan",
	],
}
const PRESETS_INTERIORES: Dictionary = {
	"Bosque": [
		"bosque_denso_arboles",
		"pantano_agua_lenta",
		"ruinas_antiguas",
		"claros_arbustos",
		"campamento_goblin",
		"laberinto_setos",
		"colina_vigia",
		"cementerio_olvidado",
		"arboleda_savia_dorada",
		"circulo_druida_monolitos",
		"barranco_troncos_caidos",
		"santuario_hongos_gigantes",
	],
	"Montanas": [
		"glaciar_resbaladizo",
		"desfiladero_rocoso",
		"cantera_enanos",
		"cumbre_nevada",
		"caverna_cristales",
		"puente_hielo",
		"fortaleza_montanesa",
		"meseta_ventisca",
		"bastion_runas_heladas",
		"grieta_estalagmitas",
		"campamento_minero_norte",
		"forja_abandonada",
	],
	"Volcan": [
		"rio_lava_activo",
		"campo_geiseres",
		"altar_obsidiana",
		"ruinas_calcinadas",
		"crater_magmatico",
		"laberinto_basalto",
		"foso_cenizas",
		"puente_roca_fundida",
		"forja_demonio_antiguo",
		"pilares_piiroclasticos",
		"caldera_azufre",
		"cripta_reaper_huesos",
	],
}
const PRESETS_BOSQUE: Array[String] = [
	"cascada_bosque_acantilado",
	"cueva_acantilado_bosque",
	"mina_excavada_bosque",
	"mirador_abismo_bosque",
	"bosque_denso_arboles",
	"pantano_agua_lenta",
	"ruinas_antiguas",
	"claros_arbustos",
	"campamento_goblin",
	"laberinto_setos",
	"colina_vigia",
	"cementerio_olvidado",
	"arboleda_savia_dorada",
	"circulo_druida_monolitos",
	"barranco_troncos_caidos",
	"santuario_hongos_gigantes",
]
const PRESETS_MONTANAS: Array[String] = [
	"cascada_hielo_acantilado",
	"cueva_acantilado_montana",
	"mina_abandonada",
	"mirador_abismo_montana",
	"glaciar_resbaladizo",
	"desfiladero_rocoso",
	"cantera_enanos",
	"cumbre_nevada",
	"caverna_cristales",
	"puente_hielo",
	"fortaleza_montanesa",
	"meseta_ventisca",
	"bastion_runas_heladas",
	"grieta_estalagmitas",
	"campamento_minero_norte",
	"forja_abandonada",
]
const PRESETS_VOLCAN: Array[String] = [
	"cascada_lava_acantilado",
	"cueva_acantilado_volcan",
	"mina_magmatica_volcan",
	"mirador_abismo_volcan",
	"rio_lava_activo",
	"campo_geiseres",
	"altar_obsidiana",
	"ruinas_calcinadas",
	"crater_magmatico",
	"laberinto_basalto",
	"foso_cenizas",
	"puente_roca_fundida",
	"forja_demonio_antiguo",
	"pilares_piiroclasticos",
	"caldera_azufre",
	"cripta_reaper_huesos",
]
const PRESETS_POR_BIOMA: Dictionary = {
	"Bosque": PRESETS_BOSQUE,
	"Montanas": PRESETS_MONTANAS,
	"Volcan": PRESETS_VOLCAN,
}
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export_enum("Bosque", "Montanas", "Volcan") var bioma_mapa: String = "Bosque"
@export var semilla_mapa: int = 0
var presets_activos: Array[String] = []
var puntos_spawn_enemigos: Array[Vector3] = []
var puntos_geiseres_volcan: Array[Vector3] = []
var datos_celdas: Array[Dictionary] = []
var _zonas_ocupadas: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _contenedor_terreno: Node3D = null
var _contenedor_muros: Node3D = null
var _contenedor_obstaculos: Node3D = null
var _contenedor_caminos: Node3D = null
var _materiales_bioma: Dictionary = {}
var _variante_plaza_central: int = 0
```

**Catálogo completo de métodos (71 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func obtener_variante_plaza_central() -> int:` | L432-L435 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L436-L440 | Método de lógica interna del módulo. |
| `func generar_mapa_procedural(bioma: String, semilla: int = 0) -> Dictionary:` | L441-L487 | [nodos(.name)="TerrainContainer", "RoadsContainer", "ObstaclesContainer", "PerimeterWallsContainer"] |
| `func obtener_punto_aleatorio_transitable(distancia_minima_centro: float = 7.5) -> Vector3:` | L488-L510 | Método de lógica interna del módulo. |
| `func obtener_puntos_spawn_enemigos() -> Array[Vector3]:` | L511-L514 | Método de lógica interna del módulo. |
| `func obtener_puntos_geiseres_volcan() -> Array[Vector3]:` | L515-L518 | Método de lógica interna del módulo. |
| `func obtener_presets_activos() -> Array[String]:` | L519-L522 | Método de lógica interna del módulo. |
| `func get_presets_activos() -> Array[String]:` | L523-L526 | Método de lógica interna del módulo. |
| `func _limpiar_mapa_existente() -> void:` | L527-L537 | Método de lógica interna del módulo. |
| `func obtener_zonas_ocupadas() -> Array[Dictionary]:` | L538-L541 | Método de lógica interna del módulo. |
| `func _registrar_zona_ocupada(pos_global_xz: Vector2, radio: float, tipo: String = "estructura") -> void:` | L542-L550 | Método de lógica interna del módulo. |
| `func _registrar_corredor_ocupado(inicio_xz: Vector2, fin_xz: Vector2, ancho_medio: float, tipo: String = "corredor") -> void:` | L551-L561 | Método de lógica interna del módulo. |
| `func _punto_libre_en_mapa(pos_global_xz: Vector2, radio_prop: float, margen_extra: float = 0.5) -> bool:` | L562-L588 | Método de lógica interna del módulo. |
| `func _crear_materiales_bioma(bioma: String) -> void:` | L589-L793 | Método de lógica interna del módulo. |
| `func es_preset_dependiente_de_pared(preset_id: String) -> bool:` | L794-L801 | Método de lógica interna del módulo. |
| `func _seleccionar_presets_bioma(bioma: String) -> void:` | L802-L830 | Método de lógica interna del módulo. |
| `func _calcular_rotacion_logica_celda(col: int, fila: int, es_preset_pared: bool) -> float:` | L831-L846 | Método de lógica interna del módulo. |
| `func _construir_suelo_y_caminos() -> void:` | L847-L853 | Método de lógica interna del módulo. |
| `func _construir_suelo_y_caminos_estandar() -> void:` | L854-L894 | [nodos(.name)="FloorStaticBody", "FloorCollision", "FloorMesh", "CentralPlazaPaving"] |
| `func _construir_suelo_y_lava_volcan() -> void:` | L895-L1006 | [nodos(.name)="VolcanoUndergroundLavaSea", "VolcanoWindingMagmaStreams", "VolcanoLavaVeinsGrid", "VolcanoLavaHazardFloor"] |
| `func _construir_sendero_celda(padre_celda: Node3D, tipo: int, _preset_id: String) -> void:` | L1007-L1098 | [nodos(.name)="CellPath_Ring", "CellPath_S_%d", "CellPath_Plaza", "CellPath_Fork"] |
| `func _construir_muros_perimetrales() -> void:` | L1099-L1133 | Método de lógica interna del módulo. |
| `func _crear_segmento_muro(pos: Vector3, tam: Vector3, mat: Material, nom: String) -> void:` | L1134-L1155 | [nodos(.name)=nom] |
| `func _construir_celdas_y_obstaculos() -> void:` | L1156-L1208 | [nodos(.name)="Cell_%d_%d_%s"] |
| `func _construir_islas_roca_volcan(padre_celda: Node3D, _col: int, _fila: int) -> void:` | L1209-L1264 | [nodos(.name)="VolcanoBasaltSubIsland_%d"] |
| `func _generar_parches_suelo_celda(padre_celda: Node3D, es_centro: bool) -> void:` | L1265-L1303 | Método de lógica interna del módulo. |
| `func _construir_colina_natural_transitable(padre: Node, centro: Vector3, radio_base: float, altura: float, mat_suelo: Material, mat_roca: Material) -> StaticBody3D:` | L1304-L1412 | [nodos(.name)="NaturalWalkableHill", "HillTier1", "HillCol1", "HillTier2"] |
| `func _construir_colina_organica(padre: Node, centro: Vector3, radio_base: float, altura: float, mat_suelo: Material, mat_roca: Material) -> StaticBody3D:` | L1413-L1420 | Método de lógica interna del módulo. |
| `func _construir_pino_multicapa(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mats_hojas: Array[Material]) -> StaticBody3D:` | L1421-L1467 | Método de lógica interna del módulo. |
| `func _construir_roble_antiguo(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mats_hojas: Array[Material]) -> StaticBody3D:` | L1468-L1519 | Método de lógica interna del módulo. |
| `func _construir_arbol_frondoso(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mats_hojas: Array[Material]) -> StaticBody3D:` | L1520-L1523 | Método de lógica interna del módulo. |
| `func _construir_arbol_savia(padre: Node3D, pos: Vector3, escala: float, mat_tronco: Material, mat_savia: Material, mats_hojas: Array[Material]) -> StaticBody3D:` | L1524-L1576 | Método de lógica interna del módulo. |
| `func _construir_aldea_gnomos(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material, mat_hongo_rojo: Material, mat_hongo_blanco: Material, sub_variante: int = 0) -> Node3D:` | L1577-L1631 | Método de lógica interna del módulo. |
| `func _construir_casa_gnomo_individual(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material, mat_hongo_rojo: Material, mat_hongo_blanco: Material, mat_roca: Material, mat_luz_calida: Material) -> StaticBody3D:` | L1632-L1707 | Método de lógica interna del módulo. |
| `func _construir_fogata(padre: Node3D, pos: Vector3, escala: float, mat_roca: Material, mat_fuego: Material) -> void:` | L1708-L1739 | Método de lógica interna del módulo. |
| `func _construir_valla_madera(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material) -> StaticBody3D:` | L1740-L1765 | Método de lógica interna del módulo. |
| `func _construir_ruinas_ancestrales(padre: Node3D, pos: Vector3, escala: float, mat_piedra: Material) -> StaticBody3D:` | L1766-L1863 | [nodos(.name)="AncestralRuinsTemple"] |
| `func _construir_roca_musgosa(padre: Node3D, pos: Vector3, escala: float, mat_roca: Material, mat_musgo: Material) -> StaticBody3D:` | L1864-L1907 | Método de lógica interna del módulo. |
| `func _construir_tronco_caido(padre: Node3D, pos: Vector3, escala: float, mat_madera: Material, mat_hongo_blanco: Material) -> StaticBody3D:` | L1908-L1950 | Método de lógica interna del módulo. |
| `func _construir_laguito_con_puente(padre: Node3D, pos: Vector3, radio: float, mat_agua: Material, mat_madera: Material, mat_roca: Material) -> Node3D:` | L1951-L2027 | [nodos(.name)="WoodenPondBridge"] |
| `func _construir_cueva_organica_acantilado(padre: Node3D, pos: Vector3, escala: float = 1.0, bioma: String = "") -> StaticBody3D:` | L2028-L2187 | [nodos(.name)="OrganicCliffCave", "AbyssalDepthHemisphere", "VaultBoulder_%d", "Stalactite_%d"] |
| `func _construir_cueva_rocosa(padre: Node3D, pos: Vector3, escala: float, _mat_roca: Material) -> StaticBody3D:` | L2188-L2195 | Método de lógica interna del módulo. |
| `func _construir_tramo_rio_helado(padre: Node3D, pos: Vector3, escala: float = 1.0, con_puente: bool = true) -> Node3D:` | L2196-L2293 | [nodos(.name)="FrozenRiverSegment", "IceSurfaceBody", "IceSurfaceZone", "DwarvenStoneBridge"] |
| `func _construir_pino_helado(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L2294-L2358 | [nodos(.name)="FrostedPine"] |
| `func _construir_arbusto_nevado_camuflaje(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L2359-L2395 | [nodos(.name)="SnowCamouflageBush"] |
| `func _construir_estructura_enana_nieve(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:` | L2396-L2530 | [nodos(.name)="DwarvenSnowStructure", "DwarvenMineGate", "DwarvenAnvil", "DwarvenBrazier"] |
| `func _construir_aguja_hielo_glaciar(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L2531-L2587 | [nodos(.name)="GlacierIceSpire"] |
| `func _construir_cascada_congelada(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:` | L2588-L2658 | [nodos(.name)="FrozenWaterfallMonument", "FrozenWaterfallCliff", "FrozenWaterCurtain"] |
| `func _construir_puente_alpino(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:` | L2659-L2724 | [nodos(.name)="AlpineSuspensionBridge", "AlpineBridgeBody"] |
| `func _construir_puente_entre_cumbres(padre: Node3D, pos: Vector3, largo: float = 13.0, ancho: float = 2.8) -> Node3D:` | L2725-L2789 | [nodos(.name)="TwinHillsSummitBridge", "SummitBridgeBody"] |
| `func _construir_atalaya_montana(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L2790-L2858 | [nodos(.name)="HighMountainWatchtower"] |
| `func _construir_arco_glaciar(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L2859-L2909 | [nodos(.name)="GlacierNaturalArch"] |
| `func _construir_plataforma_destructible_volcan(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L2910-L2918 | [nodos(.name)="VolcanoDestructiblePlatform"] |
| `func _construir_canal_lava_con_plataformas(padre: Node3D, pos: Vector3, ancho: float = 6.5, largo: float = 12.0, rot_y: float = 0.0, cant_plataformas: int = 2) -> Node3D:` | L2919-L2994 | [nodos(.name)="LavaRiverChannel", "LavaChannelSurface", "LavaChannelArea"] |
| `func _construir_fosa_lava_y_puentes(padre: Node3D, pos: Vector3, escala: float = 1.0) -> Node3D:` | L2995-L3100 | [nodos(.name)="LavaPitAndBridges", "LavaHazardSurface", "LavaHazardArea", "RockObsidianBridges"] |
| `func _construir_columnas_basalto(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L3101-L3169 | [nodos(.name)="HexagonalBasaltColumns"] |
| `func _construir_osario_gigante_volcan(padre: Node3D, pos: Vector3, escala: float = 1.0) -> StaticBody3D:` | L3170-L3242 | [nodos(.name)="GiantVolcanicOssuary"] |
| `func _registrar_boca_geiser_volcan(padre_celda: Node3D, pos_local: Vector3) -> void:` | L3243-L3277 | [nodos(.name)="LavaGeyserVent"] |
| `func _poblar_vegetacion_suelo_celda(padre_celda: Node3D, cantidad: int, es_centro: bool) -> void:` | L3278-L3420 | Método de lógica interna del módulo. |
| `func _poblar_celda_central(padre_celda: Node3D) -> void:` | L3421-L3628 | [nodos(.name)="CentralMoatDisc", "CentralIslandDisc", "CentralMoatBridge", "CentralMonolith_%d"] |
| `func _construir_arco_ancestral_central(padre: Node3D, pos: Vector3, mat_piedra: Material) -> StaticBody3D:` | L3629-L3668 | Método de lógica interna del módulo. |
| `func _construir_farol_runico(padre: Node3D, pos: Vector3, mat_piedra: Material, mat_luz: Material) -> StaticBody3D:` | L3669-L3706 | Método de lógica interna del módulo. |
| `func _poblar_geometria_preset(padre_celda: Node3D, preset_id: String, sub_variante: int = 0) -> void:` | L3707-L3933 | Método de lógica interna del módulo. |
| `func _poblar_muralla_perimetral_natural() -> void:` | L3934-L3986 | [nodos(.name)="NaturalPerimeterBarrier"] |
| `func _crear_material_color(color: Color, rugosidad: float = 0.88) -> StandardMaterial3D:` | L3987-L3994 | Método de lógica interna del módulo. |
| `func _construir_horizonte_alta_montana(padre: Node3D) -> void:` | L3995-L4068 | [nodos(.name)="ColossalAlpineRange", "ColossalAlpinePeak_%02d", "ColossalPeakBaseMesh", "ColossalPeakSnowCap"] |
| `func _construir_crater_volcan_perimetral(padre: Node3D) -> void:` | L4069-L4183 | [nodos(.name)="ColossalVolcanoCraterRim", "PerimeterLavaMoat", "ColossalCraterWall_%02d", "CraterObsidianRib_%02d"] |
| `func _construir_pico_glaciar_perimetral(padre: Node3D, pos: Vector3, escala: float) -> StaticBody3D:` | L4184-L4226 | [nodos(.name)="GlacierPerimeterPeak"] |
| `func _construir_paredon_caldera_perimetral(padre: Node3D, pos: Vector3, escala: float, con_cascada_lava: bool) -> StaticBody3D:` | L4227-L4274 | [nodos(.name)="VolcanicCalderaWall"] |
| `func _construir_risco_perimetral(padre: Node3D, pos: Vector3, escala: float, mat_roca: Material) -> StaticBody3D:` | L4275-L4300 | Método de lógica interna del módulo. |
| `func _generar_puntos_spawn_enemigos() -> void:` | L4301-L4313 | Método de lógica interna del módulo. |

#### `class PlataformaDestructibleVolcanProc extends StaticBody3D`

**Constantes:**
```gdscript
const SALUD_MAX_PLATAFORMA: float = 120.0
const TIEMPO_TEMBLOR_ANTES_CAER_S: float = 1.10
const TIEMPO_RECONSTRUCCION_S: float = 5.5
const ALTURA_REPOSO_Y: float = 0.28
const ALTURA_HUNDIDA_Y: float = -1.65
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var salud_maxima: float = SALUD_MAX_PLATAFORMA
var salud_actual: float = SALUD_MAX_PLATAFORMA
var destruida: bool = false
var tiempo_reconstruccion_restante: float = 0.0
var tiempo_aviso_rojo_restante: float = 0.0
var _colapsando_por_pisada: bool = false
var _tiempo_para_caer: float = 0.0
var _posicion_base_xz: Vector2 = Vector2.ZERO
var _colision: CollisionShape3D = null
var _malla: MeshInstance3D = null
var _malla_veta: MeshInstance3D = null
var _malla_grieta_1: MeshInstance3D = null
var _malla_grieta_2: MeshInstance3D = null
var _material_roca: StandardMaterial3D = null
var _material_grietas: StandardMaterial3D = null
var _pos_base_malla: Vector3 = Vector3(0.0, 0.0, 0.0)
```

**Catálogo completo de métodos (15 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _init() -> void:` | L182-L184 | Método de lógica interna del módulo. |
| `func _ready() -> void:` | L185-L194 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L195-L198 | Método de lógica interna del módulo. |
| `func configurar_geometria(radio: float = 1.95, altura: float = 0.65, mat_base: Material = null, mat_veta: Material = null) -> void:` | L199-L274 | [nodos(.name)="PlatformRockMesh", "PlatformMagmaRim", "CrackMagmaMesh", "CrackMagmaCrossMesh"] |
| `func _physics_process(delta: float) -> void:` | L275-L316 | Método de lógica interna del módulo. |
| `func esta_destruida() -> bool:` | L317-L319 | Método de lógica interna del módulo. |
| `func obtener_salud_actual() -> float:` | L320-L322 | Método de lógica interna del módulo. |
| `func obtener_salud_maxima() -> float:` | L323-L325 | Método de lógica interna del módulo. |
| `func activar_aviso_temblor_rojo(duracion: float = 1.5) -> void:` | L326-L333 | Método de lógica interna del módulo. |
| `func recibir_dano(cantidad: float, _tipo: Variant = "normal", _atacante: Variant = null) -> void:` | L334-L354 | Método de lógica interna del módulo. |
| `func _colapsar_y_caer_en_lava() -> void:` | L355-L357 | Método de lógica interna del módulo. |
| `func destruir_plataforma() -> void:` | L358-L382 | Método de lógica interna del módulo. |
| `func reconstruir_plataforma() -> void:` | L383-L409 | Método de lógica interna del módulo. |
| `func _on_ronda_iniciada_reconstruir(_ronda: int, _total: int) -> void:` | L410-L413 | Método de lógica interna del módulo. |
| `func _restaurar_apariencia_roca() -> void:` | L414-L423 | Método de lógica interna del módulo. |

### `scenes/levels/WaveManager.gd` (Gestor de oleadas de 10 rondas y anillo de spawn 16-26 m)

**Jerarquía exacta de nodos en `scenes/levels/WaveManager.tscn`:**
```text
WaveManager [Node3D] (script=res://scenes/levels/WaveManager.gd)
├── EnemiesContainer [Node3D]
├── SpawnPointsContainer [Node3D]
```

- **Declaración:** `class_name WaveManager` · `extends Node3D` (`892` líneas totales)

**Constantes:**
```gdscript
const MAX_ENEMIGOS_SIMULTANEOS: int = 16
const TOTAL_RONDAS_INCURSION: int = 10
const CANTIDAD_SPAWNS_ANILLO: int = 8
const RADIO_ANILLO_SPAWN_M: float = 18.0
const TIEMPO_DESCANSO_ENTRE_RONDAS: float = 4.0
const RONDAS_ALTAR: Array[int] = [2, 5, 8]
const RUTA_ESCENA_ENEMIGO_BASE: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_ESCENA_ALTAR: String = "res://scenes/levels/RaidAltar.tscn"
const SCRIPTS_ESPECIALIZADOS_POR_ID: Dictionary = {
	"gnomos": "res://scenes/enemies/ForestEnemies.gd",
	"goblins": "res://scenes/enemies/ForestEnemies.gd",
	"arboles_vivientes": "res://scenes/enemies/ForestEnemies.gd",
	"brujo": "res://scenes/enemies/ForestEnemies.gd",
	"dragon": "res://scenes/enemies/BossDragon.gd",
	"golemitas_hielo": "res://scenes/enemies/MountainEnemies.gd",
	"enanos": "res://scenes/enemies/MountainEnemies.gd",
	"wendigo": "res://scenes/enemies/MountainEnemies.gd",
	"yeti": "res://scenes/enemies/MountainEnemies.gd",
	"golem_hielo": "res://scenes/enemies/BossIceGolem.gd",
	"cangrejo_magma": "res://scenes/enemies/VolcanoEnemies.gd",
	"esqueletos_reanimados": "res://scenes/enemies/VolcanoEnemies.gd",
	"wyrm_magma": "res://scenes/enemies/VolcanoEnemies.gd",
	"the_reaper": "res://scenes/enemies/VolcanoEnemies.gd",
	"serpiente_esqueletica": "res://scenes/enemies/BossSkeletalSerpent.gd",
	"serpiente_esqueletica_gigante": "res://scenes/enemies/BossSkeletalSerpent.gd",
}
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export_enum("Bosque", "Montanas", "Volcan") var bioma_nivel: String = "Bosque"
@export var puntos_spawn: Array[Node3D] = []
@export var posicion_altar: Vector3 = Vector3.ZERO
@export var iniciar_automaticamente: bool = true
@export var tiempo_maximo_espera_altar: float = 120.0
@export var escenas_enemigos_por_id: Dictionary = {}
@export var scripts_enemigos_por_id: Dictionary = {}
@export var auto_finalizar_en_ronda_10_sin_ui: bool = false
@onready var contenedor_enemigos: Node3D = $EnemiesContainer
@onready var contenedor_spawns: Node3D = $SpawnPointsContainer
var ronda_actual: int = 1
var esperando_decision_jefe: bool = false
var _ronda_en_progreso: bool = false
var _en_descanso: bool = false
var _temporizador_descanso: float = 0.0
var _esperando_altar: bool = false
var _temporizador_espera_altar: float = 0.0
var _cola_pendientes: Array[Dictionary] = []
var _enemigos_vivos: Array[Node] = []
var _altar_instanciado: RaidAltar = null
var _indice_spawn_rotativo: int = 0
var _escena_enemigo_base: PackedScene = null
var _escena_altar: PackedScene = null
var _cache_scripts_enemigos: Dictionary = {}
var _oleada_restaurada_desde_snapshot: bool = false
var _campeones_generados_en_ronda: int = 0
var _ronda_congelada_sin_enemigos_debug: bool = false
```

**Catálogo completo de métodos (41 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L67-L97 | Método de lógica interna del módulo. |
| `func _restaurar_oleada_diferida_si_pendiente() -> void:` | L98-L105 | Método de lógica interna del módulo. |
| `func _process(delta: float) -> void:` | L106-L125 | Método de lógica interna del módulo. |
| `func _on_decision_post_jefe_tomada(continuar_rondas: bool) -> void:` | L126-L138 | Método de lógica interna del módulo. |
| `func iniciar_ronda(numero_ronda: int) -> void:` | L139-L175 | [emite=SignalBus.ronda_iniciada] |
| `func _es_enemigo_valido_activo(nodo: Node) -> bool:` | L176-L186 | Método de lógica interna del módulo. |
| `func desaparecer_enemigos_sin_acabar_ronda() -> int:` | L187-L207 | Método de lógica interna del módulo. |
| `func calcular_multiplicador_escalado_ronda(num_ronda: int) -> float:` | L208-L215 | Método de lógica interna del módulo. |
| `func obtener_enemigos_vivos_actuales() -> int:` | L216-L220 | Método de lógica interna del módulo. |
| `func obtener_enemigos_pendientes_cola() -> int:` | L221-L224 | Método de lógica interna del módulo. |
| `func esta_ronda_en_progreso() -> bool:` | L225-L228 | Método de lógica interna del módulo. |
| `func registrar_enemigo_invocado(nodo_enemigo: Node) -> void:` | L229-L239 | Método de lógica interna del módulo. |
| `func construir_composicion_ronda(numero_ronda: int) -> Array[Dictionary]:` | L240-L289 | Método de lógica interna del módulo. |
| `func _construir_composicion_ronda_jefe(numero_ronda: int) -> Array[Dictionary]:` | L290-L327 | Método de lógica interna del módulo. |
| `func _construir_composicion_ronda_10() -> Array[Dictionary]:` | L328-L331 | Método de lógica interna del módulo. |
| `func _construir_composicion_ronda_infinita(numero_ronda: int) -> Array[Dictionary]:` | L332-L355 | Método de lógica interna del módulo. |
| `func _obtener_pool_basico_melee(bioma: String) -> Array[Dictionary]:` | L356-L374 | Método de lógica interna del módulo. |
| `func _obtener_pool_categoria_2(bioma: String) -> Array[Dictionary]:` | L375-L395 | Método de lógica interna del módulo. |
| `func _obtener_pool_categoria_3(bioma: String) -> Array[Dictionary]:` | L396-L408 | Método de lógica interna del módulo. |
| `func _obtener_id_enjambre_cat1(bioma: String) -> String:` | L409-L418 | Método de lógica interna del módulo. |
| `func _obtener_pool_tactico_ronda_10(bioma: String) -> Array[Dictionary]:` | L419-L431 | Método de lógica interna del módulo. |
| `func _obtener_unidad_apoyo_bioma(bioma: String) -> Dictionary:` | L432-L441 | Método de lógica interna del módulo. |
| `func _obtener_id_jefe_bioma(bioma: String) -> String:` | L442-L455 | Método de lógica interna del módulo. |
| `func _rellenar_oleada_hasta_limite() -> void:` | L456-L462 | Método de lógica interna del módulo. |
| `func _instanciar_enemigo_desde_descriptor(descriptor: Dictionary) -> void:` | L463-L528 | Método de lógica interna del módulo. |
| `func resolver_ruta_script_enemigo(id_enemigo: String) -> String:` | L529-L545 | Método de lógica interna del módulo. |
| `func _resolver_script_enemigo(id_enemigo: String) -> Script:` | L546-L568 | Método de lógica interna del módulo. |
| `func _configurar_variante_en_stats(stats_enemigo: EnemyStats, rol_variante: String) -> void:` | L569-L584 | Método de lógica interna del módulo. |
| `func _obtener_siguiente_posicion_spawn() -> Vector3:` | L585-L608 | Método de lógica interna del módulo. |
| `func _asegurar_puntos_spawn() -> void:` | L609-L632 | [nodos(.name)="AutoSpawnPoint_%02d"] |
| `func _on_enemigo_eliminado(_stats: EnemyStats, _en_aire: bool, _posicion: Vector3) -> void:` | L633-L639 | Método de lógica interna del módulo. |
| `func _verificar_estado_oleada() -> void:` | L640-L653 | Método de lógica interna del módulo. |
| `func _purgar_enemigos_caidos() -> void:` | L654-L664 | Método de lógica interna del módulo. |
| `func _completar_ronda_actual() -> void:` | L665-L695 | [emite=SignalBus.jefe_ronda_superada, SignalBus.ronda_completada] |
| `func _limpiar_estructuras_temporales_ronda() -> void:` | L696-L710 | Método de lógica interna del módulo. |
| `func _desplegar_altar_incursion() -> void:` | L711-L728 | [emite=SignalBus.altar_incursion_activado] |
| `func _on_altar_recompensa_reclamada(_opcion: Dictionary) -> void:` | L729-L734 | Método de lógica interna del módulo. |
| `func _finalizar_espera_altar_y_avanzar() -> void:` | L735-L742 | Método de lógica interna del módulo. |
| `func _limpiar_altar_activo() -> void:` | L743-L749 | Método de lógica interna del módulo. |
| `func exportar_estado_oleada_exacto() -> Dictionary:` | L750-L811 | Método de lógica interna del módulo. |
| `func restaurar_estado_oleada_exacto(estado: Dictionary) -> void:` | L812-L892 | [emite=SignalBus.jefe_salud_cambiada, SignalBus.ronda_iniciada] |

### `scenes/levels/WeaponUpgradeNode.gd` (Nodos recolectables, bayas y pedestales de armas)

**Jerarquía exacta de nodos en `scenes/levels/WeaponUpgradeNode.tscn`:**
```text
WeaponUpgradeNode [StaticBody3D] (script=res://scenes/levels/WeaponUpgradeNode.gd; groups=["interactables"])
├── CollisionShape3D [CollisionShape3D]
├── VisualRoot [Node3D]
│   ├── BaseMesh [MeshInstance3D]
│   ├── CoreMesh [MeshInstance3D]
```

- **Declaración:** `class_name WeaponUpgradeNode` · `extends StaticBody3D` (`691` líneas totales)

**Señales:**
```gdscript
signal mejora_arma_pendiente(nodo: WeaponUpgradeNode)
signal mejora_arma_aplicada(es_principal: bool, tipo_mejora: String)
```

**Constantes:**
```gdscript
const CURACION_BAYA_HP: float = 10.0
const XP_BASE_MATERIAL_ARMA: int = 35
const OPCIONES_MEJORA_VALIDAS: Array[String] = [
	"velocidad",
	"dano",
	"elemental_aleatorio",
]
const TIEMPO_RESPAWN_BAYA_SEG: float = 20.0
const TIEMPO_RESPAWN_MATERIAL_SEG: float = 30.0
const TIEMPO_RESPAWN_PEDESTAL_ARMA_SEG: float = 45.0
const RONDA_MINIMA_PEDESTAL_ARMA: int = 4
const PROBABILIDAD_APARICION_PEDESTAL_RONDA: float = 0.25
const TIEMPO_REUBICACION_SIN_RECOLECTAR: float = 40.0
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export_enum("MATERIAL_ARMA", "BAYA_CURATIVA", "PEDESTAL_ARMA") var tipo_nodo: String = "MATERIAL_ARMA"
@export_enum("Bosque", "Montanas", "Volcan") var bioma_visual: String = "Bosque"
@export var aplicar_mejora_automatica_sin_ui: bool = true
@export var reaparecer_habilitado: bool = true
@export var tiempo_reaparicion_personalizado: float = 0.0
@export var reaparecer_al_iniciar_ronda: bool = true
@export var id_arma_pedestal: String = ""
@export var forzar_disponible_inicial: bool = false
@onready var colision_nodo: CollisionShape3D = $CollisionShape3D
@onready var raiz_visual: Node3D = $VisualRoot
@onready var malla_nucleo: MeshInstance3D = $VisualRoot/CoreMesh
var proveedor_posicion_aleatoria: Callable
var _temporizador_reubicacion: float = 0.0
var tiempo_restante_reaparicion: float = 0.0
var _recolectado: bool = false
var _mejora_aplicada: bool = false
var _base_agotada_visual: MeshInstance3D = null
var _columna_pedestal_visual: MeshInstance3D = null
var _montura_arma_pedestal: Node3D = null
var _etiqueta_pedestal_3d: Label3D = null
var _arma_pedestal_data: WeaponData = null
var _cluster_baya_visual: Node3D = null
var _cluster_material_visual: Node3D = null
```

**Catálogo completo de métodos (20 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L55-L77 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L78-L82 | Método de lógica interna del módulo. |
| `func _process(delta: float) -> void:` | L83-L98 | Método de lógica interna del módulo. |
| `func reubicar_en_posicion_aleatoria() -> void:` | L99-L112 | Método de lógica interna del módulo. |
| `func desactivar_pedestal() -> void:` | L113-L123 | Método de lógica interna del módulo. |
| `func esta_disponible() -> bool:` | L124-L127 | Método de lógica interna del módulo. |
| `func obtener_tiempo_reaparicion_objetivo() -> float:` | L128-L142 | Método de lógica interna del módulo. |
| `func reaparecer_ahora() -> void:` | L143-L165 | Método de lógica interna del módulo. |
| `func _on_ronda_iniciada_reaparicion(numero_ronda: int, _total_enemigos: int) -> void:` | L166-L190 | Método de lógica interna del módulo. |
| `func interactuar(jugador: Node) -> void:` | L191-L243 | [emite=SignalBus.material_arma_recolectado, mejora_arma_pendiente] |
| `func _entregar_arma_pedestal(jugador: Node) -> void:` | L244-L286 | [emite=SignalBus.arma_cambiada] |
| `func aplicar_opcion_mejora_arma(es_principal: bool, tipo_mejora: String) -> void:` | L287-L301 | [emite=mejora_arma_aplicada] |
| `func _construir_base_agotada_visual() -> void:` | L302-L325 | [nodos(.name)="ExhaustedBaseVisual"] |
| `func _actualizar_apariencia_segun_tipo() -> void:` | L326-L360 | Método de lógica interna del módulo. |
| `func _construir_cluster_baya_curativa() -> void:` | L361-L469 | [nodos(.name)="BushVisualCluster", "Stem1", "Stem2", "Foliage%d"] |
| `func _construir_cluster_material_arma() -> void:` | L470-L530 | [nodos(.name)="MaterialVisualCluster", "RockBase", str] |
| `func _configurar_componentes_pedestal() -> void:` | L531-L574 | [nodos(.name)="PedestalColumn", "WeaponMount", "PedestalLabel"] |
| `func _seleccionar_arma_aleatoria_pedestal() -> String:` | L575-L582 | Método de lógica interna del módulo. |
| `func _asegurar_arma_pedestal() -> void:` | L583-L597 | Método de lógica interna del módulo. |
| `func _reconstruir_visual_arma_pedestal() -> void:` | L598-L691 | Método de lógica interna del módulo. |

### `scenes/levels/RaidAltar.gd` (Altar de incursión / cambio de bioma)

**Jerarquía exacta de nodos en `scenes/levels/RaidAltar.tscn`:**
```text
RaidAltar [StaticBody3D] (script=res://scenes/levels/RaidAltar.gd; groups=["interactables"])
├── CollisionShape3D [CollisionShape3D]
├── PedestalBase [MeshInstance3D]
├── PedestalColumn [MeshInstance3D]
├── MysticOrb [MeshInstance3D]
```

- **Declaración:** `class_name RaidAltar` · `extends StaticBody3D` (`230` líneas totales)

**Señales:**
```gdscript
signal opciones_generadas(opciones: Array[Dictionary])
signal recompensa_reclamada(opcion_aplicada: Dictionary)
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var ronda_origen: int = 2
@export var auto_aplicar_sin_ui: bool = true
@export var indice_por_defecto_sin_ui: int = 0
@onready var colision_altar: CollisionShape3D = $CollisionShape3D
@onready var orbe_mistico: MeshInstance3D = $MysticOrb
var opciones_disponibles: Array[Dictionary] = []
var _reclamado: bool = false
var _jugador_ultimo: Node = null
var _tiempo_animacion: float = 0.0
var _altura_base_orbe: float = 1.62
```

**Catálogo completo de métodos (8 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L24-L31 | Método de lógica interna del módulo. |
| `func _process(delta: float) -> void:` | L32-L39 | Método de lógica interna del módulo. |
| `func interactuar(jugador: Node) -> void:` | L40-L55 | [emite=opciones_generadas] |
| `func generar_opciones_recompensa() -> Array[Dictionary]:` | L56-L119 | Método de lógica interna del módulo. |
| `func aplicar_recompensa_seleccionada(indice_opcion: int, jugador: Node = null) -> void:` | L120-L170 | [emite=recompensa_reclamada] |
| `func _crear_opcion_sustento_barbaro() -> Dictionary:` | L171-L197 | Método de lógica interna del módulo. |
| `func _aplicar_sustento_barbaro(tipo_mejora: String, nodo_jugador: Node) -> void:` | L198-L220 | Método de lógica interna del módulo. |
| `func _aplicar_sustento_magico(nodo_jugador: Node) -> void:` | L221-L230 | Método de lógica interna del módulo. |

### `scenes/levels/LevelForest.gd` (Nivel 1: El Bosque)

**Jerarquía exacta de nodos en `scenes/levels/LevelForest.tscn`:**
```text
LevelForest [Node3D] (script=res://scenes/levels/LevelForest.gd)
├── WorldEnvironment [WorldEnvironment]
├── DirectionalLight3D [DirectionalLight3D]
├── GroundAndBorders [StaticBody3D]
│   ├── GroundCollision [CollisionShape3D]
│   ├── GroundMesh [MeshInstance3D]
│   ├── BorderNorth [CollisionShape3D]
│   ├── BorderSouth [CollisionShape3D]
│   ├── BorderEast [CollisionShape3D]
│   ├── BorderWest [CollisionShape3D]
├── PlayerSpawnPoint [Marker3D]
├── TreesContainer [Node3D]
├── HillsContainer [Node3D]
│   ├── HillNorthEast [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── HillMeshNE [MeshInstance3D]
│   ├── HillSouthWest [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── HillMeshSW [MeshInstance3D]
├── RuinsContainer [Node3D]
├── CaveStructure [Node3D]
│   ├── CaveWallLeft [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── CaveWallRight [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── CaveWallBack [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── CaveRoof [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
├── PondsContainer [Node3D]
│   ├── ShallowPondWest [MeshInstance3D]
│   ├── ShallowPondSouth [MeshInstance3D]
├── GnomeVillage [Node3D]
├── InteractiveNodesContainer [Node3D]
│   ├── BerryBush_01 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── BerryBush_02 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── BerryBush_03 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── BerryBush_04 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── BerryBush_05 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── BerryBush_06 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── GoldenSapNode_01 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── GoldenSapNode_02 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── GoldenSapNode_03 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
├── ForestSpawnPoints [Node3D]
│   ├── SpawnRuinsNorth [Marker3D]
│   ├── SpawnRuinsEast [Marker3D]
│   ├── SpawnCaveEntrance [Marker3D]
│   ├── SpawnCaveWest [Marker3D]
│   ├── SpawnGnomeVillageNorth [Marker3D]
│   ├── SpawnGnomeVillageSouth [Marker3D]
│   ├── SpawnWestPond [Marker3D]
│   ├── SpawnSouthClearing [Marker3D]
├── WaveManager [instance(res://scenes/levels/WaveManager.tscn)]
```

- **Declaración:** `class_name LevelForest` · `extends Node3D` (`515` líneas totales)

**Constantes:**
```gdscript
const POSICION_ALTAR_BOSQUE: Vector3 = Vector3.ZERO
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var instanciar_jugador_automaticamente: bool = true
@export var instanciar_interfaz_automaticamente: bool = true
@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var contenedor_arboles: Node3D = $TreesContainer
@onready var contenedor_colinas: Node3D = $HillsContainer
@onready var contenedor_ruinas: Node3D = $RuinsContainer
@onready var estructura_cueva: Node3D = $CaveStructure
@onready var aldea_gnomos: Node3D = $GnomeVillage
@onready var contenedor_spawns_enemigos: Node3D = $ForestSpawnPoints
@onready var wave_manager: WaveManager = $WaveManager
var jugador_instanciado: PlayerBase = null
var map_builder: ProceduralMapBuilder = null
var _map_builder: ProceduralMapBuilder = null
```

**Catálogo completo de métodos (14 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L24-L54 | Método de lógica interna del módulo. |
| `func _instanciar_interfaz_fase7() -> void:` | L55-L59 | Método de lógica interna del módulo. |
| `func _asegurar_jugador_en_escena() -> void:` | L60-L86 | Método de lógica interna del módulo. |
| `func _restaurar_nodos_mapa_desde_snapshot() -> void:` | L87-L145 | Método de lógica interna del módulo. |
| `func _configurar_y_arrancar_oleadas() -> void:` | L146-L173 | Método de lógica interna del módulo. |
| `func _poblar_decoracion_bosque_low_poly() -> void:` | L174-L267 | Método de lógica interna del módulo. |
| `func _crear_material_nearest(color: Color) -> StandardMaterial3D:` | L268-L275 | Método de lógica interna del módulo. |
| `func _crear_arbol_estatico( padre: Node3D, nombre: String, pos: Vector3, escala: float, mat_tronco: StandardMaterial3D, mat_copa: StandardMaterial3D ) -> void:` | L276-L321 | [nodos(.name)=nombre, "TrunkMesh", "FoliageMesh"] |
| `func _crear_bloque_estatico( padre: Node3D, nombre: String, pos_centro: Vector3, tamano: Vector3, material: StandardMaterial3D ) -> void:` | L322-L348 | [nodos(.name)=nombre, "Mesh"] |
| `func _crear_choza_gnomo( padre: Node3D, nombre: String, pos: Vector3, mat_muro: StandardMaterial3D, mat_techo: StandardMaterial3D ) -> void:` | L349-L393 | [nodos(.name)=nombre, "HutWallMesh", "HutRoofMesh"] |
| `func _limpiar_geometria_estatica_heredada() -> void:` | L394-L424 | Método de lógica interna del módulo. |
| `func _inicializar_mapa_procedural_bosque() -> void:` | L425-L433 | [nodos(.name)="ProceduralMapBuilder"] |
| `func obtener_punto_aleatorio_recurso_mapa() -> Vector3:` | L434-L439 | Método de lógica interna del módulo. |
| `func _configurar_nodos_recursos_y_pedestales_bosque() -> void:` | L440-L515 | [nodos(.name)="InteractiveNodesContainer", "HealthBerry_Forest_%02d", "WeaponMaterial_Forest_%02d", "WeaponPedestal_Forest_%02d"] |

### `scenes/levels/LevelMountain.gd` (Nivel 2: La Montaña)

**Jerarquía exacta de nodos en `scenes/levels/LevelMountain.tscn`:**
```text
LevelMountain [Node3D] (script=res://scenes/levels/LevelMountain.gd)
├── WorldEnvironment [WorldEnvironment]
├── DirectionalLight3D [DirectionalLight3D]
├── GroundAndBorders [StaticBody3D]
│   ├── GroundCollision [CollisionShape3D]
│   ├── GroundMesh [MeshInstance3D]
│   ├── BorderNorth [CollisionShape3D]
│   ├── BorderSouth [CollisionShape3D]
│   ├── BorderEast [CollisionShape3D]
│   ├── BorderWest [CollisionShape3D]
├── PlayerSpawnPoint [Marker3D]
├── SnowHillsContainer [Node3D]
│   ├── SnowHillNorthEast [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── SnowHillNorthWest [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── SnowHillSouthWest [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
├── FrozenRiversContainer [Node3D]
│   ├── FrozenRiverWest [Area3D] (monitoring=true, monitorable=false)
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── RiverIceMeshW [MeshInstance3D]
│   ├── FrozenRiverEast [Area3D] (monitoring=true, monitorable=false)
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── RiverIceMeshE [MeshInstance3D]
├── IceRocksContainer [Node3D]
│   ├── GiantIceRock_01 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── GiantIceRock_02 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── GiantIceRock_03 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── GiantIceRock_04 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
├── InteractiveNodesContainer [Node3D]
│   ├── SnowBerryBush_01 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)] (groups=["snow_bushes"])
│   ├── SnowBerryBush_02 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)] (groups=["snow_bushes"])
│   ├── SnowBerryBush_03 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)] (groups=["snow_bushes"])
│   ├── SnowBerryBush_04 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)] (groups=["snow_bushes"])
│   ├── SnowBerryBush_05 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)] (groups=["snow_bushes"])
│   ├── SnowBerryBush_06 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)] (groups=["snow_bushes"])
├── MountainSpawnPoints [Node3D]
│   ├── SpawnNorthPass [Marker3D]
│   ├── SpawnNorthEastRidge [Marker3D]
│   ├── SpawnEastGlacier [Marker3D]
│   ├── SpawnSouthEastSlope [Marker3D]
│   ├── SpawnSouthPass [Marker3D]
│   ├── SpawnSouthWestRiver [Marker3D]
│   ├── SpawnWestGlacier [Marker3D]
│   ├── SpawnNorthWestSlope [Marker3D]
├── WaveManager [instance(res://scenes/levels/WaveManager.tscn)]
```

- **Declaración:** `class_name LevelMountain` · `extends Node3D` (`672` líneas totales)

**Constantes:**
```gdscript
const POSICION_ALTAR_MONTANA: Vector3 = Vector3(0.0, 0.0, 0.0)
const GRUPO_ARBUSTOS_NEVADOS: StringName = &"snow_bushes"
const RUTA_NODO_MEJORA_ARMA: String = "res://scenes/levels/WeaponUpgradeNode.tscn"
const FACTOR_CONSERVACION_HIELO_RIO: float = 0.88
const POSICIONES_MINERAL_ESPECIAL: Array[Vector3] = [
	Vector3(-12.5, 0.0, 6.5),
	Vector3(12.5, 0.0, 6.0),
	Vector3(-22.0, 0.0, -4.5),
	Vector3(22.0, 0.0, -5.0),
	Vector3(-9.5, 0.0, -18.5),
	Vector3(10.5, 0.0, -19.0),
	Vector3(-25.5, 0.0, 16.0),
	Vector3(25.0, 0.0, 15.5),
	Vector3(0.0, 0.0, -26.5),
	Vector3(0.0, 0.0, 24.5),
]
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var instanciar_jugador_automaticamente: bool = true
@export var instanciar_interfaz_automaticamente: bool = true
@export var iniciar_oleadas_en_ready: bool = true
@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var contenedor_colinas_nieve: Node3D = $SnowHillsContainer
@onready var contenedor_rios_helados: Node3D = $FrozenRiversContainer
@onready var contenedor_rocas_hielo: Node3D = $IceRocksContainer
@onready var contenedor_interactuables: Node3D = $InteractiveNodesContainer
@onready var contenedor_spawns_enemigos: Node3D = $MountainSpawnPoints
@onready var wave_manager: WaveManager = $WaveManager
var jugador_instanciado: PlayerBase = null
var map_builder: ProceduralMapBuilder = null
var _map_builder: ProceduralMapBuilder = null
var emisor_ventisca_nieve: CPUParticles3D = null
var _escena_nodo_mejora: PackedScene = null
var _velocidad_previa_rio_xz: Vector3 = Vector3.ZERO
```

**Catálogo completo de métodos (23 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L43-L83 | Método de lógica interna del módulo. |
| `func _instanciar_interfaz_fase7() -> void:` | L84-L88 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L89-L93 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L94-L98 | Método de lógica interna del módulo. |
| `func _inicializar_atmosfera_ventisca_montana() -> void:` | L99-L129 | [nodos(.name)="HighMountainSnowfallVFX"] |
| `func _actualizar_seguimiento_ventisca() -> void:` | L130-L140 | Método de lógica interna del módulo. |
| `func _asegurar_jugador_en_escena() -> void:` | L141-L167 | Método de lógica interna del módulo. |
| `func _restaurar_nodos_mapa_desde_snapshot() -> void:` | L168-L224 | Método de lógica interna del módulo. |
| `func _configurar_y_arrancar_oleadas() -> void:` | L225-L253 | Método de lógica interna del módulo. |
| `func _on_ronda_iniciada(numero_ronda: int, _total_enemigos: int) -> void:` | L254-L257 | Método de lógica interna del módulo. |
| `func _on_ronda_iniciada_montanas(numero_ronda: int, _total: int) -> void:` | L258-L296 | [nodos(.name)="IceMineralStone_R%d_%d"] |
| `func _hay_mineral_activo_cerca(coord_local: Vector3, radio_min: float) -> bool:` | L297-L316 | Método de lógica interna del módulo. |
| `func _procesar_baja_friccion_rios_helados(delta: float) -> void:` | L317-L342 | Método de lógica interna del módulo. |
| `func _jugador_sobre_superficie_hielo(cuerpo_jugador: CharacterBody3D, arbol: SceneTree) -> bool:` | L343-L369 | Método de lógica interna del módulo. |
| `func _limpiar_geometria_estatica_heredada() -> void:` | L370-L401 | Método de lógica interna del módulo. |
| `func _inicializar_mapa_procedural_montanas() -> void:` | L402-L410 | [nodos(.name)="ProceduralMapBuilder"] |
| `func obtener_punto_aleatorio_recurso_mapa() -> Vector3:` | L411-L416 | Método de lógica interna del módulo. |
| `func _asegurar_grupos_arbustos_nevados() -> void:` | L417-L502 | [nodos(.name)="InteractiveNodesContainer", "SnowBushFoliageMesh", "HealthBerry_Mountain_%02d", "WeaponPedestal_Mountain_%02d"] |
| `func _poblar_decoracion_montana_low_poly() -> void:` | L503-L566 | Método de lógica interna del módulo. |
| `func _crear_material_nearest(color: Color, rugosidad: float) -> StandardMaterial3D:` | L567-L574 | Método de lógica interna del módulo. |
| `func _crear_ladera_inclinada( padre: Node3D, nombre: String, pos: Vector3, tamano: Vector3, inclinacion_z_grados: float, material: StandardMaterial3D ) -> void:` | L575-L602 | [nodos(.name)=nombre] |
| `func _crear_pino_nevado( padre: Node3D, nombre: String, pos: Vector3, escala: float, mat_tronco: StandardMaterial3D, mat_copa: StandardMaterial3D ) -> void:` | L603-L646 | [nodos(.name)=nombre] |
| `func _crear_formacion_cristal_hielo( padre: Node3D, nombre: String, pos: Vector3, escala: float, material: StandardMaterial3D ) -> void:` | L647-L672 | [nodos(.name)=nombre] |

### `scenes/levels/LevelVolcano.gd` (Nivel 3: El Volcán)

**Jerarquía exacta de nodos en `scenes/levels/LevelVolcano.tscn`:**
```text
LevelVolcano [Node3D] (script=res://scenes/levels/LevelVolcano.gd)
├── WorldEnvironment [WorldEnvironment]
├── DirectionalLight3D [DirectionalLight3D]
├── CalderaBordersAndBasalt [StaticBody3D]
│   ├── BasaltFloorCollision [CollisionShape3D]
│   ├── BasaltFloorMesh [MeshInstance3D]
│   ├── BorderNorth [CollisionShape3D]
│   ├── BorderSouth [CollisionShape3D]
│   ├── BorderEast [CollisionShape3D]
│   ├── BorderWest [CollisionShape3D]
├── LavaRiverArea [Area3D] (monitoring=true, monitorable=false)
│   ├── CollisionShape3D [CollisionShape3D]
│   ├── LavaSurfaceMesh [MeshInstance3D]
├── CentralCorePlatform [StaticBody3D]
│   ├── CoreCollision [CollisionShape3D]
│   ├── CoreMesh [MeshInstance3D]
│   ├── BasaltBridgeNorth_Col [CollisionShape3D]
│   ├── BasaltBridgeNorth_Mesh [MeshInstance3D]
│   ├── BasaltBridgeSouth_Col [CollisionShape3D]
│   ├── BasaltBridgeSouth_Mesh [MeshInstance3D]
│   ├── BasaltBridgeNE_Col [CollisionShape3D]
│   ├── BasaltBridgeNE_Mesh [MeshInstance3D]
│   ├── BasaltBridgeSE_Col [CollisionShape3D]
│   ├── BasaltBridgeSE_Mesh [MeshInstance3D]
│   ├── BasaltBridgeSW_Col [CollisionShape3D]
│   ├── BasaltBridgeSW_Mesh [MeshInstance3D]
│   ├── BasaltBridgeNW_Col [CollisionShape3D]
│   ├── BasaltBridgeNW_Mesh [MeshInstance3D]
├── PlayerSpawnPoint [Marker3D]
├── GiantVolcanoRocksContainer [Node3D]
│   ├── GiantVolcanoRock_01 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── GiantVolcanoRock_02 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── GiantVolcanoRock_03 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── GiantVolcanoRock_04 [StaticBody3D]
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
├── DestructiblePlatformsContainer [Node3D]
│   ├── DestructibleRockPlatform_01 [StaticBody3D] (groups=["destructible_platforms"])
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── DestructibleRockPlatform_02 [StaticBody3D] (groups=["destructible_platforms"])
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── DestructibleRockPlatform_03 [StaticBody3D] (groups=["destructible_platforms"])
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── DestructibleRockPlatform_04 [StaticBody3D] (groups=["destructible_platforms"])
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── DestructibleRockPlatform_05 [StaticBody3D] (groups=["destructible_platforms"])
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
│   ├── DestructibleRockPlatform_06 [StaticBody3D] (groups=["destructible_platforms"])
│   │   ├── CollisionShape3D [CollisionShape3D]
│   │   ├── MeshInstance3D [MeshInstance3D]
├── LavaGeysersContainer [Node3D]
│   ├── LavaGeyser_01 [Marker3D]
│   ├── LavaGeyser_02 [Marker3D]
│   ├── LavaGeyser_03 [Marker3D]
│   ├── LavaGeyser_04 [Marker3D]
├── InteractiveNodesContainer [Node3D]
│   ├── VolcanoEmberBerry_01 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── VolcanoEmberBerry_02 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── VolcanoEmberBerry_03 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
│   ├── VolcanoEmberBerry_04 [instance(res://scenes/levels/WeaponUpgradeNode.tscn)]
├── VolcanoSpawnPoints [Node3D]
│   ├── SpawnBridgeNorth [Marker3D]
│   ├── SpawnBridgeSouth [Marker3D]
│   ├── SpawnBridgeNE [Marker3D]
│   ├── SpawnBridgeSE [Marker3D]
│   ├── SpawnBridgeSW [Marker3D]
│   ├── SpawnBridgeNW [Marker3D]
│   ├── SpawnCoreEast [Marker3D]
│   ├── SpawnCoreWest [Marker3D]
├── WaveManager [instance(res://scenes/levels/WaveManager.tscn)]
```

- **Declaración:** `class_name LevelVolcano` · `extends Node3D` (`1060` líneas totales)

**Constantes:**
```gdscript
const POSICION_ALTAR_VOLCAN: Vector3 = Vector3(0.0, 0.0, 0.0)
const RUTA_NODO_MEJORA_ARMA: String = "res://scenes/levels/WeaponUpgradeNode.tscn"
const DANO_LAVA_JUGADOR: float = 12.0
const REBOTE_VERTICAL_LAVA_JUGADOR: float = 5.2
const COOLDOWN_CONTACTO_LAVA_JUGADOR_S: float = 0.45
const DPS_LAVA_ENEMIGO_NO_RESISTENTE: float = 80.0
const UMBRAL_ALTURA_CONTACTO_LAVA_Y: float = -0.18
const TIEMPO_RECONSTRUCCION_PLATAFORMA_S: float = 12.0
const INTERVALO_ERUPCION_GEISER_S: float = 7.0
const DURACION_AVISO_GEISER_S: float = 1.2
const DANO_GEISER_LAVA: float = 30.0
const RADIO_GEISER_M: float = 2.4
const IMPULSO_VERTICAL_GEISER_JUGADOR: float = 10.5
const IMPULSO_VERTICAL_GEISER_ENEMIGO: float = 9.5
const INTERVALO_CAIDA_METEORITO_S: float = 8.0
const DURACION_ALERTA_METEORITO_S: float = 1.5
const DANO_IMPACTO_METEORITO: float = 30.0
const RADIO_IMPACTO_METEORITO_M: float = 3.5
const MAX_NODOS_MATERIAL_ARMA_ACTIVOS: int = 3
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var instanciar_jugador_automaticamente: bool = true
@export var instanciar_interfaz_automaticamente: bool = true
@export var iniciar_oleadas_en_ready: bool = true
@onready var area_rio_lava: Area3D = $LavaRiverArea
@onready var plataforma_central: StaticBody3D = $CentralCorePlatform
@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var contenedor_rocas_gigantes: Node3D = $GiantVolcanoRocksContainer
@onready var contenedor_plataformas_destructibles: Node3D = $DestructiblePlatformsContainer
@onready var contenedor_geiseres_lava: Node3D = $LavaGeysersContainer
@onready var contenedor_interactuables: Node3D = $InteractiveNodesContainer
@onready var contenedor_spawns_enemigos: Node3D = $VolcanoSpawnPoints
@onready var wave_manager: WaveManager = $WaveManager
var jugador_instanciado: PlayerBase = null
var map_builder: ProceduralMapBuilder = null
var _map_builder: ProceduralMapBuilder = null
var emisor_ceniza_volcanica: CPUParticles3D = null
var plataformas_destructibles: Array[PlataformaRocaDestructible] = []
var geiseres_activos: Array[LavaGeyserHazard] = []
var temporizador_meteoritos: float = INTERVALO_CAIDA_METEORITO_S
var _temporizador_oleada_geiseres: float = 5.5
var _cooldown_lava_jugador: float = 0.0
var _escena_nodo_mejora: PackedScene = null
```

**Catálogo completo de métodos (21 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L481-L519 | Método de lógica interna del módulo. |
| `func _instanciar_interfaz_fase7() -> void:` | L520-L524 | Método de lógica interna del módulo. |
| `func _physics_process(delta: float) -> void:` | L525-L534 | Método de lógica interna del módulo. |
| `func _inicializar_atmosfera_ignea_volcan() -> void:` | L535-L582 | [nodos(.name)="VolcanoEmbersAshVFX"] |
| `func _actualizar_seguimiento_ceniza_volcanica() -> void:` | L583-L593 | Método de lógica interna del módulo. |
| `func _asegurar_jugador_en_escena() -> void:` | L594-L620 | Método de lógica interna del módulo. |
| `func _restaurar_nodos_mapa_desde_snapshot() -> void:` | L621-L688 | Método de lógica interna del módulo. |
| `func _configurar_y_arrancar_oleadas() -> void:` | L689-L717 | Método de lógica interna del módulo. |
| `func _procesar_mar_de_lava(delta: float) -> void:` | L718-L750 | Método de lógica interna del módulo. |
| `func aplicar_contacto_lava_entidad(entidad: Node3D, delta: float = 0.016) -> bool:` | L751-L784 | Método de lógica interna del módulo. |
| `func _inicializar_plataformas_destructibles() -> void:` | L785-L799 | Método de lógica interna del módulo. |
| `func _inicializar_geiseres_lava() -> void:` | L800-L844 | [nodos(.name)="LavaGeysersContainer", "ActiveGeyserHazard_%02d", "GridGeyserPoint_%02d"] |
| `func _procesar_erupciones_geiseres_cercanos(delta: float) -> void:` | L845-L880 | Método de lógica interna del módulo. |
| `func _procesar_lluvia_meteoritos_volcanicos(delta: float) -> void:` | L881-L890 | Método de lógica interna del módulo. |
| `func generar_meteorito_volcanico(posicion_forzada: Vector3 = Vector3.INF) -> VolcanoFallingMeteor:` | L891-L910 | Método de lógica interna del módulo. |
| `func contar_materiales_arma_activos() -> int:` | L911-L926 | Método de lógica interna del módulo. |
| `func _elegir_punto_aleatorio_en_plataformas() -> Vector3:` | L927-L945 | Método de lógica interna del módulo. |
| `func _limpiar_geometria_estatica_heredada() -> void:` | L946-L980 | Método de lógica interna del módulo. |
| `func _inicializar_mapa_procedural_volcan() -> void:` | L981-L989 | [nodos(.name)="ProceduralMapBuilder"] |
| `func obtener_punto_aleatorio_recurso_mapa() -> Vector3:` | L990-L995 | Método de lógica interna del módulo. |
| `func _configurar_nodos_recursos_y_pedestales_volcan() -> void:` | L996-L1060 | [nodos(.name)="InteractiveNodesContainer", "HealthBerry_Volcano_%02d", "WeaponPedestal_Volcano_%02d"] |

#### `class PlataformaRocaDestructible extends StaticBody3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var destruida: bool = false
var tiempo_reconstruccion_restante: float = 0.0
var tiempo_aviso_rojo_restante: float = 0.0
var _colision: CollisionShape3D = null
var _malla: MeshInstance3D = null
var _material_roca: StandardMaterial3D = null
var _pos_base_malla: Vector3 = Vector3(0.0, -0.9, 0.0)
var _inicializada: bool = false
```

**Catálogo completo de métodos (9 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L41-L43 | Método de lógica interna del módulo. |
| `func inicializar_plataforma() -> void:` | L44-L81 | [nodos(.name)="CollisionShape3D", "MeshInstance3D"] |
| `func _physics_process(delta: float) -> void:` | L82-L102 | Método de lógica interna del módulo. |
| `func esta_destruida() -> bool:` | L103-L105 | Método de lógica interna del módulo. |
| `func activar_aviso_temblor_rojo(duracion: float = 1.5) -> void:` | L106-L114 | Método de lógica interna del módulo. |
| `func destruir_plataforma() -> void:` | L115-L129 | Método de lógica interna del módulo. |
| `func reconstruir_plataforma() -> void:` | L130-L142 | Método de lógica interna del módulo. |
| `func recibir_dano(_cantidad: float, tipo_ataque: String = "normal", _atacante: Node = null) -> void:` | L144-L148 | Método de lógica interna del módulo. |
| `func _restaurar_apariencia_roca() -> void:` | L149-L157 | Método de lógica interna del módulo. |

#### `class LavaGeyserHazard extends Node3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var intervalo_erupcion: float = INTERVALO_ERUPCION_GEISER_S
var duracion_aviso: float = DURACION_AVISO_GEISER_S
var dano_erupcion: float = DANO_GEISER_LAVA
var radio_erupcion: float = RADIO_GEISER_M
var temporizador_ciclo: float = INTERVALO_ERUPCION_GEISER_S
var en_aviso_burbujeo: bool = false
var tiempo_columna_visible: float = 0.0
var _malla_crater: MeshInstance3D = null
var _malla_burbujeo: MeshInstance3D = null
var _malla_columna: MeshInstance3D = null
```

**Catálogo completo de métodos (3 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L172-L223 | [nodos(.name)="GeyserVentMesh", "GeyserBubbleWarningMesh", "GeyserLavaColumnMesh"] |
| `func _physics_process(delta: float) -> void:` | L224-L247 | Método de lógica interna del módulo. |
| `func ejecutar_erupcion_geiser() -> int:` | L248-L297 | Método de lógica interna del módulo. |

#### `class VolcanoFallingMeteor extends Node3D`

**Constantes:**
```gdscript
const ALTURA_INICIAL_ROCA_M: float = 16.0
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var duracion_alerta_total: float = DURACION_ALERTA_METEORITO_S
var tiempo_alerta_restante: float = DURACION_ALERTA_METEORITO_S
var dano_impacto: float = DANO_IMPACTO_METEORITO
var radio_impacto: float = RADIO_IMPACTO_METEORITO_M
var escena_nodo_mejora: PackedScene = null
var contenedor_destino_mejora: Node = null
var reubicar_si_maximo_alcanzado: bool = false
var _impactado: bool = false
var _malla_sombra_alerta: MeshInstance3D = null
var _malla_roca_ardiente: MeshInstance3D = null
```

**Catálogo completo de métodos (4 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L313-L346 | [nodos(.name)="MeteorAlertCircleMesh", "FallingMagmaRockMesh"] |
| `func _physics_process(delta: float) -> void:` | L347-L360 | Método de lógica interna del módulo. |
| `func impactar_meteorito() -> WeaponUpgradeNode:` | L361-L429 | Método de lógica interna del módulo. |
| `func _contar_nodos_material_arma_activos(arbol: SceneTree) -> int:` | L430-L453 | Método de lógica interna del módulo. |

### `scenes/levels/MuseumScene.gd` (Salón del Museo de Partidas y atril de ordenamiento)

**Jerarquía exacta de nodos en `scenes/levels/MuseumScene.tscn`:**
```text
MuseumScene [Node3D] (script=res://scenes/levels/MuseumScene.gd)
├── WorldEnvironment [WorldEnvironment]
├── DirectionalLight3D [DirectionalLight3D]
├── GalleryArchitecture [Node3D]
│   ├── FloorBody [StaticBody3D]
│   │   ├── FloorCollision [CollisionShape3D]
│   │   ├── FloorMesh [MeshInstance3D]
│   │   ├── CarpetRunnerMesh [MeshInstance3D]
│   ├── CeilingBody [StaticBody3D]
│   │   ├── CeilingCollision [CollisionShape3D]
│   │   ├── CeilingMesh [MeshInstance3D]
│   ├── WestWallBody [StaticBody3D]
│   │   ├── WallCollision [CollisionShape3D]
│   │   ├── WallMesh [MeshInstance3D]
│   ├── EastWallBody [StaticBody3D]
│   │   ├── WallCollision [CollisionShape3D]
│   │   ├── WallMesh [MeshInstance3D]
│   ├── SouthEntranceWallBody [StaticBody3D]
│   │   ├── WallCollision [CollisionShape3D]
│   │   ├── WallMesh [MeshInstance3D]
│   ├── NorthEndWallBody [StaticBody3D]
│   │   ├── WallCollision [CollisionShape3D]
│   │   ├── WallMesh [MeshInstance3D]
│   ├── ColumnsContainer [Node3D]
│   ├── TorchesContainer [Node3D]
├── PlayerSpawnPoint [Marker3D]
├── SortingLectern [StaticBody3D] (groups=["interactables"])
│   ├── CollisionShape3D [CollisionShape3D]
│   ├── LecternStandMesh [MeshInstance3D]
│   ├── LecternDeskMesh [MeshInstance3D]
│   ├── LecternLabel3D [Label3D]
├── EmptyHallPedestal [Node3D]
│   ├── PedestalMesh [MeshInstance3D]
│   ├── EmptyHallLabel3D [Label3D]
├── PodiumsContainer [Node3D]
├── InspectionHUDLayer [CanvasLayer]
│   ├── TopBarPanel [PanelContainer]
│   │   ├── TopBarMargin [MarginContainer]
│   │   │   ├── TopBarHBox [HBoxContainer]
│   │   │   │   ├── SortModeStatusLabel [Label]
│   │   │   │   ├── SortToggleButton [Button]
│   │   │   │   ├── PreviewDemoButton [Button]
│   │   │   │   ├── ReturnToMainMenuButton [Button]
│   ├── ProximityPromptLabel [Label]
│   ├── InspectionPanel [PanelContainer]
│   │   ├── PanelMargin [MarginContainer]
│   │   │   ├── MainVBox [VBoxContainer]
│   │   │   │   ├── HeaderHBox [HBoxContainer]
│   │   │   │   │   ├── RunTitleLabel [Label]
│   │   │   │   │   ├── CloseInspectionButton [Button]
│   │   │   │   ├── BlocksHBox [HBoxContainer]
│   │   │   │   │   ├── LeftColumnVBox [VBoxContainer]
│   │   │   │   │   │   ├── SummaryBlockPanel [PanelContainer]
│   │   │   │   │   │   │   ├── SummaryMargin [MarginContainer]
│   │   │   │   │   │   │   │   ├── SummaryVBox [VBoxContainer]
│   │   │   │   │   │   │   │   │   ├── SummarySectionHeaderLabel [Label]
│   │   │   │   │   │   │   │   │   ├── ResultStatusLabel [Label]
│   │   │   │   │   │   │   │   │   ├── SummaryGrid [GridContainer]
│   │   │   │   │   │   │   │   │   │   ├── MapTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MapValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── DifficultyTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── DifficultyValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── DurationTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── DurationValueLabel [Label]
│   │   │   │   │   │   ├── CharacterBlockPanel [PanelContainer]
│   │   │   │   │   │   │   ├── CharacterMargin [MarginContainer]
│   │   │   │   │   │   │   │   ├── CharacterVBox [VBoxContainer]
│   │   │   │   │   │   │   │   │   ├── CharacterSectionHeaderLabel [Label]
│   │   │   │   │   │   │   │   │   ├── ProgressGrid [GridContainer]
│   │   │   │   │   │   │   │   │   │   ├── ClassTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── ClassValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── LevelTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── LevelValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── TotalXPTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── TotalXPValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MaxComboTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MaxComboValueLabel [Label]
│   │   │   │   │   │   │   │   │   ├── FinalStatsSubtitleLabel [Label]
│   │   │   │   │   │   │   │   │   ├── FinalStatsGrid [GridContainer]
│   │   │   │   │   │   │   │   │   │   ├── MaxHealthTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MaxHealthValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MaxStaminaTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MaxStaminaValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── SpecialResourceTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── MaxManaValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── DamageMultTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── DamageMultValueLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── ExtraLivesTitleLabel [Label]
│   │   │   │   │   │   │   │   │   │   ├── ExtraLivesValueLabel [Label]
│   │   │   │   │   ├── ArsenalBlockPanel [PanelContainer]
│   │   │   │   │   │   ├── ArsenalMargin [MarginContainer]
│   │   │   │   │   │   │   ├── ArsenalVBox [VBoxContainer]
│   │   │   │   │   │   │   │   ├── ArsenalSectionHeaderLabel [Label]
│   │   │   │   │   │   │   │   ├── PrimaryWeaponDetailLabel [Label]
│   │   │   │   │   │   │   │   ├── SecondaryWeaponDetailLabel [Label]
│   │   │   │   │   │   │   │   ├── SpellsHeaderLabel [Label]
│   │   │   │   │   │   │   │   ├── SpellsBadgesGrid [GridContainer]
│   │   │   │   ├── FooterHintLabel [Label]
```

- **Declaración:** `class_name MuseumScene` · `extends Node3D` (`1009` líneas totales)

**Constantes:**
```gdscript
const RUTA_PODIO_MUSEO: String = "res://scenes/levels/MuseumPodium.tscn"
const LONGITUD_MINIMA_GALERIA: float = 40.0
const ANCHO_GALERIA: float = 16.0
const ALTURA_GALERIA: float = 8.0
const Z_ENTRADA_GALERIA: float = 4.0
const Z_PRIMER_PODIO: float = -8.5
const ESPACIADO_FILAS_PODIOS: float = 6.5
const X_FILA_PODIO: float = 3.8
const ESPACIADO_COLUMNAS_M: float = 8.0
const MAX_LUCES_ANTORCHA_OPENGL: int = 6
const COLORES_INSIGNIA_HECHIZO: Dictionary = {
	"curacion": Color(0.24, 0.86, 0.42, 1.0),
	"bola_fuego": Color(0.98, 0.42, 0.12, 1.0),
	"rafaga_viento": Color(0.58, 0.92, 0.88, 1.0),
	"escudo_temporal": Color(0.36, 0.68, 0.98, 1.0),
	"aumento_velocidad": Color(0.98, 0.86, 0.26, 1.0),
	"explosion_helada": Color(0.44, 0.86, 1.0, 1.0),
	"invocacion_menor": Color(0.72, 0.42, 0.96, 1.0),
	"pulso_sagrado": Color(1.0, 0.92, 0.52, 1.0),
	"caida_rayos": Color(0.32, 0.76, 1.0, 1.0),
}
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var instanciar_jugador_automaticamente: bool = true
@export var ordenar_por_xp_inicial: bool = true
@onready var arquitectura_galeria: Node3D = $GalleryArchitecture
@onready var cuerpo_suelo: StaticBody3D = $GalleryArchitecture/FloorBody
@onready var colision_suelo: CollisionShape3D = $GalleryArchitecture/FloorBody/FloorCollision
@onready var malla_suelo: MeshInstance3D = $GalleryArchitecture/FloorBody/FloorMesh
@onready var malla_alfombra: MeshInstance3D = $GalleryArchitecture/FloorBody/CarpetRunnerMesh
@onready var cuerpo_techo: StaticBody3D = $GalleryArchitecture/CeilingBody
@onready var colision_techo: CollisionShape3D = $GalleryArchitecture/CeilingBody/CeilingCollision
@onready var malla_techo: MeshInstance3D = $GalleryArchitecture/CeilingBody/CeilingMesh
@onready var pared_oeste: StaticBody3D = $GalleryArchitecture/WestWallBody
@onready var colision_pared_oeste: CollisionShape3D = $GalleryArchitecture/WestWallBody/WallCollision
@onready var malla_pared_oeste: MeshInstance3D = $GalleryArchitecture/WestWallBody/WallMesh
@onready var pared_este: StaticBody3D = $GalleryArchitecture/EastWallBody
@onready var colision_pared_este: CollisionShape3D = $GalleryArchitecture/EastWallBody/WallCollision
@onready var malla_pared_este: MeshInstance3D = $GalleryArchitecture/EastWallBody/WallMesh
@onready var pared_entrada_sur: StaticBody3D = $GalleryArchitecture/SouthEntranceWallBody
@onready var pared_fondo_norte: StaticBody3D = $GalleryArchitecture/NorthEndWallBody
@onready var contenedor_columnas: Node3D = $GalleryArchitecture/ColumnsContainer
@onready var contenedor_antorchas: Node3D = $GalleryArchitecture/TorchesContainer
@onready var punto_spawn_jugador: Marker3D = $PlayerSpawnPoint
@onready var atril_ordenamiento: StaticBody3D = $SortingLectern
@onready var etiqueta_atril_3d: Label3D = $SortingLectern/LecternLabel3D
@onready var pedestal_galeria_vacia: Node3D = $EmptyHallPedestal
@onready var etiqueta_galeria_vacia_3d: Label3D = $EmptyHallPedestal/EmptyHallLabel3D
@onready var contenedor_podios: Node3D = $PodiumsContainer
@onready var capa_hud_inspeccion: CanvasLayer = $InspectionHUDLayer
@onready var etiqueta_modo_orden_hud: Label = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/SortModeStatusLabel
@onready var boton_alternar_orden_hud: Button = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/SortToggleButton
@onready var boton_demo_vacio_hud: Button = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/PreviewDemoButton
@onready var boton_volver_menu_hud: Button = $InspectionHUDLayer/TopBarPanel/TopBarMargin/TopBarHBox/ReturnToMainMenuButton
@onready var etiqueta_aviso_proximidad: Label = $InspectionHUDLayer/ProximityPromptLabel
@onready var panel_inspeccion: PanelContainer = $InspectionHUDLayer/InspectionPanel
@onready var etiqueta_titulo_panel: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/HeaderHBox/RunTitleLabel
@onready var boton_cerrar_panel: Button = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/HeaderHBox/CloseInspectionButton
@onready var etiqueta_resultado_incursion: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/ResultStatusLabel
@onready var etiqueta_mapa_jugado: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/SummaryGrid/MapValueLabel
@onready var etiqueta_dificultad_xp: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/SummaryGrid/DifficultyValueLabel
@onready var etiqueta_tiempo_total: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/SummaryBlockPanel/SummaryMargin/SummaryVBox/SummaryGrid/DurationValueLabel
@onready var etiqueta_clase_personaje: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/ClassValueLabel
@onready var etiqueta_nivel_final: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/LevelValueLabel
@onready var etiqueta_xp_total: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/TotalXPValueLabel
@onready var etiqueta_combo_maximo: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/ProgressGrid/MaxComboValueLabel
@onready var etiqueta_vida_max: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/MaxHealthValueLabel
@onready var etiqueta_energia_max: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/MaxStaminaValueLabel
@onready var etiqueta_titulo_recurso_esp: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/SpecialResourceTitleLabel
@onready var etiqueta_mana_max: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/MaxManaValueLabel
@onready var etiqueta_mult_dano: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/DamageMultValueLabel
@onready var etiqueta_vidas_extra: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/LeftColumnVBox/CharacterBlockPanel/CharacterMargin/CharacterVBox/FinalStatsGrid/ExtraLivesValueLabel
@onready var etiqueta_arma_principal_detalle: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel/ArsenalMargin/ArsenalVBox/PrimaryWeaponDetailLabel
@onready var etiqueta_arma_secundaria_detalle: Label = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel/ArsenalMargin/ArsenalVBox/SecondaryWeaponDetailLabel
@onready var grilla_insignias_hechizos: GridContainer = $InspectionHUDLayer/InspectionPanel/PanelMargin/MainVBox/BlocksHBox/ArsenalBlockPanel/ArsenalMargin/ArsenalVBox/SpellsBadgesGrid
var ordenar_por_xp: bool = true
var longitud_galeria_actual: float = LONGITUD_MINIMA_GALERIA
var panel_inspeccion_abierto: bool = false
var datos_inspeccion_actual: Dictionary = {}
var podios_instanciados: Array[MuseumPodium] = []
var jugador_instanciado: PlayerBase = null
var _escena_podio: PackedScene = null
var _podio_cercano_actual: MuseumPodium = null
var _frame_apertura_panel: int = -1
var _partidas_demostracion_temporales: Array[Dictionary] = []
```

**Catálogo completo de métodos (40 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L127-L172 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L173-L177 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L178-L193 | Método de lógica interna del módulo. |
| `func _unhandled_input(event: InputEvent) -> void:` | L194-L215 | Método de lógica interna del módulo. |
| `func reconstruir_podios(modo_orden_xp: bool) -> void:` | L216-L263 | [nodos(.name)="MuseumPodium_%02d_%s"] |
| `func alternar_modo_ordenamiento() -> void:` | L264-L267 | Método de lógica interna del módulo. |
| `func mostrar_panel_inspeccion(datos: Dictionary) -> void:` | L268-L282 | Método de lógica interna del módulo. |
| `func cerrar_panel_inspeccion() -> void:` | L283-L296 | [emite=SignalBus.podio_museo_cerrado] |
| `func obtener_podios_instanciados() -> Array[MuseumPodium]:` | L297-L300 | Método de lógica interna del módulo. |
| `func generar_partidas_demostracion_temporal() -> void:` | L301-L394 | Método de lógica interna del módulo. |
| `func _poblar_tres_bloques_telemetria(datos: Dictionary) -> void:` | L395-L490 | Método de lógica interna del módulo. |
| `func _formatear_detalle_arma(titulo_slot: String, datos_arma: Dictionary) -> String:` | L491-L526 | Método de lógica interna del módulo. |
| `func _poblar_insignias_hechizos_y_objetos(datos: Dictionary) -> void:` | L527-L574 | [nodos(.name)="NoSpellsBadgeLabel"] |
| `func _crear_insignia_pixel_art(texto: String, color_principal: Color) -> PanelContainer:` | L575-L619 | [nodos(.name)="SpellBadgePanel", "BadgeTitleLabel"] |
| `func _ajustar_arquitectura_galeria(largo_m: float) -> void:` | L620-L684 | Método de lógica interna del módulo. |
| `func _reconstruir_columnas_y_antorchas(largo_m: float) -> void:` | L685-L784 | [nodos(.name)="VaultArchBeam_%02d", "StoneColumn_%02d_%s", "WallTorch_%02d_%s", "TorchBracketMesh"] |
| `func _obtener_registros_ordenados(por_xp_descendente: bool) -> Array[Dictionary]:` | L785-L799 | Método de lógica interna del módulo. |
| `func _comparar_por_xp_descendente(a: Dictionary, b: Dictionary) -> bool:` | L800-L811 | Método de lógica interna del módulo. |
| `func _comparar_por_orden_cronologico(a: Dictionary, b: Dictionary) -> bool:` | L812-L819 | Método de lógica interna del módulo. |
| `func _extraer_indice_cronologico_id(datos: Dictionary) -> int:` | L820-L829 | Método de lógica interna del módulo. |
| `func _inicializar_atril_ordenamiento() -> void:` | L830-L845 | Método de lógica interna del módulo. |
| `func _conectar_senales_museo() -> void:` | L846-L858 | Método de lógica interna del módulo. |
| `func _asegurar_jugador_sin_enemigos() -> void:` | L859-L879 | Método de lógica interna del módulo. |
| `func _instanciar_podio_individual() -> MuseumPodium:` | L880-L889 | Método de lógica interna del módulo. |
| `func _limpiar_podios_existentes() -> void:` | L890-L897 | Método de lógica interna del módulo. |
| `func _on_podio_museo_inspeccionado(datos_partida: Dictionary) -> void:` | L898-L901 | Método de lógica interna del módulo. |
| `func _on_podio_proximidad_cambiada(podio: MuseumPodium, jugador_cerca: bool) -> void:` | L902-L909 | Método de lógica interna del módulo. |
| `func _on_boton_alternar_orden_pressed() -> void:` | L910-L913 | Método de lógica interna del módulo. |
| `func _on_boton_demo_pressed() -> void:` | L914-L917 | Método de lógica interna del módulo. |
| `func _on_boton_volver_menu_pressed() -> void:` | L918-L921 | Método de lógica interna del módulo. |
| `func volver_al_menu_principal() -> void:` | L922-L927 | [escena=res://scenes/main/MainMenu.tscn] |
| `func _on_boton_cerrar_panel_pressed() -> void:` | L928-L931 | Método de lógica interna del módulo. |
| `func _actualizar_textos_modo_ordenamiento(cantidad_partidas: int) -> void:` | L932-L949 | Método de lógica interna del módulo. |
| `func _actualizar_aviso_proximidad_hud() -> void:` | L950-L963 | Método de lógica interna del módulo. |
| `func _aplicar_modo_raton_seguro(modo: Input.MouseMode) -> void:` | L964-L969 | Método de lógica interna del módulo. |
| `func _crear_material_piedra(color: Color) -> StandardMaterial3D:` | L970-L977 | Método de lógica interna del módulo. |
| `func _extraer_diccionario(contenedor: Dictionary, llave: String) -> Dictionary:` | L978-L985 | Método de lógica interna del módulo. |
| `func _formatear_nombre_mapa(mapa: String) -> String:` | L986-L995 | Método de lógica interna del módulo. |
| `func _formatear_nombre_dificultad(dificultad: String) -> String:` | L996-L1003 | Método de lógica interna del módulo. |
| `func _formatear_nombre_clase(clase: String) -> String:` | L1004-L1009 | Método de lógica interna del módulo. |

#### `class SortingLecternInteractable extends StaticBody3D`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var escena_museo: MuseumScene = null
```

**Catálogo completo de métodos (2 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L37-L40 | Método de lógica interna del módulo. |
| `func interactuar(_jugador: Node = null) -> void:` | L42-L51 | Método de lógica interna del módulo. |

### `scenes/levels/MuseumPodium.gd` (Podio 3D del Museo con ClassGLBMannequin (Victoria/Derrota))

**Jerarquía exacta de nodos en `scenes/levels/MuseumPodium.tscn`:**
```text
MuseumPodium [StaticBody3D] (script=res://scenes/levels/MuseumPodium.gd; groups=["interactables"])
├── CollisionShape3D [CollisionShape3D]
├── ProximityArea [Area3D] (monitoring=true, monitorable=false)
│   ├── ProximityCollision [CollisionShape3D]
├── PodiumVisuals [Node3D]
│   ├── StoneBaseMesh [MeshInstance3D]
│   │   ├── BasePlinthMesh [MeshInstance3D]
│   │   ├── TopCapitalMesh [MeshInstance3D]
│   ├── VictoryGoldTrim [Node3D]
│   │   ├── GoldCapitalRingMesh [MeshInstance3D]
│   │   ├── GoldBaseRingMesh [MeshInstance3D]
│   │   ├── GoldFrontPlaqueMesh [MeshInstance3D]
│   ├── DefeatCracksRoot [Node3D]
│   │   ├── CrackFrontMain [MeshInstance3D]
│   │   ├── CrackFrontBranch [MeshInstance3D]
│   │   ├── CrackRearBranch [MeshInstance3D]
│   ├── LightBeamMesh [MeshInstance3D]
├── CharacterMannequinPivot [Node3D]
│   ├── MannequinBody [Node3D]
│   ├── PrimaryWeaponMount [Node3D]
│   ├── SecondaryWeaponMount [Node3D]
├── FloatingLabel3D [Label3D]
```

- **Declaración:** `class_name MuseumPodium` · `extends StaticBody3D` (`647` líneas totales)

**Señales:**
```gdscript
signal proximidad_jugador_cambiada(podio: MuseumPodium, jugador_cerca: bool)
```

**Constantes:**
```gdscript
const COLOR_HAZ_VICTORIA: Color = Color(1.0, 0.85, 0.30, 0.22)
const COLOR_HAZ_DERROTA: Color = Color(0.35, 0.45, 0.85, 0.14)
const COLOR_PIEDRA_ESTATUA_DERROTA: Color = Color(0.48, 0.48, 0.52, 1.0)
const COLORES_CLASE_VIVOS: Dictionary = {
	"Caballero": Color(0.62, 0.74, 0.90, 1.0),
	"Barbaro": Color(0.82, 0.22, 0.18, 1.0),
	"Hechicero": Color(0.54, 0.24, 0.88, 1.0),
}
const COLORES_ELEMENTALES: Dictionary = {
	"fuego": Color(1.0, 0.42, 0.10, 0.42),
	"veneno": Color(0.28, 0.92, 0.32, 0.42),
	"electricidad": Color(0.30, 0.78, 1.0, 0.42),
	"sangrado": Color(0.88, 0.12, 0.18, 0.42),
}
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@onready var area_proximidad: Area3D = $ProximityArea
@onready var visuales_podio: Node3D = $PodiumVisuals
@onready var malla_base_piedra: MeshInstance3D = $PodiumVisuals/StoneBaseMesh
@onready var adornos_oro_victoria: Node3D = $PodiumVisuals/VictoryGoldTrim
@onready var grietas_derrota: Node3D = $PodiumVisuals/DefeatCracksRoot
@onready var malla_haz_luz: MeshInstance3D = $PodiumVisuals/LightBeamMesh
@onready var pivote_maniqui: Node3D = $CharacterMannequinPivot
@onready var cuerpo_maniqui: Node3D = $CharacterMannequinPivot/MannequinBody
@onready var soporte_arma_principal: Node3D = $CharacterMannequinPivot/PrimaryWeaponMount
@onready var soporte_arma_secundaria: Node3D = $CharacterMannequinPivot/SecondaryWeaponMount
@onready var etiqueta_flotante: Label3D = $FloatingLabel3D
var datos_partida: Dictionary = {}
var es_victoria: bool = false
var jugador_en_proximidad: bool = false
var color_haz_actual: Color = COLOR_HAZ_DERROTA
var color_maniqui_actual: Color = COLOR_PIEDRA_ESTATUA_DERROTA
var elemento_predominante_principal: String = ""
var elemento_predominante_secundaria: String = ""
var _texto_resumen_base: String = ""
var _material_haz_instancia: StandardMaterial3D = null
```

**Catálogo completo de métodos (19 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L49-L63 | Método de lógica interna del módulo. |
| `func configurar_podio(datos: Dictionary) -> void:` | L64-L72 | Método de lógica interna del módulo. |
| `func interactuar(_jugador: Node = null) -> void:` | L74-L84 | [emite=SignalBus.podio_museo_inspeccionado] |
| `func _aplicar_estado_visual_completo() -> void:` | L85-L117 | Método de lógica interna del módulo. |
| `func _construir_silueta_clase_maniqui(clase_jugada: String, modo_triunfo: bool) -> void:` | L118-L268 | [nodos(.name)="LegMesh_%s", "TorsoMesh", "HeadMesh", "KnightVisorCrestMesh"] |
| `func _construir_modelos_armas_en_maniqui(equipamiento: Dictionary, modo_triunfo: bool) -> void:` | L269-L350 | Método de lógica interna del módulo. |
| `func _construir_modelo_individual_arma(montura: Node3D, datos_arma: Dictionary, modo_triunfo: bool) -> String:` | L351-L500 | [nodos(.name)="WeaponModel_%s", "TwinAxe_%s", "ElementalAuraMesh"] |
| `func _on_proximidad_body_entered(cuerpo: Node3D) -> void:` | L501-L507 | [emite=proximidad_jugador_cambiada] |
| `func _on_proximidad_body_exited(cuerpo: Node3D) -> void:` | L508-L514 | [emite=proximidad_jugador_cambiada] |
| `func _actualizar_texto_etiqueta_flotante() -> void:` | L515-L532 | Método de lógica interna del módulo. |
| `static func extraer_xp_partida(datos: Dictionary) -> int:` | L533-L543 | Método de lógica interna del módulo. |
| `func _obtener_elemento_predominante(datos_arma: Dictionary) -> String:` | L544-L560 | Método de lógica interna del módulo. |
| `func _asegurar_material_unico_haz() -> void:` | L561-L572 | Método de lógica interna del módulo. |
| `func _crear_material_podio(color: Color, rugosidad: float, metalico: float, sin_sombreado: bool) -> StandardMaterial3D:` | L573-L583 | Método de lógica interna del módulo. |
| `func _agregar_caja(padre: Node3D, nombre: String, tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:` | L584-L595 | [nodos(.name)=nombre] |
| `func _agregar_esfera(padre: Node3D, nombre: String, radio: float, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:` | L596-L610 | [nodos(.name)=nombre] |
| `func _agregar_cilindro( padre: Node3D, nombre: String, r_sup: float, r_inf: float, alto: float, pos: Vector3, rot_deg: Vector3, mat: StandardMaterial3D ) -> MeshInstance3D:` | L611-L635 | [nodos(.name)=nombre] |
| `func _extraer_diccionario(contenedor: Dictionary, llave: String) -> Dictionary:` | L636-L643 | Método de lógica interna del módulo. |
| `func _limpiar_hijos(nodo: Node) -> void:` | L644-L647 | Método de lógica interna del módulo. |


---

## Sección 8: Interfaz de Usuario (`res://scenes/main/`) y Suite de Pruebas (`res://tests/AutomatedTestRunner.gd`)

### `scenes/main/UIKit.gd` (Fábrica visual medieval, temas, grupos UI y remapeo de controles)

- **Declaración:** `class_name UIKit` · `extends RefCounted` (`1006` líneas totales)

**Constantes:**
```gdscript
const RUTA_MENU_PRINCIPAL: String = "res://scenes/main/MainMenu.tscn"
const RUTA_MUSEO: String = "res://scenes/levels/MuseumScene.tscn"
const RUTAS_MAPAS: Dictionary = {
	"Bosque": "res://scenes/levels/LevelForest.tscn",
	"Montanas": "res://scenes/levels/LevelMountain.tscn",
	"Volcan": "res://scenes/levels/LevelVolcano.tscn",
}
const DIFICULTAD_POR_MAPA: Dictionary = {
	"Bosque": "Facil",
	"Montanas": "Medio",
	"Volcan": "Extremo",
}
const NOMBRES_MAPAS: Dictionary = {
	"Bosque": "Nivel 1: Bosque",
	"Montanas": "Nivel 2: Montañas y nieve",
	"Volcan": "Nivel 3: Volcán y lava",
}
const NOMBRES_CLASES: Dictionary = {
	"Caballero": "Caballero",
	"Barbaro": "Bárbaro",
	"Hechicero": "Hechicero",
}
const NOMBRES_DIFICULTADES: Dictionary = {
	"Facil": "Fácil",
	"Medio": "Medio",
	"Extremo": "Extremo",
}
const ETIQUETAS_ELEMENTOS: Dictionary = {
	"veneno": "Veneno",
	"electricidad": "Electricidad",
	"fuego": "Fuego",
	"sangrado": "Sangrado",
}
const RUTAS_INTERFAZ_COMBATE: Array[String] = [
	"res://scenes/main/HUD.tscn",
	"res://scenes/main/TabStatusPanel.tscn",
	"res://scenes/main/PauseMenu.tscn",
	"res://scenes/main/DeathVictoryScreen.tscn",
]
const RESOLUCIONES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]
const MODOS_PANTALLA: Array[String] = [
	"Ventana",
	"Pantalla completa",
	"Ventana completa sin bordes",
]
const GRUPO_HUD: StringName = &"ui_hud_combate"
const GRUPO_TAB_PANEL: StringName = &"ui_tab_status_panel"
const GRUPO_PAUSA: StringName = &"ui_pause_menu"
const GRUPO_PANTALLA_FINAL: StringName = &"ui_death_victory_screen"
const COLOR_FONDO_PANEL: Color = Color(0.07, 0.06, 0.09, 0.88)
const COLOR_BORDE: Color = Color(0.62, 0.48, 0.20, 1.0)
const COLOR_ORO: Color = Color(1.0, 0.82, 0.30, 1.0)
const COLOR_TEXTO: Color = Color(0.93, 0.89, 0.79, 1.0)
const COLOR_TEXTO_TENUE: Color = Color(0.62, 0.60, 0.56, 1.0)
const COLOR_PELIGRO: Color = Color(0.92, 0.25, 0.22, 1.0)
const COLOR_EXITO: Color = Color(0.45, 0.90, 0.40, 1.0)
const COLOR_PIZARRA_MEDIEVAL: Color = Color(0.11, 0.10, 0.09, 0.97)
const COLOR_HIERRO_FORJADO: Color = Color(0.20, 0.21, 0.24, 0.98)
const COLOR_BRONCE_ORLA: Color = Color(0.76, 0.58, 0.24, 1.0)
const ACCIONES_REASIGNABLES: Array[Dictionary] = [
	{"accion": "move_forward", "nombre": "Mover adelante"},
	{"accion": "move_backward", "nombre": "Mover atrás"},
	{"accion": "move_left", "nombre": "Mover izquierda"},
	{"accion": "move_right", "nombre": "Mover derecha"},
	{"accion": "jump", "nombre": "Saltar"},
	{"accion": "sprint_dash", "nombre": "Correr / Dash"},
	{"accion": "crouch_slide", "nombre": "Agacharse / Deslizarse"},
	{"accion": "attack_primary", "nombre": "Ataque principal"},
	{"accion": "action_secondary", "nombre": "Parry / Bloqueo / Magia pesada"},
	{"accion": "swap_weapon", "nombre": "Cambiar arma"},
	{"accion": "cast_interact", "nombre": "Lanzar hechizo / Interactuar"},
	{"accion": "toggle_camera", "nombre": "Cambiar cámara (1P/3P)"},
	{"accion": "status_panel", "nombre": "Panel de estado (Tab)"},
]
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
static var indice_resolucion_elegida: int = 0
static var auto_abrir_menu_nivel: bool = true
static var _controles_por_defecto: Dictionary = {}
```

**Catálogo completo de métodos (32 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `static func crear_stylebox(fondo: Color, borde: Color, grosor: int = 2, margen: int = 6, radio_esquina: int = 0) -> StyleBoxFlat:` | L102-L111 | Método de lógica interna del módulo. |
| `static func crear_panel(nombre: String, fondo: Color = COLOR_FONDO_PANEL, borde: Color = COLOR_BORDE) -> PanelContainer:` | L112-L119 | [nodos(.name)=nombre] |
| `static func crear_label(texto: String, tamano: int = 14, color: Color = COLOR_TEXTO) -> Label:` | L120-L130 | Método de lógica interna del módulo. |
| `static func crear_marco_ventana_medieval(nombre: String, titulo: String, tamano_minimo: Vector2 = Vector2(720.0, 460.0)) -> Dictionary:` | L131-L186 | [nodos(.name)=nombre, "RootVBox", "HeaderPlaque", "TitleLabel"] |
| `static func estilizar_boton(boton: Button, tamano: int = 16) -> void:` | L187-L208 | Método de lógica interna del módulo. |
| `static func crear_boton(texto: String, tamano: int = 16, minimo: Vector2 = Vector2(0.0, 36.0)) -> Button:` | L209-L216 | Método de lógica interna del módulo. |
| `static func crear_barra(color_relleno: Color, minimo: Vector2 = Vector2(180.0, 16.0)) -> ProgressBar:` | L217-L230 | Método de lógica interna del módulo. |
| `static func colorear_barra(barra: ProgressBar, color_relleno: Color) -> void:` | L231-L234 | Método de lógica interna del módulo. |
| `static func crear_separador_horizontal() -> ColorRect:` | L235-L242 | Método de lógica interna del módulo. |
| `static func crear_icono_emblema_carta(tipo_icono: String, color_tema: Color) -> Control:` | L243-L464 | [nodos(.name)="CardBackdropIcon"] |
| `static func nombre_mapa(mapa: String) -> String:` | L465-L468 | Método de lógica interna del módulo. |
| `static func nombre_clase(clase: String) -> String:` | L469-L472 | Método de lógica interna del módulo. |
| `static func nombre_dificultad(dificultad: String) -> String:` | L473-L476 | Método de lógica interna del módulo. |
| `static func formatear_stacks(arma: WeaponData) -> String:` | L477-L485 | Método de lógica interna del módulo. |
| `static func formatear_multiplicador(valor: float) -> String:` | L486-L493 | Método de lógica interna del módulo. |
| `static func es_headless() -> bool:` | L494-L497 | Método de lógica interna del módulo. |
| `static func aplicar_modo_raton(modo: Input.MouseMode) -> void:` | L498-L507 | Método de lógica interna del módulo. |
| `static func aplicar_resolucion(indice: int) -> void:` | L508-L527 | Método de lógica interna del módulo. |
| `static func aplicar_modo_pantalla(indice: int) -> void:` | L528-L548 | Método de lógica interna del módulo. |
| `static func obtener_indice_modo_pantalla() -> int:` | L549-L559 | Método de lógica interna del módulo. |
| `static func obtener_indice_resolucion() -> int:` | L560-L569 | Método de lógica interna del módulo. |
| `static func construir_ajustes(padre: Container) -> Dictionary:` | L570-L607 | Método de lógica interna del módulo. |
| `static func asegurar_snapshot_controles_defecto() -> void:` | L676-L688 | Método de lógica interna del módulo. |
| `static func obtener_texto_accion(accion: String) -> String:` | L689-L727 | Método de lógica interna del módulo. |
| `static func reasignar_accion_input(accion: String, nuevo_evento: InputEvent) -> bool:` | L728-L763 | Método de lógica interna del módulo. |
| `static func restaurar_controles_por_defecto() -> void:` | L764-L780 | Método de lógica interna del módulo. |
| `static func exportar_controles_actuales() -> Dictionary:` | L781-L807 | Método de lógica interna del módulo. |
| `static func aplicar_controles_guardados(datos: Dictionary) -> void:` | L808-L842 | Método de lógica interna del módulo. |
| `static func construir_seccion_controles(padre: Container, altura_scroll: float = 170.0) -> Dictionary:` | L843-L919 | [nodos(.name)="ControlsTitleRow", "ControlsSectionTitle", "ControlsScrollContainer", "ControlsVBox"] |
| `static func _agregar_fila_slider(padre: Container, titulo: String, nombre_nodo: String, valor_unitario: float, al_cambiar: Callable) -> HSlider:` | L920-L952 | [nodos(.name)=nombre_nodo] |
| `static func _agregar_fila_opciones(padre: Container, titulo: String, nombre_nodo: String, textos: Array[String], indice_inicial: int, al_elegir: Callable) -> OptionButton:` | L953-L984 | [nodos(.name)=nombre_nodo] |
| `static func instanciar_interfaz_combate(nivel: Node) -> Array[Node]:` | L985-L1006 | Método de lógica interna del módulo. |

#### `class RebindInputCapturer extends Node`

**Variables (`@export`, `@onready` y estado):**
```gdscript
var accion_actual: String = ""
var boton_activo: Button = null
var botones_mapa: Dictionary = {}
```

**Catálogo completo de métodos (6 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L613-L616 | [grupos=[ui_rebind_capturers]] |
| `func esta_capturando() -> bool:` | L617-L619 | Método de lógica interna del módulo. |
| `func iniciar_captura(accion: String, boton: Button, todos_botones: Dictionary) -> void:` | L620-L625 | Método de lógica interna del módulo. |
| `func cancelar_captura() -> void:` | L626-L633 | Método de lógica interna del módulo. |
| `func refrescar_textos() -> void:` | L634-L639 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L640-L675 | Método de lógica interna del módulo. |

### `scenes/main/HUD.gd` (HUD de combate, crosshair dinámico, recuadro 3D de arma, 3 modales y DebugSandbox)

**Jerarquía exacta de nodos en `scenes/main/HUD.tscn`:**
```text
HUD [CanvasLayer] (script=res://scenes/main/HUD.gd; process_mode=3)
```

- **Declaración:** `class_name HUD` · `extends CanvasLayer` (`2730` líneas totales)

**Constantes:**
```gdscript
const TOTAL_RONDAS_INCURSION: int = 10
const TOTAL_RANURAS_HECHIZOS: int = 9
const DURACION_AVISO_COMBATE_S: float = 1.8
const INTERVALO_SONDEO_HECHIZOS_S: float = 0.30
const TECLA_MENU_NIVEL: Key = KEY_U
const DELAY_APERTURA_SUBIDA_NIVEL_S: float = 0.45
const COOLDOWN_SEGURIDAD_CARTAS_S: float = 0.65
const COLOR_VIDA: Color = Color(0.82, 0.16, 0.20, 1.0)
const COLOR_ENERGIA: Color = Color(0.95, 0.80, 0.18, 1.0)
const COLOR_MANA: Color = Color(0.22, 0.48, 0.98, 1.0)
const COLOR_RABIA: Color = Color(0.92, 0.38, 0.10, 1.0)
const COLOR_BERSERKER: Color = Color(1.0, 0.68, 0.08, 1.0)
const COLOR_XP: Color = Color(0.55, 0.35, 0.90, 1.0)
const COLOR_COMBO: Color = Color(0.95, 0.55, 0.12, 1.0)
const COLOR_JEFE: Color = Color(0.70, 0.08, 0.55, 1.0)
const DEFINICION_MEJORAS_NIVEL: Array[Dictionary] = [
	{
		"tipo": "vida",
		"categoria": "MEJORA DE PERSONAJE",
		"titulo": "Vitalidad Robusta",
		"icono": "corazon",
		"color": Color(0.92, 0.22, 0.26, 1.0),
		"descripcion": "Incrementa permanentemente tu reserva de salud máxima para resistir emboscadas.",
		"texto": "+20 HP Salud máxima",
	},
	{
		"tipo": "energia",
		"categoria": "MEJORA DE PERSONAJE",
		"titulo": "Pulmones de Acero",
		"icono": "rayo_energia",
		"color": Color(0.96, 0.80, 0.18, 1.0),
		"descripcion": "Aumenta tu energía máxima para correr, bloquear y atacar cuerpo a cuerpo.",
		"texto": "+20 Energía máxima",
	},
	{
		"tipo": "dano",
		"categoria": "PODER DE COMBATE",
		"titulo": "Fuerza Letal",
		"icono": "espadas",
		"color": Color(1.0, 0.48, 0.16, 1.0),
		"descripcion": "Aumenta el multiplicador global de todo tu daño físico y mágico.",
		"texto": "+15% Daño global",
	},
	{
		"tipo": "regeneracion",
		"categoria": "HABILIDAD PASIVA",
		"titulo": "Sangre Regenerativa",
		"icono": "hoja_regen",
		"color": Color(0.28, 0.88, 0.44, 1.0),
		"descripcion": "Acelera la regeneración pasiva de salud tras salir de combate (4.0 s sin daño).",
		"texto": "+0.8 HP/s Regeneración",
	},
	{
		"tipo": "dash_extra",
		"categoria": "MOVILIDAD TÁCTICA",
		"titulo": "Paso Fantasma",
		"icono": "botas_dash",
		"color": Color(0.32, 0.86, 0.98, 1.0),
		"descripcion": "Añade una carga adicional de esquive rápido (Dash) con frames de invulnerabilidad.",
		"texto": "+1 Carga de Dash",
	},
	{
		"tipo": "salto_extra",
		"categoria": "MOVILIDAD AÉREA",
		"titulo": "Salto Céfiros",
		"icono": "alas_salto",
		"color": Color(0.62, 0.92, 0.78, 1.0),
		"descripcion": "Otorga una oportunidad adicional de saltar en el aire para mantener el multiplicador aéreo.",
		"texto": "+1 Salto en el aire",
	},
	{
		"tipo": "mana",
		"categoria": "PODER ARCANO",
		"titulo": "Pozo Astral",
		"icono": "cristal_mana",
		"color": Color(0.28, 0.56, 1.0, 1.0),
		"descripcion": "Expande tu reserva de maná para lanzar más hechizos y usar armas secundarias.",
		"texto": "+25 Maná máximo",
	},
	{
		"tipo": "berserker",
		"categoria": "FURIA PASIVA",
		"titulo": "Frenesí Inmortal",
		"icono": "llama_rabia",
		"color": Color(0.98, 0.36, 0.12, 1.0),
		"descripcion": "Extiende la duración activa del Modo Berserker al llenar la barra de Rabia.",
		"texto": "+2.5 s Modo Berserker",
	},
	{
		"tipo": "vida_extra",
		"categoria": "RELIQUIA LEGENDARIA",
		"titulo": "Sello de Resurrección",
		"icono": "halo_vida",
		"color": Color(1.0, 0.86, 0.28, 1.0),
		"descripcion": "Otorga 1 token para revivir al morir con el 100% de salud y 3 s de invulnerabilidad.",
		"texto": "+1 Vida Extra",
	},
]
const DEFINICION_MEJORAS_ARMA: Array[Dictionary] = [
	{
		"tipo": "velocidad",
		"categoria": "MEJORA DE ARMA",
		"titulo": "Filo Ligero",
		"icono": "velocidad_arma",
		"color": Color(0.35, 0.85, 0.95, 1.0),
		"descripcion": "Aligera el peso y balance del arma para reducir el tiempo entre golpes consecutivos.",
		"texto": "1) +12% Velocidad de ataque",
	},
	{
		"tipo": "dano",
		"categoria": "MEJORA DE ARMA",
		"titulo": "Acero Templado",
		"icono": "yunque_fuerza",
		"color": Color(1.0, 0.52, 0.18, 1.0),
		"descripcion": "Aumenta la penetración y el daño base de impacto de este armamento.",
		"texto": "2) +15% Daño",
	},
	{
		"tipo": "elemental_aleatorio",
		"categoria": "ENCANTAMIENTO",
		"titulo": "Infusión Elemental",
		"icono": "espiral_elemental",
		"color": Color(0.85, 0.42, 0.98, 1.0),
		"descripcion": "Infunde un efecto de estado aleatorio (Veneno, Fuego, Rayo o Sangrado) que se acumula con cada golpe.",
		"texto": "3) +1 Efecto elemental aleatorio",
	},
]
const COLOR_CROSSHAIR_NORMAL: Color = Color(0.95, 0.92, 0.85, 0.88)
const COLOR_CROSSHAIR_EN_RANGO: Color = Color(1.0, 0.24, 0.20, 1.0)
const COLOR_CROSSHAIR_PARRY: Color = Color(1.0, 0.88, 0.18, 1.0)
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var raiz_ui: Control = null
var panel_superior_izquierdo: PanelContainer = null
var panel_superior_central: PanelContainer = null
var panel_derecho: PanelContainer = null
var panel_inferior: PanelContainer = null
var crosshair_central: Control = null
var _estado_rango_crosshair: bool = false
var _rect_cross_top: ColorRect = null
var _rect_cross_bot: ColorRect = null
var _rect_cross_left: ColorRect = null
var _rect_cross_right: ColorRect = null
var _rect_cross_center: ColorRect = null
var barra_salud: ProgressBar = null
var barra_energia: ProgressBar = null
var barra_recurso: ProgressBar = null
var etiqueta_recurso_titulo: Label = null
var etiqueta_berserker: Label = null
var contenedor_pips_dash: HBoxContainer = null
var etiqueta_aviso_combate: Label = null
var etiqueta_escudo_inhabilitado: Label = null
var etiqueta_ronda: Label = null
var etiqueta_tiempo: Label = null
var etiqueta_camara: Label = null
var panel_jefe: PanelContainer = null
var etiqueta_nombre_jefe: Label = null
var barra_jefe: ProgressBar = null
var panel_combo: Control = null
var etiqueta_combo: Label = null
var barra_combo: ProgressBar = null
var etiqueta_nivel: Label = null
var barra_xp: ProgressBar = null
var etiqueta_aviso_mejora: Label = null
var etiqueta_arma_activa: Label = null
var etiqueta_arma_reserva: Label = null
var etiqueta_titulo_hechizos: Label = null
var ranuras_panel: Array[PanelContainer] = []
var ranuras_nombre: Array[Label] = []
var ranuras_cooldown: Array[Label] = []
var panel_recuadro_arma_3d: PanelContainer = null
var etiqueta_slot_arma_box: Label = null
var subviewport_container_arma_3d: SubViewportContainer = null
var viewport_arma_3d: SubViewport = null
var pivote_arma_hud_3d: Node3D = null
var etiqueta_nombre_arma_box: Label = null
var _arma_mostrada_hud_ref: WeaponData = null
var _nivel_arma_mostrada_hud: int = -1
var modal_subida_nivel: Control = null
var modal_mejora_arma: Control = null
var modal_altar: Control = null
var etiqueta_puntos_nivel: Label = null
var etiqueta_feedback_nivel: Label = null
var botones_mejora_nivel: Dictionary = {}
var boton_objetivo_principal: Button = null
var boton_objetivo_secundaria: Button = null
var botones_opcion_arma: Dictionary = {}
var _es_arma_objetivo_principal_aleatoria: bool = true
var etiqueta_arma_elegida_azar: Label = null
var paneles_cartas_nivel: Dictionary = {}
var paneles_cartas_arma: Dictionary = {}
var etiqueta_subtitulo_altar: Label = null
var contenedor_opciones_altar: VBoxContainer = null
var _modal_activo: String = ""
var _modal_pauso_arbol: bool = false
var _mejoras_arma_pendientes: int = 0
var _nodos_mejora_pendientes: Array = []
var _nodo_mejora_actual: WeaponUpgradeNode = null
var _altares_pendientes: Array[Dictionary] = []
var _altar_actual: RaidAltar = null
var _tiempo_aviso_combate: float = 0.0
var _tiempo_escudo_restante: float = 0.0
var _tiempo_berserker_restante: float = 0.0
var _berserker_activo: bool = false
var _tipo_recurso_actual: String = "Mana"
var _indice_hechizo_seleccionado: int = 0
var _cooldowns_hechizos: Dictionary = {}
var _cantidad_hechizos_cacheada: int = -1
var _tiempo_sondeo_hechizos: float = 0.0
var _tiempo_flash: float = 0.0
var _maximo_dash_pips: int = 0
var _tiempo_ronda_banner: float = 3.0
var _tiempo_anuncio_ronda: float = 0.0
var _opciones_nivel_actuales: Array[String] = []
var _temporizador_apertura_nivel: float = 0.0
var _cooldown_seguridad_cartas: float = 0.0
var _etiqueta_cooldown_cartas: Label = null
var boton_abrir_debug_hud: Button = null
var overlay_debug_sandbox: Control = null
var panel_debug_sandbox: PanelContainer = null
var chk_debug_vida_infinita: CheckButton = null
var chk_debug_vuelo: CheckButton = null
var chk_debug_pacificos: CheckButton = null
var selector_armas_debug: OptionButton = null
var _ids_armas_selector_debug: Array[String] = []
var etiqueta_estado_sandbox_debug: Label = null
var _progreso_konami_hud_flechas: int = 0
var _progreso_konami_hud_wasd: int = 0
var _debug_pauso_arbol: bool = false
```

**Catálogo completo de métodos (109 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L257-L268 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L269-L274 | Método de lógica interna del módulo. |
| `func _process(delta: float) -> void:` | L275-L324 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L325-L363 | Método de lógica interna del módulo. |
| `func _unhandled_input(event: InputEvent) -> void:` | L364-L403 | Método de lógica interna del módulo. |
| `func hay_modal_abierto() -> bool:` | L404-L407 | Método de lógica interna del módulo. |
| `func tiene_interfaz_interactiva_abierta() -> bool:` | L408-L411 | Método de lógica interna del módulo. |
| `func obtener_modal_activo() -> String:` | L412-L415 | Método de lógica interna del módulo. |
| `func abrir_modal_subida_nivel() -> void:` | L416-L425 | Método de lógica interna del módulo. |
| `func abrir_modal_mejora_arma(nodo: WeaponUpgradeNode = null) -> void:` | L426-L433 | Método de lógica interna del módulo. |
| `func abrir_modal_altar(opciones: Array[Dictionary], altar: RaidAltar) -> void:` | L434-L441 | Método de lógica interna del módulo. |
| `func cerrar_modal_activo() -> void:` | L442-L451 | Método de lógica interna del módulo. |
| `func cerrar_todos_los_modales_sin_restaurar() -> void:` | L452-L463 | Método de lógica interna del módulo. |
| `func aplicar_mejora_nivel(tipo_mejora: String) -> bool:` | L464-L485 | Método de lógica interna del módulo. |
| `func aplicar_mejora_arma_modal(es_principal: bool, tipo_mejora: String) -> void:` | L486-L499 | Método de lógica interna del módulo. |
| `func elegir_opcion_altar(indice: int) -> void:` | L500-L516 | Método de lógica interna del módulo. |
| `func _construir_interfaz() -> void:` | L517-L617 | [nodos(.name)="HUDRoot", "CenterCrosshair", "HUDMargin", "HUDColumn"] |
| `func _configurar_mouse_ignore_hud(nodo: Node) -> void:` | L618-L630 | Método de lógica interna del módulo. |
| `func _construir_combo_esquina_inferior_derecha() -> void:` | L631-L741 | [nodos(.name)="BottomRightHUDContainer", "ComboLabel", "ComboTimerBar", "EquippedWeapon3DBox"] |
| `func _crear_espaciador_horizontal() -> Control:` | L742-L748 | Método de lógica interna del módulo. |
| `func _crear_barra_con_texto(nombre: String, color: Color, minimo: Vector2) -> ProgressBar:` | L749-L764 | [nodos(.name)=nombre, "ValueLabel"] |
| `func _construir_panel_progreso_izquierdo() -> PanelContainer:` | L765-L794 | [nodos(.name)="ProgressPanel", "ProgressVBox", "LevelLabel", "LevelUpNoticeLabel"] |
| `func _construir_panel_estado() -> PanelContainer:` | L795-L855 | [nodos(.name)="PlayerStatusPanel", "StatusVBox", "DashRow", "DashPips"] |
| `func _construir_panel_central() -> PanelContainer:` | L856-L912 | [nodos(.name)="RoundInfoPanel", "RoundVBox", "TimeLabel", "DebugToggleButton"] |
| `func _construir_panel_derecho() -> PanelContainer:` | L913-L917 | Método de lógica interna del módulo. |
| `func _construir_panel_inferior() -> PanelContainer:` | L918-L1003 | [nodos(.name)="WeaponsSpellsPanel", "BottomRow", "WeaponsVBox", "ActiveWeaponLabel"] |
| `func _construir_modal_base(nombre: String, titulo: String, ancho: float) -> Dictionary:` | L1004-L1060 | [nodos(.name)=nombre, "DimBackground", "CenterContainer", "ModalFloatingContent"] |
| `func _construir_modal_subida_nivel() -> Control:` | L1061-L1104 | [nodos(.name)="PointsLabel", "LevelCardsRow", "FeedbackLabel", "CloseButton"] |
| `func _construir_modal_mejora_arma() -> Control:` | L1105-L1157 | [nodos(.name)="RandomWeaponLabel", "TargetRow", "TargetPrimaryButton", "TargetSecondaryButton"] |
| `func _crear_carta_vertical_interactiva(tipo: String, definicion: Dictionary, callback: Callable, es_mejora_arma: bool) -> Dictionary:` | L1158-L1262 | [nodos(.name)="Card_", "CategoryLabel", "CardTitleLabel", "DescriptionLabel"] |
| `func _on_carta_mouse_entered(carta: PanelContainer, icono_fondo: Control, _color_tema: Color) -> void:` | L1263-L1273 | Método de lógica interna del módulo. |
| `func _on_carta_mouse_exited(carta: PanelContainer, icono_fondo: Control, color_tema: Color) -> void:` | L1274-L1284 | Método de lógica interna del módulo. |
| `func _construir_modal_altar() -> Control:` | L1285-L1312 | [nodos(.name)="SubtitleLabel", "OptionsVBox", "LaterButton"] |
| `func _conectar_senales_globales() -> void:` | L1313-L1339 | Método de lógica interna del módulo. |
| `func _conectar_interactuables_existentes() -> void:` | L1340-L1344 | Método de lógica interna del módulo. |
| `func _on_nodo_agregado(nodo: Node) -> void:` | L1345-L1349 | Método de lógica interna del módulo. |
| `func _conectar_interactuable(nodo: Node) -> void:` | L1350-L1365 | Método de lógica interna del módulo. |
| `func _sincronizar_estado_inicial() -> void:` | L1366-L1398 | Método de lógica interna del módulo. |
| `func _actualizar_barra(barra: ProgressBar, actual: float, maximo: float) -> void:` | L1399-L1409 | Método de lógica interna del módulo. |
| `func _on_salud_cambiada(actual: float, maxima: float) -> void:` | L1410-L1413 | Método de lógica interna del módulo. |
| `func _on_energia_cambiada(actual: float, maxima: float) -> void:` | L1414-L1417 | Método de lógica interna del módulo. |
| `func _on_recurso_especial_cambiado(actual: float, maximo: float, tipo_recurso: String) -> void:` | L1418-L1427 | Método de lógica interna del módulo. |
| `func _aplicar_color_recurso() -> void:` | L1428-L1436 | Método de lógica interna del módulo. |
| `func _on_modo_berserker_estado(activo: bool, duracion: float) -> void:` | L1437-L1445 | Método de lógica interna del módulo. |
| `func _on_cargas_dash_cambiadas(cargas_actuales: int, cargas_maximas: int) -> void:` | L1446-L1467 | [nodos(.name)="DashPip%d"] |
| `func _on_camara_alternada(es_primera_persona: bool) -> void:` | L1468-L1471 | Método de lógica interna del módulo. |
| `func _on_parry_ejecutado(exitoso: bool) -> void:` | L1472-L1478 | Método de lógica interna del módulo. |
| `func _on_escudo_inhabilitado(tiempo_enfriamiento: float) -> void:` | L1479-L1484 | Método de lógica interna del módulo. |
| `func _mostrar_aviso(texto: String, color: Color) -> void:` | L1485-L1497 | Método de lógica interna del módulo. |
| `func _on_ronda_iniciada(numero_ronda: int, _total_enemigos: int) -> void:` | L1498-L1509 | Método de lógica interna del módulo. |
| `func _on_ronda_completada(numero_ronda: int) -> void:` | L1510-L1520 | Método de lógica interna del módulo. |
| `func _on_jefe_aparecido(nombre_jefe: String, vida_maxima: float) -> void:` | L1521-L1526 | Método de lógica interna del módulo. |
| `func _on_jefe_salud_cambiada(vida_actual: float, vida_maxima: float) -> void:` | L1527-L1534 | Método de lógica interna del módulo. |
| `func _on_combo_actualizado(combo_actual: int, tiempo_restante: float) -> void:` | L1535-L1543 | Método de lógica interna del módulo. |
| `func _on_experiencia_ganada(_xp_ganada: int, xp_actual: int, xp_requerida: int) -> void:` | L1544-L1552 | Método de lógica interna del módulo. |
| `func _on_nivel_subido(nuevo_nivel: int, _puntos_disponibles: int) -> void:` | L1553-L1560 | Método de lógica interna del módulo. |
| `func _actualizar_aviso_mejora() -> void:` | L1561-L1569 | Método de lógica interna del módulo. |
| `func _animar_aviso_mejora() -> void:` | L1570-L1579 | Método de lógica interna del módulo. |
| `func _formatear_arma(prefijo: String, arma: WeaponData) -> String:` | L1580-L1585 | Método de lógica interna del módulo. |
| `func _on_arma_cambiada(arma_activa: WeaponData, arma_secundaria: WeaponData) -> void:` | L1586-L1593 | Método de lógica interna del módulo. |
| `func _actualizar_recuadro_arma_3d(arma: WeaponData, jugador_nodo: Node = null) -> void:` | L1594-L1622 | Método de lógica interna del módulo. |
| `func _crear_malla_arma_procedural_hud(arma: WeaponData) -> Node3D:` | L1623-L1736 | [nodos(.name)="HUDWeaponModel"] |
| `func _agregar_box_hud(padre: Node3D, tam: Vector3, pos: Vector3, mat: Material) -> void:` | L1737-L1746 | Método de lógica interna del módulo. |
| `func _agregar_cylinder_hud(padre: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:` | L1747-L1761 | Método de lógica interna del módulo. |
| `func _agregar_sphere_hud(padre: Node3D, r: float, pos: Vector3, mat: Material) -> void:` | L1762-L1774 | Método de lógica interna del módulo. |
| `func _on_hechizo_seleccionado(_hechizo: SpellData, indice: int) -> void:` | L1775-L1780 | Método de lógica interna del módulo. |
| `func _on_hechizo_lanzado(hechizo: SpellData, cooldown_efectivo: float) -> void:` | L1781-L1786 | Método de lógica interna del módulo. |
| `func _refrescar_ranuras_hechizos() -> void:` | L1787-L1817 | Método de lógica interna del módulo. |
| `func _actualizar_reloj() -> void:` | L1818-L1822 | Método de lógica interna del módulo. |
| `func _actualizar_temporizadores(delta: float) -> void:` | L1823-L1849 | Método de lógica interna del módulo. |
| `func _actualizar_textos_cooldown_hechizos() -> void:` | L1850-L1864 | Método de lógica interna del módulo. |
| `func _mostrar_modal(identificador: String) -> void:` | L1865-L1884 | Método de lógica interna del módulo. |
| `func _ocultar_overlays() -> void:` | L1885-L1895 | Método de lógica interna del módulo. |
| `func _procesar_pendientes() -> void:` | L1896-L1929 | Método de lógica interna del módulo. |
| `func _restaurar_estado_juego() -> void:` | L1930-L1937 | Método de lógica interna del módulo. |
| `func _extraer_nodo_mejora_valido() -> WeaponUpgradeNode:` | L1938-L1948 | Método de lógica interna del módulo. |
| `func _on_material_arma_recolectado() -> void:` | L1949-L1953 | Método de lógica interna del módulo. |
| `func _on_mejora_arma_pendiente(nodo: WeaponUpgradeNode) -> void:` | L1954-L1958 | Método de lógica interna del módulo. |
| `func _on_altar_opciones_generadas(opciones: Array[Dictionary], altar: RaidAltar) -> void:` | L1959-L1968 | Método de lógica interna del módulo. |
| `func _on_altar_incursion_activado(ronda_actual: int) -> void:` | L1969-L1972 | Método de lógica interna del módulo. |
| `func _on_jugador_sin_salud(_tiene_vida_extra: bool) -> void:` | L1973-L1976 | Método de lógica interna del módulo. |
| `func _on_incursion_finalizada(_victoria: bool, _registro: Dictionary) -> void:` | L1977-L1984 | Método de lógica interna del módulo. |
| `func _generar_tres_opciones_aleatorias_nivel() -> Array[String]:` | L1985-L2020 | Método de lógica interna del módulo. |
| `func _refrescar_modal_nivel() -> void:` | L2021-L2088 | Método de lógica interna del módulo. |
| `func _preparar_modal_arma() -> void:` | L2089-L2137 | Método de lógica interna del módulo. |
| `func _preparar_modal_altar(opciones: Array[Dictionary]) -> void:` | L2138-L2174 | [nodos(.name)="AltarCardsRow", "AltarOption%d_Button"] |
| `func _on_mejora_nivel_pressed(tipo: String) -> void:` | L2175-L2180 | Método de lógica interna del módulo. |
| `func _on_opcion_arma_pressed(tipo: String) -> void:` | L2181-L2186 | Método de lógica interna del módulo. |
| `func _on_opcion_altar_pressed(indice: int) -> void:` | L2187-L2192 | Método de lógica interna del módulo. |
| `func _es_objetivo_principal() -> bool:` | L2193-L2196 | Método de lógica interna del módulo. |
| `func _aplicar_mejora_al_jugador(tipo_mejora: String) -> void:` | L2197-L2231 | Método de lógica interna del módulo. |
| `func esta_crosshair_en_rango() -> bool:` | L2232-L2235 | Método de lógica interna del módulo. |
| `func _actualizar_estado_crosshair() -> void:` | L2236-L2265 | Método de lógica interna del módulo. |
| `func _aplicar_estilo_crosshair(color: Color, offset_px: int) -> void:` | L2266-L2282 | Método de lógica interna del módulo. |
| `func _obtener_jugador() -> Node:` | L2283-L2288 | Método de lógica interna del módulo. |
| `func _es_valido() -> bool:` | L2289-L2292 | Método de lógica interna del módulo. |
| `func _es_tecla_pulsada(evento: InputEvent, tecla: Key) -> bool:` | L2293-L2303 | Método de lógica interna del módulo. |
| `func _procesar_tecla_konami_hud(tecla: int) -> bool:` | L2304-L2329 | Método de lógica interna del módulo. |
| `func alternar_panel_debug_sandbox() -> void:` | L2330-L2350 | Método de lógica interna del módulo. |
| `func _construir_panel_debug_sandbox() -> PanelContainer:` | L2351-L2603 | [nodos(.name)="DebugSandboxOverlay", "DebugVeloFondo", "DebugCenterContainer", "DebugMainVBox"] |
| `func _obtener_wave_manager_escena() -> WaveManager:` | L2604-L2619 | Método de lógica interna del módulo. |
| `func _refrescar_panel_debug_sandbox() -> void:` | L2620-L2641 | Método de lógica interna del módulo. |
| `func _on_debug_regenerar_mapa_actual() -> void:` | L2642-L2665 | Método de lógica interna del módulo. |
| `func _on_debug_curar_todo() -> void:` | L2666-L2680 | [emite=SignalBus.energia_cambiada, SignalBus.recurso_especial_cambiado, SignalBus.salud_cambiada] |
| `func _on_debug_desaparecer_enemigos() -> void:` | L2681-L2688 | Método de lógica interna del módulo. |
| `func _on_debug_cambiar_ronda(delta_ronda: int, ronda_fija: int) -> void:` | L2689-L2702 | Método de lógica interna del módulo. |
| `func _on_debug_cambiar_mapa(nuevo_mapa: String) -> void:` | L2703-L2710 | Método de lógica interna del módulo. |
| `func _on_debug_equipar_arma_seleccionada(en_principal: bool) -> void:` | L2711-L2721 | Método de lógica interna del módulo. |
| `func _on_debug_resetear_cooldowns_hechizos() -> void:` | L2722-L2730 | Método de lógica interna del módulo. |

### `scenes/main/TabStatusPanel.gd` (Panel [Tab] de estado en 3 columnas y SubViewport GLB con PROCESS_MODE_ALWAYS)

**Jerarquía exacta de nodos en `scenes/main/TabStatusPanel.tscn`:**
```text
TabStatusPanel [CanvasLayer] (script=res://scenes/main/TabStatusPanel.gd)
```

- **Declaración:** `class_name TabStatusPanel` · `extends CanvasLayer` (`699` líneas totales)

**Constantes:**
```gdscript
const ACCION_PANEL: StringName = &"status_panel"
const UMBRAL_MANTENER_MS: int = 250
const INTERVALO_REFRESCO_S: float = 0.20
const DEFENSA_BONUS_BERSERKER: float = 0.30
const DESCUENTO_MANA_HECHICERO: float = 0.30
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var etiqueta_personaje: Label = null
var etiqueta_estadisticas: Label = null
var etiqueta_arma_principal: Label = null
var etiqueta_arma_secundaria: Label = null
var etiqueta_hechizos: Label = null
var etiqueta_silueta_clase: Label = null
var _fijado: bool = false
var _instante_pulsacion_ms: int = 0
var _tiempo_refresco: float = 0.0
var viewport_silueta: SubViewport = null
var camara_silueta: Camera3D = null
var modelo_silueta: Node3D = null
var anclaje_arma_silueta: Node3D = null
var anclaje_secundaria_silueta: Node3D = null
var columna_izquierda: Control = null
var columna_derecha: Control = null
var _subviewport: SubViewport = null
var _nodo_rotacion_3d: Node3D = null
var _montura_arma_3d: Node3D = null
var _montura_secundaria_3d: Node3D = null
var _malla_silueta: MeshInstance3D = null
var _modelo_glb_silueta: Node3D = null
var _clase_glb_silueta_cargada: String = ""
var _pauso_el_arbol: bool = false
```

**Catálogo completo de métodos (22 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L41-L49 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L50-L55 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L56-L83 | Método de lógica interna del módulo. |
| `func _bloqueado_por_otras_capas() -> bool:` | L84-L105 | Método de lógica interna del módulo. |
| `func _process(delta: float) -> void:` | L106-L118 | Método de lógica interna del módulo. |
| `func mostrar_panel() -> void:` | L119-L127 | Método de lógica interna del módulo. |
| `func ocultar_panel() -> void:` | L128-L136 | Método de lógica interna del módulo. |
| `func alternar_panel() -> void:` | L137-L144 | Método de lógica interna del módulo. |
| `func esta_fijado() -> bool:` | L145-L148 | Método de lógica interna del módulo. |
| `func actualizar_contenido() -> void:` | L149-L168 | Método de lógica interna del módulo. |
| `func _construir_interfaz() -> void:` | L169-L255 | [nodos(.name)="TabRoot", "DimBackground", "CenterContainer", "MainVBox"] |
| `func _agregar_seccion(padre: Container, nombre: String, titulo: String, ancho: float) -> Label:` | L256-L280 | [nodos(.name)="HeaderLabel", "ContentLabel"] |
| `func _construir_escena_3d_silueta() -> Control:` | L281-L359 | [nodos(.name)="Character3DContainer", "Character3DViewport", "PreviewCamera", "PreviewLight"] |
| `func _actualizar_modelo_silueta_3d() -> void:` | L360-L445 | Método de lógica interna del módulo. |
| `func _crear_malla_procedural_tab(id_arma: String, nombre_arma: String) -> Node3D:` | L446-L571 | Método de lógica interna del módulo. |
| `func _proc_box(padre: Node3D, tam: Vector3, pos: Vector3, mat: Material) -> void:` | L572-L581 | Método de lógica interna del módulo. |
| `func _proc_cylinder(padre: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:` | L582-L596 | Método de lógica interna del módulo. |
| `func _proc_sphere(padre: Node3D, r: float, pos: Vector3, mat: Material) -> void:` | L597-L613 | Método de lógica interna del módulo. |
| `func _construir_texto_personaje() -> String:` | L614-L625 | Método de lógica interna del módulo. |
| `func _construir_texto_estadisticas() -> String:` | L626-L659 | Método de lógica interna del módulo. |
| `func _construir_texto_arma(titulo: String, arma: WeaponData, mult_dano: float) -> String:` | L660-L685 | Método de lógica interna del módulo. |
| `func _construir_texto_hechizos() -> String:` | L686-L699 | Método de lógica interna del módulo. |

### `scenes/main/PauseMenu.gd` (Menú de Pausa, guía rápida [F1] y compatibilidad con el Museo)

**Jerarquía exacta de nodos en `scenes/main/PauseMenu.tscn`:**
```text
PauseMenu [CanvasLayer] (script=res://scenes/main/PauseMenu.gd; process_mode=3)
```

- **Declaración:** `class_name PauseMenu` · `extends CanvasLayer` (`409` líneas totales)

**Constantes:**
```gdscript
const RUTAS_NIVELES_COMBATE: Array[String] = [
	"res://scenes/levels/LevelForest.tscn",
	"res://scenes/levels/LevelMountain.tscn",
	"res://scenes/levels/LevelVolcano.tscn",
]
const RUTA_MUSEO: String = "res://scenes/levels/MuseumScene.tscn"
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var raiz_ui: Control = null
var slider_musica: HSlider = null
var slider_sfx: HSlider = null
var opcion_resolucion: OptionButton = null
var opcion_modo_pantalla: OptionButton = null
var boton_reanudar: Button = null
var boton_guardar_salir: Button = null
var modal_controles_f1: Control = null
var _capturador_f1: Node = null
var _capturador_pausa: Node = null
var _pauso_el_arbol: bool = false
var _abierto_desde_pausa: bool = false
```

**Catálogo completo de métodos (21 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L30-L38 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L39-L44 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L45-L79 | Método de lógica interna del módulo. |
| `func puede_abrirse() -> bool:` | L80-L89 | Método de lógica interna del módulo. |
| `func es_nivel_de_combate() -> bool:` | L90-L101 | Método de lógica interna del módulo. |
| `func es_escena_museo() -> bool:` | L102-L112 | Método de lógica interna del módulo. |
| `func _panel_inspeccion_museo_abierto() -> bool:` | L113-L126 | Método de lógica interna del módulo. |
| `func abrir_menu() -> void:` | L127-L142 | Método de lógica interna del módulo. |
| `func reanudar_partida() -> void:` | L143-L157 | Método de lógica interna del módulo. |
| `func alternar_guia_controles_f1() -> void:` | L158-L164 | Método de lógica interna del módulo. |
| `func abrir_guia_controles_f1() -> void:` | L165-L191 | Método de lógica interna del módulo. |
| `func cerrar_guia_controles_f1() -> void:` | L192-L207 | Método de lógica interna del módulo. |
| `func guardar_y_salir_al_menu() -> void:` | L208-L223 | Método de lógica interna del módulo. |
| `func _esta_capturando_rebind() -> bool:` | L224-L239 | Método de lógica interna del módulo. |
| `func _construir_interfaz() -> void:` | L240-L296 | [nodos(.name)="PauseRoot", "DimBackground", "CenterContainer", "PauseVBox"] |
| `func _construir_modal_controles_f1() -> void:` | L297-L346 | [nodos(.name)="F1ControlsModal", "F1DimBackground", "F1CenterContainer", "F1VBox"] |
| `func _sincronizar_controles() -> void:` | L347-L365 | Método de lógica interna del módulo. |
| `func _nodo_o_ancestro_en_cola_borrado(nodo: Node) -> bool:` | L366-L374 | Método de lógica interna del módulo. |
| `func _pantalla_final_visible() -> bool:` | L375-L388 | Método de lógica interna del módulo. |
| `func _hud_tiene_modal_abierto() -> bool:` | L389-L400 | Método de lógica interna del módulo. |
| `func _ocultar_panel_tabulador() -> void:` | L401-L409 | Método de lógica interna del módulo. |

### `scenes/main/DeathVictoryScreen.gd` (Pantalla de Muerte / Victoria y decisión post-jefe)

**Jerarquía exacta de nodos en `scenes/main/DeathVictoryScreen.tscn`:**
```text
DeathVictoryScreen [CanvasLayer] (script=res://scenes/main/DeathVictoryScreen.gd; process_mode=3)
```

- **Declaración:** `class_name DeathVictoryScreen` · `extends CanvasLayer` (`444` líneas totales)

**Enums:**
```gdscript
enum Modo {
	OCULTO,
	MUERTE_PENDIENTE,
	DERROTA_DEFINITIVA,
	DECISION_JEFE,
	VICTORIA,
}
```

**Constantes:**
```gdscript
const TITULO_MUERTE: String = "MUERTE"
const TITULO_VICTORIA: String = "VICTORIA - ¡RONDA 10 SUPERADA!"
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var modo_actual: Modo = Modo.OCULTO
var raiz_ui: Control = null
var etiqueta_titulo: Label = null
var etiqueta_subtitulo: Label = null
var etiqueta_resumen: Label = null
var boton_revivir: Button = null
var boton_rechazar_vida_extra: Button = null
var boton_reiniciar: Button = null
var boton_jugar_de_nuevo: Button = null
var boton_museo: Button = null
var boton_menu_principal: Button = null
var boton_continuar_rondas: Button = null
var boton_terminar_incursion_victoria: Button = null
var _derrota_registrada: bool = false
var _victoria_mostrada: bool = false
var _registro_final: Dictionary = {}
var _pauso_el_arbol: bool = false
```

**Catálogo completo de métodos (26 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L37-L51 | Método de lógica interna del módulo. |
| `func _exit_tree() -> void:` | L52-L61 | Método de lógica interna del módulo. |
| `func esta_activa() -> bool:` | L62-L65 | Método de lógica interna del módulo. |
| `func obtener_registro_final() -> Dictionary:` | L66-L69 | Método de lógica interna del módulo. |
| `func revivir_con_vida_extra() -> bool:` | L70-L86 | Método de lógica interna del módulo. |
| `func aceptar_derrota() -> void:` | L87-L93 | Método de lógica interna del módulo. |
| `func reiniciar_incursion() -> void:` | L94-L107 | Método de lógica interna del módulo. |
| `func ir_al_menu_principal() -> void:` | L108-L114 | Método de lógica interna del módulo. |
| `func ir_al_museo() -> void:` | L115-L121 | Método de lógica interna del módulo. |
| `func continuar_rondas_infinitas() -> void:` | L122-L136 | [emite=SignalBus.decision_post_jefe_tomada] |
| `func terminar_incursion_con_victoria() -> void:` | L137-L148 | [emite=SignalBus.decision_post_jefe_tomada] |
| `func _on_jugador_sin_salud(tiene_vida_extra: bool) -> void:` | L149-L173 | Método de lógica interna del módulo. |
| `func _on_incursion_finalizada(victoria: bool, registro_partida: Dictionary) -> void:` | L174-L205 | Método de lógica interna del módulo. |
| `func _on_jefe_ronda_superada(ronda_superada: int, ciclo_jefe: int, resumen_actual: Dictionary) -> void:` | L206-L235 | Método de lógica interna del módulo. |
| `func _registrar_derrota_definitiva() -> void:` | L236-L247 | Método de lógica interna del módulo. |
| `func _ocultar_y_reanudar() -> void:` | L248-L253 | Método de lógica interna del módulo. |
| `func _pausar_y_liberar_raton() -> void:` | L254-L260 | Método de lógica interna del módulo. |
| `func _liberar_pausa_y_raton(modo_raton: Input.MouseMode) -> void:` | L261-L266 | Método de lógica interna del módulo. |
| `func _ocultar_panel_tabulador() -> void:` | L267-L272 | Método de lógica interna del módulo. |
| `func _construir_resumen_puntuacion_jefe(registro: Dictionary, ronda_superada: int) -> String:` | L273-L304 | Método de lógica interna del módulo. |
| `func _construir_resumen(registro: Dictionary) -> String:` | L305-L337 | Método de lógica interna del módulo. |
| `func _describir_arma(datos_arma: Dictionary) -> String:` | L338-L353 | Método de lógica interna del módulo. |
| `func _extraer_diccionario(contenedor: Dictionary, llave: String) -> Dictionary:` | L354-L365 | Método de lógica interna del módulo. |
| `func _configurar_botones(revivir: bool, rechazar: bool, reiniciar: bool, jugar_de_nuevo: bool, museo: bool, menu: bool, continuar_infinito: bool = false, terminar_victoria: bool = false) -> void:` | L366-L379 | Método de lógica interna del módulo. |
| `func _construir_interfaz() -> void:` | L380-L438 | [nodos(.name)="EndScreenRoot", "DimBackground", "CenterContainer", "TitleLabel"] |
| `func _crear_boton_accion(padre: Container, nombre: String, texto: String, accion: Callable) -> Button:` | L439-L444 | [nodos(.name)=nombre] |

### `scenes/main/MainMenu.gd` (Menú Principal completo (clases, semillas, museo y ajustes))

**Jerarquía exacta de nodos en `scenes/main/MainMenu.tscn`:**
```text
MainMenu [Control] (script=res://scenes/main/MainMenu.gd)
```

- **Declaración:** `class_name MainMenu` · `extends Control` (`1196` líneas totales)

**Constantes:**
```gdscript
const CLASES_JUGABLES: Array[String] = ["Caballero", "Barbaro", "Hechicero"]
const MAPAS_JUGABLES: Array[String] = ["Bosque", "Montanas", "Volcan"]
const DIFICULTADES_JUGABLES: Array[String] = ["Facil", "Medio", "Extremo"]
const TAMANO_VISTA_PREVIA: Vector2 = Vector2(175.0, 115.0)
const RUTA_FONDO_MENU_PNG: String = "res://assets/ui/menu_background.png"
const RUTA_FONDO_MENU_JPG: String = "res://assets/ui/menu_background.jpg"
const RUTAS_IMAGENES_MAPAS: Dictionary = {
	"Bosque": "res://assets/ui/map_forest.png",
	"Montanas": "res://assets/ui/map_mountain.png",
	"Volcan": "res://assets/ui/map_volcano.png",
}
const RUTAS_IMAGENES_CLASES: Dictionary = {
	"Caballero": "res://assets/ui/char_knight.png",
	"Barbaro": "res://assets/ui/char_barbarian.png",
	"Hechicero": "res://assets/ui/char_sorcerer.png",
}
const ESTILOS_CLASE: Dictionary = {
	"Caballero": "Estilo: Equilibrado / Defensivo",
	"Barbaro": "Estilo: Agresivo / Cuerpo a Cuerpo",
	"Hechicero": "Estilo: Magia a Distancia / Control",
}
const DESCRIPCIONES_CLASE: Dictionary = {
	"Caballero": "Guerrero versátil equipado con espada y escudo. Domina el bloqueo, el parry perfecto y el combate táctico.",
	"Barbaro": "Combatiente feroz que acumula Rabia al golpear para desatar el Modo Berserker y golpes cargados devastadores.",
	"Hechicero": "Maestro arcano que canaliza maná y grimorios elementales para destruir oleadas a distancia con explosiones mágicas.",
}
const SECUENCIA_KONAMI_FLECHAS: Array[int] = [
	KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A
]
const SECUENCIA_KONAMI_WASD: Array[int] = [
	KEY_W, KEY_W, KEY_S, KEY_S, KEY_A, KEY_D, KEY_A, KEY_D, KEY_B, KEY_A
]
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
var clase_seleccionada: String = "Caballero"
var mapa_seleccionado: String = "Bosque"
var dificultad_seleccionada: String = "Facil"
var campo_semilla_partida: LineEdit = null
var semilla_personalizada_actual: int = 0
var contenedor_pantalla_inicio: Control = null
var textura_fondo_menu: TextureRect = null
var panel_nueva_partida: Control = null
var panel_seleccion_personaje: Control = null
var panel_configuracion: Control = null
var boton_nueva_partida: Button = null
var boton_continuar: Button = null
var boton_museo: Button = null
var boton_configuracion: Button = null
var boton_salir: Button = null
var boton_ir_seleccion_personaje: Button = null
var boton_volver_inicio_desde_nivel: Button = null
var boton_volver_nivel_desde_personaje: Button = null
var boton_iniciar_incursion: Button = null
var etiqueta_resumen_continuar: Label = null
var etiqueta_stats_clase: Label = null
var etiqueta_info_dificultad: Label = null
var botones_clase: Dictionary = {}
var tarjetas_clase: Dictionary = {}
var botones_mapa: Dictionary = {}
var tarjetas_mapa: Dictionary = {}
var botones_dificultad: Dictionary = {}
var referencias_ajustes: Dictionary = {}
var _grupo_clase: ButtonGroup = ButtonGroup.new()
var _grupo_mapa: ButtonGroup = ButtonGroup.new()
var _grupo_dificultad: ButtonGroup = ButtonGroup.new()
var _progreso_konami_flechas: int = 0
var _progreso_konami_wasd: int = 0
var etiqueta_estado_debug_menu: Label = null
```

**Catálogo completo de métodos (41 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L86-L98 | Método de lógica interna del módulo. |
| `func _input(event: InputEvent) -> void:` | L99-L106 | Método de lógica interna del módulo. |
| `func procesar_tecla_konami(tecla: int) -> bool:` | L107-L129 | Método de lógica interna del módulo. |
| `func _unhandled_input(event: InputEvent) -> void:` | L130-L157 | Método de lógica interna del módulo. |
| `func _cargar_textura_ui_con_fallback(ruta_primaria: String, ruta_alternativa: String = "") -> Texture2D:` | L158-L189 | Método de lógica interna del módulo. |
| `func _generar_textura_fondo_procedural() -> Texture2D:` | L190-L245 | Método de lógica interna del módulo. |
| `func mostrar_pantalla_inicio() -> void:` | L246-L256 | Método de lógica interna del módulo. |
| `func mostrar_ventana_seleccion_nivel() -> void:` | L257-L266 | Método de lógica interna del módulo. |
| `func mostrar_ventana_seleccion_personaje() -> void:` | L267-L276 | Método de lógica interna del módulo. |
| `func mostrar_seccion_nueva_partida() -> void:` | L277-L280 | Método de lógica interna del módulo. |
| `func mostrar_seccion_configuracion() -> void:` | L281-L289 | Método de lógica interna del módulo. |
| `func seleccionar_clase(clase: String) -> void:` | L290-L301 | Método de lógica interna del módulo. |
| `func seleccionar_mapa(mapa: String) -> void:` | L302-L313 | Método de lógica interna del módulo. |
| `func seleccionar_dificultad(dificultad: String) -> void:` | L314-L324 | Método de lógica interna del módulo. |
| `func obtener_seleccion() -> Dictionary:` | L325-L332 | Método de lógica interna del módulo. |
| `func elegir_personaje_e_iniciar(clase: String) -> void:` | L333-L337 | Método de lógica interna del módulo. |
| `func iniciar_nueva_partida() -> void:` | L338-L342 | Método de lógica interna del módulo. |
| `func iniciar_incursion() -> void:` | L343-L349 | Método de lógica interna del módulo. |
| `func continuar_partida() -> void:` | L350-L360 | Método de lógica interna del módulo. |
| `func abrir_museo() -> void:` | L361-L364 | Método de lógica interna del módulo. |
| `func salir_del_juego() -> void:` | L365-L368 | Método de lógica interna del módulo. |
| `func refrescar_continuar_partida() -> void:` | L369-L407 | Método de lógica interna del módulo. |
| `func _cambiar_a_mapa(mapa: String) -> void:` | L408-L416 | Método de lógica interna del módulo. |
| `func _construir_interfaz() -> void:` | L417-L462 | [nodos(.name)="MenuBackgroundTexture"] |
| `func _crear_marco_ornamental_hierro_oro(nombre: String) -> Control:` | L463-L528 | [nodos(.name)=nombre] |
| `func _crear_boton_placa_hierro(texto: String, tamano_fuente: int = 24, minimo: Vector2 = Vector2(360.0, 62.0)) -> Button:` | L529-L575 | Método de lógica interna del módulo. |
| `func _construir_vista_inicio() -> Control:` | L576-L673 | [nodos(.name)="MainScreenContainer", "StartScreenMargin", "StartScreenColumn", "TitleLabel"] |
| `func _construir_modal_seleccion_nivel() -> Control:` | L674-L799 | [nodos(.name)="LevelSelectModal", "ModalDimmer", "LevelModalCenter", "LevelSelectWindow"] |
| `func _crear_tarjeta_mapa(mapa: String) -> Control:` | L800-L838 | [nodos(.name)="MapNameLabel", "MapDefaultDifficultyLabel", "MapSelect_%s_Button"] |
| `func _construir_modal_seleccion_personaje() -> Control:` | L839-L903 | [nodos(.name)="CharacterSelectModal", "CharacterModalDimmer", "CharacterModalCenter", "CharacterSelectWindow"] |
| `func _crear_columna_personaje(clase: String) -> Control:` | L904-L960 | [nodos(.name)="CharacterColumn_%s", "CharacterNameLabel", "CharacterStyleLabel", "CharacterDescriptionLabel"] |
| `func _crear_retrato_clase(clase: String) -> Control:` | L961-L1029 | [nodos(.name)="CharacterPortrait_%s"] |
| `func _construir_modal_configuracion() -> Control:` | L1030-L1078 | [nodos(.name)="SettingsModal", "SettingsDimmer", "SettingsCenter", "SettingsVBox"] |
| `func _crear_vista_previa(mapa: String) -> Control:` | L1079-L1123 | [nodos(.name)="MapPreview_%s"] |
| `func _agregar_piramide_escalonada(padre: Control, centro_x: float, y_inicio: float, filas: int, alto_fila: float, incremento_ancho: float, color_roca: Color, color_cima: Color, filas_cima: int) -> void:` | L1124-L1130 | Método de lógica interna del módulo. |
| `func _agregar_rect(padre: Control, x: float, y: float, ancho: float, alto: float, color: Color) -> void:` | L1131-L1139 | Método de lógica interna del módulo. |
| `func _actualizar_resaltado_tarjetas() -> void:` | L1140-L1148 | Método de lógica interna del módulo. |
| `func _actualizar_resaltado_clases() -> void:` | L1149-L1161 | Método de lógica interna del módulo. |
| `func _construir_texto_clase(clase: String) -> String:` | L1162-L1184 | Método de lógica interna del módulo. |
| `func _construir_texto_dificultad(dificultad: String) -> String:` | L1185-L1190 | Método de lógica interna del módulo. |
| `func _formatear_multiplicador(valor: float) -> String:` | L1191-L1196 | Método de lógica interna del módulo. |

### `tests/AutomatedTestRunner.gd` (Suite de pruebas automatizadas headless)

**Jerarquía exacta de nodos en `tests/AutomatedTestRunner.tscn`:**
```text
AutomatedTestRunner [Node] (script=res://tests/AutomatedTestRunner.gd)
```

- **Declaración:** `class_name AutomatedTestRunner` · `extends Node` (`4504` líneas totales)

**Constantes:**
```gdscript
const RUTA_ENEMIGO_BASE: String = "res://scenes/enemies/EnemyBase.tscn"
const RUTA_CABALLERO: String = "res://scenes/player/KnightPlayer.tscn"
const RUTA_WAVE_MANAGER: String = "res://scenes/levels/WaveManager.tscn"
const RUTA_NIVEL_MONTANA: String = "res://scenes/levels/LevelMountain.tscn"
const RUTA_NIVEL_VOLCAN: String = "res://scenes/levels/LevelVolcano.tscn"
const RUTA_MUSEO_ESCENA: String = "res://scenes/levels/MuseumScene.tscn"
const RUTA_MUSEO_PODIO: String = "res://scenes/levels/MuseumPodium.tscn"
```

**Variables (`@export`, `@onready` y estado):**
```gdscript
@export var ejecutar_en_ready: bool = true
@export var cerrar_al_terminar_en_headless: bool = true
var total_pruebas: int = 0
var total_exitos: int = 0
var total_fallos: int = 0
```

**Catálogo completo de métodos (35 funciones):**
| Método (`func ...`) | Líneas | Comportamiento / Metadatos verificados |
|---|---|---|
| `func _ready() -> void:` | L21-L25 | Método de lógica interna del módulo. |
| `func ejecutar_todas_las_pruebas() -> bool:` | L26-L97 | Método de lógica interna del módulo. |
| `func _probar_formulas_combat_database() -> void:` | L98-L145 | Método de lógica interna del módulo. |
| `func _probar_progresion_game_manager() -> void:` | L146-L203 | Método de lógica interna del módulo. |
| `func _probar_elementales_parry_bloqueo_y_dragon() -> void:` | L204-L298 | Método de lógica interna del módulo. |
| `func _probar_composicion_wave_manager() -> void:` | L299-L447 | Método de lógica interna del módulo. |
| `func _probar_persistencia_save_manager() -> void:` | L448-L481 | Método de lógica interna del módulo. |
| `func _probar_bestiario_montana_mina_y_golem_hielo() -> void:` | L482-L751 | [grupos=[snow_bushes]] |
| `func _probar_volcan_plataformas_bestiario_y_serpiente() -> void:` | L752-L1060 | Método de lógica interna del módulo. |
| `func _probar_museo_podios_ordenamiento_y_telemetria() -> void:` | L1061-L1374 | Método de lógica interna del módulo. |
| `func _probar_interfaces_fase7_y_export_presets() -> void:` | L1375-L1532 | [emite=SignalBus.jugador_sin_salud] |
| `func _probar_correcciones_post_fase7() -> void:` | L1533-L1652 | Método de lógica interna del módulo. |
| `func _probar_fase_8_1_roguelike_regen_hechicero_barbaro() -> void:` | L1653-L1787 | [emite=SignalBus.nivel_subido] |
| `func _probar_fase_8_2_feedback_crosshair_vfx_parry() -> void:` | L1788-L1868 | Método de lógica interna del módulo. |
| `func _probar_fase_8_3_controles_f1_tab_pausa_museo_esc() -> void:` | L1869-L2009 | Método de lógica interna del módulo. |
| `func _probar_fase_8_4_ia_evasion_y_respawn_recursos() -> void:` | L2010-L2125 | [emite=SignalBus.ronda_iniciada] |
| `func _probar_fase_8_5_hotfix_chozas_escala_armas_y_mapas_procedurales() -> void:` | L2126-L2241 | Método de lógica interna del módulo. |
| `func _probar_fase_8_6_ciclo_q_slide_jump_dash_y_hud_3d() -> void:` | L2242-L2334 | [emite=SignalBus.arma_cambiada] |
| `func _probar_fase_8_7_procedural_colinas_cartas_saltos_dash_y_hud_3d() -> void:` | L2335-L2447 | Método de lógica interna del módulo. |
| `func _probar_fase_8_8_colinas_convexas_y_densidad_bosque() -> void:` | L2448-L2533 | Método de lógica interna del módulo. |
| `func _probar_fase_9_menus_hud_carga_melee_guardado_exacto_dragon_y_explosiones() -> void:` | L2534-L2814 | [emite=SignalBus.nivel_subido] |
| `func _probar_fase_9_1_montanas_volcan_procedural_y_congelacion_tiempo() -> void:` | L2815-L3005 | Método de lógica interna del módulo. |
| `func _probar_fase_9_2_konami_debug_tajo_cargado_montana_y_volcan() -> void:` | L3006-L3290 | Método de lógica interna del módulo. |
| `func _probar_fase_9_3_debug_centrado_sin_delay_pesado_lava_plataformas_y_variedad_mapas() -> void:` | L3291-L3450 | [nodos(.name)="SimulatedPlayerOnPlatform"] |
| `func _probar_fase_9_4_jolt_scale_y_topografia_limpia() -> void:` | L3451-L3572 | Método de lógica interna del módulo. |
| `func _probar_fase_10_semilla_campeones_volcan_ia_y_ui_medieval() -> void:` | L3573-L3812 | Método de lógica interna del módulo. |
| `func _probar_fase_11_decision_jefe_ascension_ordenes_campeon_y_miedo() -> void:` | L3813-L3985 | [nodos(.name)="WaveManager_Test_F11", "DeathVictoryScreen_Test_F11", "Dragon_Test_Asc", "Player_Test_F11"] |
| `func _probar_fase_8_7_modelos_glb_clases() -> void:` | L3986-L4179 | Método de lógica interna del módulo. |
| `func _probar_fase_8_8_animaciones_glb_y_agarre_armas() -> void:` | L4180-L4408 | [nodos(.name)="JugadorCaballero_Test_F8_8", "JugadorHechicero_Test_F8_8", "JugadorBarbaro_Test_F8_8", "TabPanel_Test_F8_8"] |
| `func _inspeccionar_modelo_glb_test(nodo: Node, xform_en_contenedor: Transform3D, estado: Dictionary) -> void:` | L4409-L4433 | Método de lógica interna del módulo. |
| `func _verificar_material_forzado_glb_test(nodo: Node, estado: Dictionary) -> void:` | L4434-L4453 | Método de lógica interna del módulo. |
| `func _verificar_arbol_sin_torus(nodo: Node) -> bool:` | L4454-L4468 | Método de lógica interna del módulo. |
| `func _afirmar_verdadero(condicion: bool, descripcion: String) -> void:` | L4469-L4478 | Método de lógica interna del módulo. |
| `func _afirmar_casi_igual(valor_real: float, valor_esperado: float, descripcion: String, tolerancia: float = 0.01) -> void:` | L4479-L4486 | Método de lógica interna del módulo. |
| `func _restaurar_estado_limpio(ruta_save: String, existia_previo: bool, contenido_previo: String) -> void:` | L4487-L4504 | Método de lógica interna del módulo. |

### Comandos exactos de ejecución headless (`AutomatedTestRunner.tscn`)

- **Linux (Flatpak Godot 4.x en el repositorio):**
  ```bash
  flatpak run org.godotengine.Godot --headless --path /home/zero/Documentos/MIDival res://tests/AutomatedTestRunner.tscn -- --quit-after-tests
  ```
- **Windows (desde el proyecto fuente o consola exportada con `--quit-after-tests`):**
  ```powershell
  Godot_v4.x_win64_console.exe --headless --path C:\ruta\MIDival res://tests/AutomatedTestRunner.tscn -- --quit-after-tests
  ```
  *(Nota: el binario exportado `MIDival.exe` / `MIDival.console.exe` incluye `debug/export_console_wrapper=1` y `embed_pck=true`, por lo que `MIDival.console.exe --headless res://tests/AutomatedTestRunner.tscn -- --quit-after-tests` funciona siempre que `tests/` esté incluido en el PCK exportado).*

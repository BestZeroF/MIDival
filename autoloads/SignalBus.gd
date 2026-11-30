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

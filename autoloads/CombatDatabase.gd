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

extends Control
## Panel de Ayuda / Manual Integrado con 4 pestanas obligatorias:
## Controles, Reglas de Campana, Mecanicas del Balon y Glosario.
## Funciona tanto como escena completa como modal dentro del Menu de Pausa.

func _ready() -> void:
	var is_modal: bool = bool(get_meta("is_modal", false))
	if is_modal:
		var dim := ColorRect.new()
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		dim.color = Color(0.01, 0.02, 0.02, 0.78)
		add_child(dim)
	else:
		UIStyle.add_backdrop(self)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 90)
	margin.add_theme_constant_override("margin_right", 90)
	margin.add_theme_constant_override("margin_top", 44)
	margin.add_theme_constant_override("margin_bottom", 44)
	add_child(margin)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.EMERALD))
	margin.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	panel.add_child(root)

	UIStyle.add_title(root, "MANUAL & AYUDA — SMARAGDUS", 28, UIStyle.EMERALD)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)

	_add_tab(tabs, "Controles",
		"JUGADOR 1 (Teclado / Ratón / Gamepad 0):\n" +
		"• Mover: A / D  |  Apuntar: Ratón libre o dirección\n" +
		"• Saltar: W / Espacio  |  Gamepad: A\n" +
		"• Cargar / Disparar / Atajar: Mantener F o Clic Izq.  |  Gamepad: X / RT\n" +
		"• Recall (recuperar balón) / Escudo: G o Clic Der.  |  Gamepad: B / LT\n" +
		"• Tiro con Efecto / Despeje Potente: E / Shift  |  Gamepad: Y / RB\n\n" +
		"JUGADOR 2 (Teclado compartido / Gamepad 1):\n" +
		"• Mover: Flechas Izq/Der  |  Saltar: Arriba / Numpad 0\n" +
		"• Cargar / Disparar / Atajar: J  |  Escudo / Recall: K  |  Efecto / Despeje: L\n\n" +
		"MENÚS Y PAUSA:\n" +
		"• Pausar / Reanudar: Esc o P  |  Gamepad: Start\n" +
		"• Confirmar: Enter / Clic  |  Volver: Esc"
	)

	_add_tab(tabs, "Reglas de Campaña",
		"Bucle de cada mundo (1J — POV Lanzador):\n" +
		"1. Tramo de plataformas y trampas: domina salto con coyote time, bounce pads y engranajes/láseres.\n" +
		"2. Mini-retos: activa interruptores con el balón para abrir puertas y derrota enemigos menores.\n" +
		"3. Jefe Final (Guardián Portero): combate de 3 fases con escudo temporal (Fase 2) y salto sísmico con orbes (Fase 3).\n\n" +
		"Victoria:\n" +
		"• Derrota al Jefe reduciendo su vida a 0 para desbloquear el siguiente mundo y guardar tu mejor tiempo.\n" +
		"• Si pierdes toda tu vida o caes al vacío, reapareces en el checkpoint o puedes reintentar el nivel."
	)

	_add_tab(tabs, "Mecánicas del Balón",
		"El balón cumple triple función contextual:\n" +
		"1. ATAQUE: Escala daño según carga (Normal = 1, Cargado = 2-3, Curva = 2). Rompe el escudo frontal de enemigos y jefes.\n" +
		"2. MECANISMOS: Activa dianas/interruptores para abrir compuertas y superar zonas.\n" +
		"3. MOVILIDAD Y ANTI-SOFTLOCK:\n" +
		"   • Ball Hop: caer sobre el balón en el aire te impulsa para alcanzar zonas altas.\n" +
		"   • Recall (G / Clic Der.): invoca el balón de vuelta al instante tras un enfriamiento corto.\n\n" +
		"En Versus Local:\n" +
		"• El Portero puede ejecutar un Despeje de Contraataque (atajada en el momento justo) que convierte el balón en proyectil carmesí dañino para el Lanzador."
	)

	_add_tab(tabs, "Glosario",
		"Estados de Personaje:\n" +
		"• Idle / Run / JumpFall: movimiento base con coyote time y jump buffer.\n" +
		"• ChargeShot: postura de carga (Lanzador) o escudo activo (Portero).\n" +
		"• ShootSave: liberación del tiro o arco de atajada/contraataque.\n" +
		"• Hurt: impacto recibido con breves frames de invulnerabilidad.\n" +
		"• StunRecover: aturdimiento por contraataque o rotura de escudo (estrellas sobre la cabeza).\n" +
		"• VictoryDefeat: pose final de ronda o nivel.\n\n" +
		"Colores del Balón:\n" +
		"• Esmeralda: Tiro normal / seguro.   • Oro: Tiro cargado (rompe escudos).\n" +
		"• Cian: Tiro con efecto / curva.     • Carmesí: Contraataque hostil del Portero."
	)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(footer)
	var btn_close := Button.new()
	btn_close.text = "Cerrar" if is_modal else "Volver al Menú"
	btn_close.custom_minimum_size = Vector2(220, 44)
	UIStyle.style_button(btn_close, UIStyle.GOLD, 17)
	btn_close.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_back")
		if is_modal:
			SceneManager.close_top_modal()
		else:
			SceneManager.go_main_menu()
	)
	footer.add_child(btn_close)

func _add_tab(tabs: TabContainer, title: String, content: String) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = title
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	scroll.add_child(margin)
	var lbl := Label.new()
	lbl.text = content
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	margin.add_child(lbl)
	tabs.add_child(scroll)

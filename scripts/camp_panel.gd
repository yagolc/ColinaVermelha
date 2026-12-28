class_name CampPanel
extends Control

## Interface do Acampamento Evolutivo completo de COROA DO PLANALTO (Atos I-III).
## 5 abas organizadas (OFICIAIS, ARSENAL, PREPARO, COMANDO, MAPA) na faixa esquerda,
## preservando o centro/direita livres para o acampamento 3D vivo (Heroi, Bento,
## Sargento Teodoro, Cronista Helena, Mesa Tatica, Fogueira e Cavalo de Guerra).

signal ui_sound_requested(sfx_name: String)
signal tab_changed(tab_id: String)
signal weapon_selected(weapon_style: String)
signal hero_rotate_requested(step_rad: float)
signal difficulty_changed(mode: String)
signal prep_requested(prep_id: String)
signal delegate_requested(task_id: String)
signal battle_selected(battle_id: String)
signal march_requested(battle_id: String)
signal back_to_menu_requested()
signal perk_unlock_requested(perk_id: String)
signal pre_battle_plan_selected(plan_id: String)
signal prologue_replay_requested()

const COL_BG := Color(0.055, 0.058, 0.072, 0.92)
const COL_BG_SOFT := Color(0.05, 0.055, 0.068, 0.84)
const COL_GOLD := Color(0.86, 0.70, 0.34, 0.92)
const COL_GOLD_BRIGHT := Color(0.98, 0.85, 0.48, 1.0)
const COL_GOLD_DIM := Color(0.56, 0.46, 0.24, 0.65)
const COL_IRON := Color(0.32, 0.34, 0.40, 0.78)
const COL_TEXT := Color(0.94, 0.92, 0.87, 1.0)
const COL_TEXT_DIM := Color(0.70, 0.68, 0.64, 1.0)
const COL_COBALT := Color(0.20, 0.48, 0.86, 1.0)
const COL_CRIMSON := Color(0.84, 0.22, 0.18, 1.0)
const COL_EMERALD := Color(0.30, 0.82, 0.50, 1.0)
const COL_AMBER := Color(0.94, 0.64, 0.22, 1.0)

var active_tab := "officers" # officers, armory, prep, command, map
var active_officer := "bento" # bento, teodoro, helena
var last_campaign: CampaignState = null

var tab_btns: Dictionary = {}
var tab_pages: Dictionary = {}

# Top right camp status bar
var lbl_top_rank: Label
var lbl_top_fame: Label
var lbl_top_cp: Label
var lbl_top_prep: Label
var lbl_top_save: Label

# Left header
var lbl_camp_sub: Label
var lbl_camp_title: Label

# Feedback toast inside camp
var feedback_panel: PanelContainer
var lbl_feedback: Label

# Tab 1: Oficiais & Patente
var lbl_rank_progress: Label
var lbl_chronicle_excerpt: Label
var officer_btns: Dictionary = {}
var lbl_off_name: Label
var lbl_off_role: Label
var lbl_off_line: Label
var lbl_off_hint: Label
var lbl_record_summary: Label

# Tab 2: Arsenal & Maestria
var weapon_btns: Dictionary = {}
var weapon_xp_bars: Dictionary = {}
var weapon_xp_labels: Dictionary = {}
var lbl_arm_title: Label
var lbl_arm_bonus: Label
var lbl_arm_passive: Label
var lbl_arm_skills: Label
var rot_bar: HBoxContainer

# Tab 3: Preparo & Treino + Delegacao
var lbl_prep_status: Label
var btn_prep_spar: Button
var btn_prep_medic: Button
var btn_prep_morale: Button
var lbl_del_header: Label
var lbl_del_status: Label
var btn_del_scout: Button
var btn_del_supply: Button
var btn_del_sabotage: Button

# Tab 4: Comando (Estrategista vs Instintivo + Plano Pre-Batalha)
var lbl_cmd_cp: Label
var lbl_cmd_spec: Label
var perk_cards: Dictionary = {}
var perk_btns: Dictionary = {}
var lbl_plan_header: Label
var plan_cards: Dictionary = {}
var plan_btns: Dictionary = {}

# Tab 5: Mapa de Guerra (3 Atos · 6 Batalhas)
var selected_battle_id := "1.1"
var battle_cards: Dictionary = {}
var battle_status_badges: Dictionary = {}
var battle_desc_labels: Dictionary = {}
var battle_sel_btns: Dictionary = {}
var btn_diff_padrao: Button
var btn_diff_vet: Button
var btn_march_main: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	set_tab("officers", false)


func _box(bg: Color, border: Color, bw := 1, rad := 3, pad_x := 11, pad_y := 7) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	return s


func _accent_box(bg: Color, border: Color, left_col: Color, left_w := 3, rad := 2, pad_x := 11, pad_y := 7) -> StyleBoxFlat:
	var s := _box(bg, border, 1, rad, pad_x, pad_y)
	s.border_width_left = left_w
	s.border_color = left_col
	return s


func _fill(col: Color, rad := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(rad)
	return s


func _style_btn(btn: Button, bg: Color, border: Color, font_col := COL_TEXT, font_sz := 11) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_disabled_color", font_col.darkened(0.18))
	var n := _box(bg, border, 1, 3, 8, 6)
	var h := _box(bg.lightened(0.12), COL_GOLD_BRIGHT, 1, 3, 8, 6)
	var p := _box(bg.darkened(0.14), border, 1, 3, 8, 6)
	var d := _box(bg.darkened(0.22), border.darkened(0.25), 1, 3, 8, 6)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", h)
	btn.add_theme_stylebox_override("disabled", d)


func _add_divider(parent: Control, col := COL_GOLD_DIM, thickness := 1) -> void:
	var sep := ColorRect.new()
	sep.color = col
	sep.custom_minimum_size = Vector2(0, thickness)
	parent.add_child(sep)


func _make_scroll(parent: Control) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sc)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 7)
	sc.add_child(inner)
	return inner


func _make_left_vignette() -> TextureRect:
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.36, 0.62, 1.0])
	g.colors = PackedColorArray([
		Color(0.025, 0.030, 0.044, 0.92),
		Color(0.025, 0.030, 0.044, 0.68),
		Color(0.025, 0.030, 0.044, 0.0),
		Color(0.025, 0.030, 0.044, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 512
	tex.height = 4
	tex.fill_from = Vector2(0.0, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tr.texture = tex
	return tr


func _build_ui() -> void:
	add_child(_make_left_vignette())

	# Barra superior direita (Patente, Fama, Pontos de Comando, Preparo e Save)
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 1.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.offset_left = -700
	top_bar.offset_right = -20
	top_bar.offset_top = 14
	top_bar.offset_bottom = 90
	top_bar.add_theme_stylebox_override("panel", _accent_box(COL_BG_SOFT, COL_GOLD_DIM, COL_GOLD, 3, 3, 14, 8))
	add_child(top_bar)

	var tb_v := VBoxContainer.new()
	tb_v.add_theme_constant_override("separation", 3)
	top_bar.add_child(tb_v)

	var tb_row1 := HBoxContainer.new()
	tb_row1.add_theme_constant_override("separation", 12)
	tb_v.add_child(tb_row1)

	lbl_top_rank = Label.new()
	lbl_top_rank.text = "PATENTE: SOLDADO RASO"
	lbl_top_rank.add_theme_font_size_override("font_size", 12)
	lbl_top_rank.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	tb_row1.add_child(lbl_top_rank)

	lbl_top_fame = Label.new()
	lbl_top_fame.text = "FAMA: 0"
	lbl_top_fame.add_theme_font_size_override("font_size", 12)
	lbl_top_fame.add_theme_color_override("font_color", Color(0.56, 0.88, 1.0))
	tb_row1.add_child(lbl_top_fame)

	lbl_top_cp = Label.new()
	lbl_top_cp.text = "CP: 0"
	lbl_top_cp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_top_cp.add_theme_font_size_override("font_size", 12)
	lbl_top_cp.add_theme_color_override("font_color", COL_AMBER)
	tb_row1.add_child(lbl_top_cp)

	lbl_top_save = Label.new()
	lbl_top_save.text = "Salvo automaticamente"
	lbl_top_save.add_theme_font_size_override("font_size", 11)
	lbl_top_save.add_theme_color_override("font_color", COL_EMERALD)
	tb_row1.add_child(lbl_top_save)

	lbl_top_prep = Label.new()
	lbl_top_prep.text = "Preparo ativo: Nenhum"
	lbl_top_prep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_top_prep.add_theme_font_size_override("font_size", 11)
	lbl_top_prep.add_theme_color_override("font_color", COL_TEXT_DIM)
	tb_v.add_child(lbl_top_prep)

	# Painel principal esquerdo
	var left := PanelContainer.new()
	left.anchor_left = 0.0
	left.anchor_top = 0.0
	left.anchor_bottom = 1.0
	left.offset_left = 18
	left.offset_right = 548
	left.offset_top = 14
	left.offset_bottom = -14
	left.add_theme_stylebox_override("panel", _box(COL_BG, COL_GOLD_DIM, 1, 3, 13, 10))
	add_child(left)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	left.add_child(v)

	lbl_camp_sub = Label.new()
	lbl_camp_sub.text = "COROA DO PLANALTO · ACAMPAMENTO DE GUERRA"
	lbl_camp_sub.add_theme_font_size_override("font_size", 11)
	lbl_camp_sub.add_theme_color_override("font_color", COL_GOLD)
	v.add_child(lbl_camp_sub)

	lbl_camp_title = Label.new()
	lbl_camp_title.text = "ACAMPAMENTO DO PELOTAO"
	lbl_camp_title.add_theme_font_size_override("font_size", 19)
	lbl_camp_title.add_theme_color_override("font_color", COL_TEXT)
	v.add_child(lbl_camp_title)

	# 5 Abas limpas
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 4)
	v.add_child(tab_row)

	var tabs_spec := [
		{"id": "officers", "lbl": "OFICIAIS"},
		{"id": "armory", "lbl": "ARSENAL"},
		{"id": "prep", "lbl": "PREPARO"},
		{"id": "command", "lbl": "COMANDO"},
		{"id": "map", "lbl": "MAPA"},
	]
	for ts in tabs_spec:
		var tid: String = str(ts["id"])
		var b := Button.new()
		b.text = str(ts["lbl"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 31)
		b.pressed.connect(func() -> void:
			ui_sound_requested.emit("ui_click")
			set_tab(tid, true)
		)
		tab_row.add_child(b)
		tab_btns[tid] = b

	_add_divider(v, COL_GOLD_DIM, 1)

	# Aviso de feedback dentro do acampamento
	feedback_panel = PanelContainer.new()
	feedback_panel.visible = false
	feedback_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.08, 0.14, 0.10, 0.94), COL_EMERALD, COL_EMERALD, 3, 2, 10, 5))
	v.add_child(feedback_panel)
	lbl_feedback = Label.new()
	lbl_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_feedback.add_theme_font_size_override("font_size", 11)
	lbl_feedback.add_theme_color_override("font_color", Color(0.88, 1.0, 0.90))
	feedback_panel.add_child(lbl_feedback)

	# Conteudo das 5 abas
	tab_pages["officers"] = _build_tab_officers(v)
	tab_pages["armory"] = _build_tab_armory(v)
	tab_pages["prep"] = _build_tab_prep(v)
	tab_pages["command"] = _build_tab_command(v)
	tab_pages["map"] = _build_tab_map(v)

	_add_divider(v, COL_IRON, 1)

	# Rodape fixo
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	v.add_child(footer)

	var b_menu := Button.new()
	b_menu.text = "MENU PRINCIPAL"
	b_menu.custom_minimum_size = Vector2(138, 40)
	_style_btn(b_menu, Color(0.11, 0.12, 0.15, 0.92), COL_IRON, COL_TEXT, 11)
	b_menu.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		back_to_menu_requested.emit()
	)
	footer.add_child(b_menu)

	btn_march_main = Button.new()
	btn_march_main.text = "MARCHAR: 1.1 O VAU SECO (SOLDADO RASO)"
	btn_march_main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_march_main.custom_minimum_size = Vector2(0, 40)
	btn_march_main.clip_text = true
	_style_btn(btn_march_main, Color(0.30, 0.20, 0.07, 0.96), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 12)
	btn_march_main.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		march_requested.emit(selected_battle_id)
	)
	footer.add_child(btn_march_main)

	# Barra de girar heroi (visivel na aba Arsenal)
	rot_bar = HBoxContainer.new()
	rot_bar.anchor_left = 1.0
	rot_bar.anchor_right = 1.0
	rot_bar.anchor_top = 1.0
	rot_bar.anchor_bottom = 1.0
	rot_bar.offset_left = -290
	rot_bar.offset_right = -24
	rot_bar.offset_top = -58
	rot_bar.offset_bottom = -20
	rot_bar.alignment = BoxContainer.ALIGNMENT_END
	rot_bar.add_theme_constant_override("separation", 6)
	add_child(rot_bar)

	var b_rot_l := Button.new()
	b_rot_l.text = "< [Q] Girar"
	_style_btn(b_rot_l, COL_BG_SOFT, COL_IRON, COL_TEXT, 12)
	b_rot_l.pressed.connect(func() -> void: hero_rotate_requested.emit(-0.55))
	rot_bar.add_child(b_rot_l)

	var b_rot_r := Button.new()
	b_rot_r.text = "Girar [E] >"
	_style_btn(b_rot_r, COL_BG_SOFT, COL_IRON, COL_TEXT, 12)
	b_rot_r.pressed.connect(func() -> void: hero_rotate_requested.emit(0.55))
	rot_bar.add_child(b_rot_r)


func _make_page(parent: Control) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_theme_constant_override("separation", 6)
	parent.add_child(p)
	return p


# ============================================================================
# ABA 1: OFICIAIS (PATENTE 1..5, CRONICA DO ATO, BENTO / TEODORO / HELENA)
# ============================================================================

func _build_tab_officers(parent: Control) -> Control:
	var p := _make_page(parent)

	var evo_card := PanelContainer.new()
	evo_card.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.10, 0.16, 0.92), COL_IRON, COL_COBALT, 3, 2, 11, 7))
	p.add_child(evo_card)

	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 4)
	evo_card.add_child(ev)

	lbl_rank_progress = Label.new()
	lbl_rank_progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_rank_progress.add_theme_font_size_override("font_size", 11)
	lbl_rank_progress.add_theme_color_override("font_color", COL_TEXT)
	ev.add_child(lbl_rank_progress)

	_add_divider(ev, Color(0.28, 0.44, 0.72, 0.45), 1)

	lbl_chronicle_excerpt = Label.new()
	lbl_chronicle_excerpt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_chronicle_excerpt.add_theme_font_size_override("font_size", 10)
	lbl_chronicle_excerpt.add_theme_color_override("font_color", Color(0.92, 0.84, 0.62))
	ev.add_child(lbl_chronicle_excerpt)

	var btn_prol := Button.new()
	btn_prol.text = "VER CUTSCENE DO PROLOGO 3D"
	btn_prol.custom_minimum_size = Vector2(0, 26)
	_style_btn(btn_prol, Color(0.14, 0.12, 0.08, 0.92), COL_GOLD_DIM, COL_GOLD_BRIGHT, 10)
	btn_prol.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		prologue_replay_requested.emit()
	)
	ev.add_child(btn_prol)

	var talk_row := HBoxContainer.new()
	talk_row.add_theme_constant_override("separation", 6)
	p.add_child(talk_row)

	var officers_spec := [
		{"id": "bento", "lbl": "BENTO"},
		{"id": "teodoro", "lbl": "SGT. TEODORO"},
		{"id": "helena", "lbl": "CRONISTA HELENA"},
	]
	for os in officers_spec:
		var oid: String = str(os["id"])
		var btn := Button.new()
		btn.text = str(os["lbl"])
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 30)
		btn.pressed.connect(func() -> void:
			ui_sound_requested.emit("ui_click")
			active_officer = oid
			_refresh_officer_dialogue()
		)
		talk_row.add_child(btn)
		officer_btns[oid] = btn

	var dlg_card := PanelContainer.new()
	dlg_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dlg_card.add_theme_stylebox_override("panel", _accent_box(Color(0.09, 0.085, 0.08, 0.94), COL_IRON, COL_GOLD, 3, 2, 12, 8))
	p.add_child(dlg_card)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 5)
	dlg_card.add_child(dv)

	lbl_off_name = Label.new()
	lbl_off_name.add_theme_font_size_override("font_size", 13)
	lbl_off_name.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	dv.add_child(lbl_off_name)

	lbl_off_role = Label.new()
	lbl_off_role.add_theme_font_size_override("font_size", 11)
	lbl_off_role.add_theme_color_override("font_color", Color(0.56, 0.88, 0.96))
	dv.add_child(lbl_off_role)

	_add_divider(dv, COL_IRON, 1)

	var dlg_scroll := _make_scroll(dv)

	lbl_off_line = Label.new()
	lbl_off_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_off_line.add_theme_font_size_override("font_size", 12)
	lbl_off_line.add_theme_color_override("font_color", COL_TEXT)
	dlg_scroll.add_child(lbl_off_line)

	lbl_off_hint = Label.new()
	lbl_off_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_off_hint.add_theme_font_size_override("font_size", 11)
	lbl_off_hint.add_theme_color_override("font_color", Color(0.95, 0.82, 0.44))
	dlg_scroll.add_child(lbl_off_hint)

	var rec_card := PanelContainer.new()
	rec_card.add_theme_stylebox_override("panel", _box(Color(0.06, 0.065, 0.08, 0.90), COL_IRON, 1, 2, 11, 7))
	p.add_child(rec_card)
	lbl_record_summary = Label.new()
	lbl_record_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_record_summary.add_theme_font_size_override("font_size", 11)
	lbl_record_summary.add_theme_color_override("font_color", COL_TEXT_DIM)
	rec_card.add_child(lbl_record_summary)

	return p


# ============================================================================
# ABA 2: ARSENAL & MAESTRIA INDEPENDENTE
# ============================================================================

func _build_tab_armory(parent: Control) -> Control:
	var p := _make_page(parent)

	var info_lbl := Label.new()
	info_lbl.text = "Troca livre no acampamento · Cada estilo guarda sua Maestria independente:"
	info_lbl.add_theme_font_size_override("font_size", 11)
	info_lbl.add_theme_color_override("font_color", COL_TEXT_DIM)
	p.add_child(info_lbl)

	for style_id in ["sword_shield", "halberd", "greatsword"]:
		var meta: Dictionary = VauHUD.WEAPON_META[style_id]
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 3)
		p.add_child(box)

		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 42)
		btn.text = "%s\n%s" % [meta["title"], meta["role"]]
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func() -> void: weapon_selected.emit(style_id))
		box.add_child(btn)
		weapon_btns[style_id] = btn

		var xp_row := HBoxContainer.new()
		xp_row.add_theme_constant_override("separation", 8)
		box.add_child(xp_row)

		var xlbl := Label.new()
		xlbl.custom_minimum_size = Vector2(148, 0)
		xlbl.add_theme_font_size_override("font_size", 10)
		xlbl.add_theme_color_override("font_color", COL_GOLD)
		xp_row.add_child(xlbl)
		weapon_xp_labels[style_id] = xlbl

		var bar := ProgressBar.new()
		bar.max_value = 100.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0, 6)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("background", _fill(Color(0.14, 0.15, 0.19), 2))
		bar.add_theme_stylebox_override("fill", _fill(meta["accent"], 2))
		xp_row.add_child(bar)
		weapon_xp_bars[style_id] = bar

	_add_divider(p, COL_IRON, 1)

	lbl_arm_title = Label.new()
	lbl_arm_title.add_theme_font_size_override("font_size", 13)
	lbl_arm_title.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	p.add_child(lbl_arm_title)

	lbl_arm_bonus = Label.new()
	lbl_arm_bonus.add_theme_font_size_override("font_size", 11)
	lbl_arm_bonus.add_theme_color_override("font_color", Color(0.56, 0.90, 1.0))
	p.add_child(lbl_arm_bonus)

	var sk_box := PanelContainer.new()
	sk_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sk_box.add_theme_stylebox_override("panel", _accent_box(Color(0.10, 0.09, 0.08, 0.90), COL_IRON, COL_GOLD, 3, 2, 10, 7))
	p.add_child(sk_box)

	var sk_scroll := _make_scroll(sk_box)

	lbl_arm_passive = Label.new()
	lbl_arm_passive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_arm_passive.add_theme_font_size_override("font_size", 11)
	lbl_arm_passive.add_theme_color_override("font_color", Color(0.54, 0.92, 0.72))
	sk_scroll.add_child(lbl_arm_passive)

	lbl_arm_skills = Label.new()
	lbl_arm_skills.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_arm_skills.add_theme_font_size_override("font_size", 11)
	lbl_arm_skills.add_theme_color_override("font_color", COL_TEXT)
	sk_scroll.add_child(lbl_arm_skills)

	return p


# ============================================================================
# ABA 3: PREPARO DE MARCHA & DELEGACAO PARA BENTO (3 TAREFAS)
# ============================================================================

func _build_tab_prep(parent: Control) -> Control:
	var p := _make_page(parent)

	lbl_prep_status = Label.new()
	lbl_prep_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_prep_status.add_theme_font_size_override("font_size", 11)
	lbl_prep_status.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	p.add_child(lbl_prep_status)

	btn_prep_spar = Button.new()
	btn_prep_spar.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_prep_spar.custom_minimum_size = Vector2(0, 50)
	btn_prep_spar.text = "1. TREINO NO BONECO DE PALHA\n+45 XP Maestria na arma atual · +15 Folego Max · +25 Impeto inicial"
	btn_prep_spar.pressed.connect(func() -> void: prep_requested.emit("weapon_spar"))
	p.add_child(btn_prep_spar)

	btn_prep_medic = Button.new()
	btn_prep_medic.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_prep_medic.custom_minimum_size = Vector2(0, 50)
	btn_prep_medic.text = "2. REVISAO DO MEDICO DE CAMPO\n+1 Carga do Medico na proxima batalha · Cura ferimento de Bento"
	btn_prep_medic.pressed.connect(func() -> void: prep_requested.emit("medic_kit"))
	p.add_child(btn_prep_medic)

	btn_prep_morale = Button.new()
	btn_prep_morale.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_prep_morale.custom_minimum_size = Vector2(0, 50)
	btn_prep_morale.text = "3. PRELECAO NA FOGUEIRA\n+5 Fama · +14% Moral inicial · Aliados entram com +18% Vida maxima"
	btn_prep_morale.pressed.connect(func() -> void: prep_requested.emit("morale_drill"))
	p.add_child(btn_prep_morale)

	_add_divider(p, COL_GOLD_DIM, 1)

	var del_box := PanelContainer.new()
	del_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	del_box.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.09, 0.13, 0.92), COL_IRON, COL_COBALT, 3, 2, 11, 8))
	p.add_child(del_box)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	del_box.add_child(dv)

	lbl_del_header = Label.new()
	lbl_del_header.text = "DELEGACAO PARA BENTO (LIBERA COMO CABO)"
	lbl_del_header.add_theme_font_size_override("font_size", 11)
	lbl_del_header.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	dv.add_child(lbl_del_header)

	lbl_del_status = Label.new()
	lbl_del_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_del_status.add_theme_font_size_override("font_size", 11)
	lbl_del_status.add_theme_color_override("font_color", COL_TEXT_DIM)
	dv.add_child(lbl_del_status)

	var del_row := HBoxContainer.new()
	del_row.add_theme_constant_override("separation", 6)
	dv.add_child(del_row)

	btn_del_scout = Button.new()
	btn_del_scout.text = "PATRULHAR\n+10% Moral · +15 Imp"
	btn_del_scout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_del_scout.custom_minimum_size = Vector2(0, 50)
	btn_del_scout.pressed.connect(func() -> void: delegate_requested.emit("scout_vau"))
	del_row.add_child(btn_del_scout)

	btn_del_supply = Button.new()
	btn_del_supply.text = "ATADURAS\n+1 Carga Medica"
	btn_del_supply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_del_supply.custom_minimum_size = Vector2(0, 50)
	btn_del_supply.pressed.connect(func() -> void: delegate_requested.emit("supply_run"))
	del_row.add_child(btn_del_supply)

	btn_del_sabotage = Button.new()
	btn_del_sabotage.text = "SABOTAR ARQUEIROS\n-30% Flechas (Cap+)"
	btn_del_sabotage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_del_sabotage.custom_minimum_size = Vector2(0, 50)
	btn_del_sabotage.pressed.connect(func() -> void: delegate_requested.emit("sabotage_archers"))
	del_row.add_child(btn_del_sabotage)

	return p


# ============================================================================
# ABA 4: COMANDO (ARVORE ESTRATEGISTA VS INSTINTIVO + PLANO PRE-BATALHA)
# ============================================================================

func _build_tab_command(parent: Control) -> Control:
	var p := _make_page(parent)

	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _accent_box(Color(0.10, 0.09, 0.06, 0.94), COL_GOLD_DIM, COL_GOLD_BRIGHT, 3, 2, 11, 7))
	p.add_child(hdr)

	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 2)
	hdr.add_child(hv)

	lbl_cmd_cp = Label.new()
	lbl_cmd_cp.text = "PONTOS DE COMANDO (CP): 0 disponiveis (Total ganho: 0)"
	lbl_cmd_cp.add_theme_font_size_override("font_size", 12)
	lbl_cmd_cp.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	hv.add_child(lbl_cmd_cp)

	lbl_cmd_spec = Label.new()
	lbl_cmd_spec.text = "Especializacao Suprema: Livre (misture T1/T2; Suprema trava o ramo oposto)"
	lbl_cmd_spec.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_cmd_spec.add_theme_font_size_override("font_size", 10)
	lbl_cmd_spec.add_theme_color_override("font_color", COL_TEXT_DIM)
	hv.add_child(lbl_cmd_spec)

	var inner := _make_scroll(p)

	# Ramo Estrategista
	var lbl_s_hdr := Label.new()
	lbl_s_hdr.text = "RAMO ESTRATEGISTA · CONTROLE, MAPAS E BRECHA CRITICA"
	lbl_s_hdr.add_theme_font_size_override("font_size", 11)
	lbl_s_hdr.add_theme_color_override("font_color", Color(0.48, 0.84, 1.0))
	inner.add_child(lbl_s_hdr)

	for perk in StoryData.get_perks_by_branch("strategist"):
		_build_perk_card(inner, perk, COL_COBALT)

	_add_divider(inner, COL_IRON, 1)

	# Ramo Instintivo
	var lbl_i_hdr := Label.new()
	lbl_i_hdr.text = "RAMO INSTINTIVO · FURIA, MORAL E GRITO DA VIRADA"
	lbl_i_hdr.add_theme_font_size_override("font_size", 11)
	lbl_i_hdr.add_theme_color_override("font_color", Color(1.0, 0.62, 0.34))
	inner.add_child(lbl_i_hdr)

	for perk in StoryData.get_perks_by_branch("instinctive"):
		_build_perk_card(inner, perk, COL_CRIMSON)

	_add_divider(inner, COL_GOLD_DIM, 1)

	# Mesa Tatica: Plano Pre-Batalha
	lbl_plan_header = Label.new()
	lbl_plan_header.text = "MESA TATICA: PLANO PRE-BATALHA (LIBERA COMO CAPITAO)"
	lbl_plan_header.add_theme_font_size_override("font_size", 11)
	lbl_plan_header.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	inner.add_child(lbl_plan_header)

	for plan_id in StoryData.PRE_BATTLE_PLAN_ORDER:
		var plan := StoryData.get_pre_battle_plan(plan_id)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.08, 0.11, 0.92), COL_IRON, COL_GOLD_DIM, 3, 2, 10, 6))
		inner.add_child(card)
		plan_cards[plan_id] = card

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		cv.add_child(row)

		var title := Label.new()
		title.text = str(plan.get("name", plan_id)).to_upper()
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.add_theme_font_size_override("font_size", 11)
		title.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
		row.add_child(title)

		var pbtn := Button.new()
		pbtn.text = "SELECIONAR"
		pbtn.custom_minimum_size = Vector2(118, 25)
		var pid_cap := plan_id
		pbtn.pressed.connect(func() -> void:
			ui_sound_requested.emit("ui_click")
			pre_battle_plan_selected.emit(pid_cap)
		)
		row.add_child(pbtn)
		plan_btns[plan_id] = pbtn

		var desc := Label.new()
		desc.text = "%s\nRisco: %s" % [str(plan.get("pros", "")), str(plan.get("cons", ""))]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 10)
		desc.add_theme_color_override("font_color", COL_TEXT_DIM)
		cv.add_child(desc)

	return p


func _build_perk_card(parent: Control, perk: Dictionary, branch_col: Color) -> void:
	var pid: String = str(perk.get("id", ""))
	var is_sup: bool = bool(perk.get("is_supreme", false))

	var card := PanelContainer.new()
	var left_w := 4 if is_sup else 3
	card.add_theme_stylebox_override("panel", _accent_box(Color(0.08, 0.085, 0.11, 0.92), COL_IRON, branch_col, left_w, 2, 10, 6))
	parent.add_child(card)
	perk_cards[pid] = card

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 3)
	card.add_child(cv)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 6)
	cv.add_child(top_row)

	var tier_tag := "[SUPREMA]" if is_sup else "[T%d]" % int(perk.get("tier", 1))
	var lbl_n := Label.new()
	lbl_n.text = "%s %s" % [tier_tag, str(perk.get("short", pid)).to_upper()]
	lbl_n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_n.add_theme_font_size_override("font_size", 11)
	lbl_n.add_theme_color_override("font_color", COL_GOLD_BRIGHT if is_sup else COL_TEXT)
	top_row.add_child(lbl_n)

	var btn := Button.new()
	btn.text = "[CUSTO: 1 CP]"
	btn.custom_minimum_size = Vector2(150, 26)
	btn.pressed.connect(func() -> void:
		perk_unlock_requested.emit(pid)
	)
	top_row.add_child(btn)
	perk_btns[pid] = btn

	var lbl_d := Label.new()
	lbl_d.text = str(perk.get("desc", ""))
	lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_d.add_theme_font_size_override("font_size", 10)
	lbl_d.add_theme_color_override("font_color", COL_TEXT_DIM)
	cv.add_child(lbl_d)


# ============================================================================
# ABA 5: MAPA DE GUERRA COMPLETO (3 ATOS · 6 BATALHAS)
# ============================================================================

func _build_tab_map(parent: Control) -> Control:
	var p := _make_page(parent)

	var inner := _make_scroll(p)

	var last_act := 0
	var act_headers := {
		1: "ATO I · FRONTEIRA DO SERTAO VERMELHO",
		2: "ATO II · GUERRA DAS CAPITANIAS",
		3: "ATO III (FINAL) · A COROA DO PLANALTO",
	}

	for b in StoryData.BATTLES:
		var bid: String = str(b.get("id", "1.1"))
		var act_num: int = int(b.get("act", 1))
		if act_num != last_act:
			if last_act != 0:
				_add_divider(inner, COL_GOLD_DIM, 1)
			var ah := Label.new()
			ah.text = str(act_headers.get(act_num, "ATO %d" % act_num))
			ah.add_theme_font_size_override("font_size", 11)
			ah.add_theme_color_override("font_color", COL_GOLD_BRIGHT if act_num == 3 else COL_GOLD)
			inner.add_child(ah)
			last_act = act_num

		var enemy_col: Color = b.get("enemy_color", COL_CRIMSON)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _accent_box(Color(0.08, 0.085, 0.105, 0.94), COL_IRON, enemy_col, 4, 3, 10, 7))
		inner.add_child(card)
		battle_cards[bid] = card

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var row1 := HBoxContainer.new()
		row1.add_theme_constant_override("separation", 6)
		cv.add_child(row1)

		var lbl_t := Label.new()
		lbl_t.text = str(b.get("short_title", bid)).to_upper()
		lbl_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_t.add_theme_font_size_override("font_size", 12)
		lbl_t.add_theme_color_override("font_color", COL_TEXT)
		row1.add_child(lbl_t)

		var lbl_st := Label.new()
		lbl_st.text = "JOGAVEL"
		lbl_st.add_theme_font_size_override("font_size", 10)
		lbl_st.add_theme_color_override("font_color", COL_GOLD)
		row1.add_child(lbl_st)
		battle_status_badges[bid] = lbl_st

		var btn_sel := Button.new()
		btn_sel.text = "SELECIONAR"
		btn_sel.custom_minimum_size = Vector2(106, 25)
		btn_sel.pressed.connect(func() -> void:
			ui_sound_requested.emit("ui_click")
			selected_battle_id = bid
			battle_selected.emit(bid)
			if last_campaign:
				sync_campaign(last_campaign)
		)
		row1.add_child(btn_sel)
		battle_sel_btns[bid] = btn_sel

		var lbl_meta := Label.new()
		lbl_meta.text = "%s · Chefe: %s (%s)" % [
			str(b.get("enemy_faction_name", "")),
			str(b.get("boss_name", "")),
			str(b.get("boss_archetype", "")),
		]
		lbl_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_meta.add_theme_font_size_override("font_size", 10)
		lbl_meta.add_theme_color_override("font_color", enemy_col.lightened(0.32))
		cv.add_child(lbl_meta)

		var lbl_desc := Label.new()
		lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_desc.add_theme_font_size_override("font_size", 10)
		lbl_desc.add_theme_color_override("font_color", COL_TEXT_DIM)
		cv.add_child(lbl_desc)
		battle_desc_labels[bid] = lbl_desc

	_add_divider(p, COL_IRON, 1)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	p.add_child(diff_row)

	var dl := Label.new()
	dl.text = "DESAFIO:"
	dl.add_theme_font_size_override("font_size", 11)
	dl.add_theme_color_override("font_color", COL_TEXT_DIM)
	dl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	diff_row.add_child(dl)

	btn_diff_padrao = Button.new()
	btn_diff_padrao.text = "PADRAO (Guerra)"
	btn_diff_padrao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_diff_padrao.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		difficulty_changed.emit("padrao")
	)
	diff_row.add_child(btn_diff_padrao)

	btn_diff_vet = Button.new()
	btn_diff_vet.text = "VETERANO (+25% Fama)"
	btn_diff_vet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_diff_vet.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		difficulty_changed.emit("veterano")
	)
	diff_row.add_child(btn_diff_vet)

	return p


# ============================================================================
# NAVEGACAO E SINCRONIZACAO COMPLETA COM CampaignState
# ============================================================================

func set_tab(tab_id: String, emit_sig := true) -> void:
	var safe_tab := tab_id if tab_pages.has(tab_id) else "officers"
	active_tab = safe_tab
	for tid_raw in tab_pages.keys():
		var tid: String = str(tid_raw)
		(tab_pages[tid] as Control).visible = (tid == safe_tab)
		var b: Button = tab_btns[tid]
		var on := (tid == safe_tab)
		_style_btn(
			b,
			Color(0.24, 0.17, 0.07, 0.96) if on else Color(0.09, 0.10, 0.13, 0.85),
			COL_GOLD_BRIGHT if on else COL_IRON,
			COL_GOLD_BRIGHT if on else COL_TEXT_DIM,
			10
		)
	if rot_bar:
		rot_bar.visible = (safe_tab == "armory")
	if emit_sig:
		tab_changed.emit(safe_tab)


func show_feedback(msg: String, is_good := true) -> void:
	if msg.is_empty():
		feedback_panel.visible = false
		return
	feedback_panel.visible = true
	lbl_feedback.text = msg
	var accent := COL_EMERALD if is_good else COL_GOLD_BRIGHT
	var bg := Color(0.07, 0.14, 0.10, 0.95) if is_good else Color(0.18, 0.12, 0.06, 0.95)
	feedback_panel.add_theme_stylebox_override("panel", _accent_box(bg, accent, accent, 3, 2, 10, 5))
	lbl_feedback.add_theme_color_override("font_color", Color(0.88, 1.0, 0.90) if is_good else Color(1.0, 0.92, 0.72))


func sync_campaign(c: CampaignState) -> void:
	last_campaign = c
	var rank_order := c.get_rank_order()
	var rank_data := StoryData.get_rank(c.rank_id)
	var avail_cp := c.get_available_command_points()
	var total_cp := c.get_total_command_points()

	# Top bar
	lbl_top_rank.text = "PATENTE: %s" % c.get_rank_short()
	lbl_top_fame.text = "FAMA: %d" % c.fame
	lbl_top_cp.text = "CP: %d LIVRE(S)" % avail_cp if avail_cp > 0 else "CP: 0"
	lbl_top_cp.add_theme_color_override("font_color", COL_GOLD_BRIGHT if avail_cp > 0 else COL_TEXT_DIM)
	lbl_top_save.text = c.last_saved_text
	lbl_top_prep.text = "Preparo: %s  ·  %s" % [c.get_active_prep_label(), c.get_fame_aura_label()]

	# Titulo evolutivo do acampamento
	match rank_order:
		0:
			lbl_camp_title.text = "ACAMPAMENTO DO PELOTAO (RECRUTA)"
		1:
			lbl_camp_title.text = "ACAMPAMENTO DO ESQUADRAO (CABO)"
		2:
			lbl_camp_title.text = "QUARTEL DA COMPANHIA (CAPITAO · 100)"
		3:
			lbl_camp_title.text = "QUARTEL DO BATALHAO (MESTRE · 1.000)"
		_:
			lbl_camp_title.text = "QUARTEL-GENERAL DA COROA (GENERAL)"

	var act_now := c.get_current_act()
	lbl_camp_sub.text = "COROA DO PLANALTO · ATO %d · %s" % [
		act_now,
		"PLANALTO UNIFICADO!" if c.campaign_completed else ("CAVALO [H] LIBERADO" if c.has_horse() else "FRONTEIRA EM GUERRA"),
	]

	# Destaque visual na aba COMANDO quando ha CP sobrando
	var cmd_btn: Button = tab_btns["command"]
	cmd_btn.text = "COMANDO (%d)" % avail_cp if avail_cp > 0 else "COMANDO"

	# Aba 1: Oficiais, Patente 1..5 & Cronica
	lbl_rank_progress.text = "PATENTE %d/5 · %s (%s)\nLiberado: %s\nProximo marco: %s" % [
		rank_order + 1,
		str(rank_data.get("title_upper", c.get_rank_title())),
		str(rank_data.get("troops", "Solo")),
		str(rank_data.get("unlocks", "")),
		str(rank_data.get("next_hint", "")),
	]
	var chron := c.get_current_chronicle()
	lbl_chronicle_excerpt.text = "%s\n%s" % [
		str(chron.get("title", "")),
		str(chron.get("diplomatic_note", "")),
	]

	_refresh_officer_dialogue()

	var spec_lbl := "LIVRE"
	if c.specialization == "strategist":
		spec_lbl = "ESTRATEGISTA"
	elif c.specialization == "instinctive":
		spec_lbl = "INSTINTIVO"

	lbl_record_summary.text = "CAMPANHA · Batalhas: %d (%d vitorias) · Abates: %d · Parries: %d · Doutrina: %s\nTeodoro: %s  ·  Bento: %s (Nv.%d)" % [
		c.battles_played,
		c.battles_won,
		c.total_kills,
		c.total_parries,
		spec_lbl,
		c.sergeant_status.to_upper(),
		c.bento_status.to_upper(),
		c.bento_exp,
	]

	# Aba 2: Arsenal & Maestria
	for s_id_raw in ["sword_shield", "halberd", "greatsword"]:
		var s_id: String = str(s_id_raw)
		var meta: Dictionary = VauHUD.WEAPON_META[s_id]
		var lvl := c.get_mastery_level(s_id)
		var xp_in := c.get_mastery_xp_in_level(s_id)
		var is_sel: bool = (s_id == c.weapon_style)
		var btn: Button = weapon_btns[s_id]
		btn.text = "%s  [Maestria Nv.%d]\n%s" % [meta["title"], lvl, meta["role"]]
		_style_btn(
			btn,
			Color(0.20, 0.15, 0.08, 0.96) if is_sel else Color(0.08, 0.09, 0.12, 0.80),
			COL_GOLD_BRIGHT if is_sel else COL_IRON,
			COL_GOLD_BRIGHT if is_sel else COL_TEXT,
			12
		)
		(weapon_xp_labels[s_id] as Label).text = "Nv.%d (%d / 100 XP)" % [lvl, xp_in]
		(weapon_xp_bars[s_id] as ProgressBar).value = float(xp_in)

	var active_meta: Dictionary = VauHUD.WEAPON_META[c.weapon_style]
	var cur_lvl := c.get_mastery_level(c.weapon_style)
	var dmg_pct := (cur_lvl - 1) * 9
	lbl_arm_title.text = "%s · MAESTRIA NV.%d" % [active_meta["title"], cur_lvl]
	lbl_arm_bonus.text = "Bonus de Maestria ativo: +%d%% Dano de Combate e +%d%% Dano de Skills" % [dmg_pct, (cur_lvl - 1) * 10]
	lbl_arm_passive.text = "PASSIVA: %s" % str(active_meta["passive"])
	lbl_arm_skills.text = "\n".join(active_meta["skills"])

	# Aba 3: Preparo & Delegacao (3 botoes)
	if c.prep_done_this_cycle:
		lbl_prep_status.text = "PREPARO CONCLUIDO: %s" % c.get_active_prep_label()
	else:
		lbl_prep_status.text = "ESCOLHA 1 PREPARO ANTES DE MARCHAR (recarrega apos cada batalha):"

	for pair in [
		[btn_prep_spar, "weapon_spar"],
		[btn_prep_medic, "medic_kit"],
		[btn_prep_morale, "morale_drill"],
	]:
		var b: Button = pair[0]
		var pid: String = str(pair[1])
		b.disabled = c.prep_done_this_cycle
		var chosen := (c.active_prep == pid)
		_style_btn(
			b,
			Color(0.12, 0.24, 0.15, 0.95) if chosen else Color(0.09, 0.10, 0.13, 0.88),
			COL_EMERALD if chosen else COL_IRON,
			Color(0.86, 1.0, 0.90) if chosen else (COL_TEXT if not c.prep_done_this_cycle else COL_TEXT_DIM),
			11
		)

	var can_sabotage := c.is_capitao_or_higher()
	if not c.is_cabo_or_higher():
		lbl_del_header.text = "DELEGACAO PARA BENTO [TRAVADA — REQUER PATENTE CABO]"
		lbl_del_status.text = "Suba a Cabo (Esquadrao de 5) para delegar patrulhas e ataduras. Como Capitao (100), libera Sabotar Arqueiros!"
		for db in [btn_del_scout, btn_del_supply, btn_del_sabotage]:
			db.disabled = true
			_style_btn(db, Color(0.07, 0.08, 0.10, 0.72), COL_IRON, COL_TEXT_DIM, 10)
		btn_del_sabotage.text = "SABOTAR ARQUEIROS\n[Requer Capitao]"
	elif c.bento_status == "ferido":
		lbl_del_header.text = "DELEGACAO PARA BENTO [INDISPONIVEL — BENTO FERIDO]"
		lbl_del_status.text = "Bento se feriu na ultima batalha. Use '2. Revisao do Medico' acima para cura-lo antes de delegar."
		for db in [btn_del_scout, btn_del_supply, btn_del_sabotage]:
			db.disabled = true
			_style_btn(db, Color(0.14, 0.08, 0.08, 0.80), COL_CRIMSON, COL_TEXT_DIM, 10)
	elif c.delegation_done_this_cycle:
		lbl_del_header.text = "DELEGACAO PARA BENTO (EXP. NV.%d) — CONCLUIDA" % c.bento_exp
		lbl_del_status.text = str(c.delegation_result.get("summary", "Tarefa concluida."))
		for db in [btn_del_scout, btn_del_supply, btn_del_sabotage]:
			db.disabled = true
			_style_btn(db, Color(0.08, 0.10, 0.13, 0.75), COL_IRON, COL_TEXT_DIM, 10)
	else:
		var bento_role := "TENENTE BENTO" if can_sabotage else "BENTO"
		lbl_del_header.text = "DELEGACAO PARA %s (EXP. NV.%d · %d%% SUCESSO)" % [bento_role, c.bento_exp, c.get_bento_success_chance()]
		lbl_del_status.text = "Sucesso rende bonus extra na proxima batalha; falha atrasa a patrulha (-5% Moral), mas aumenta a experiencia de Bento."
		btn_del_scout.disabled = false
		btn_del_supply.disabled = false
		_style_btn(btn_del_scout, Color(0.11, 0.18, 0.28, 0.94), COL_COBALT, COL_TEXT, 10)
		_style_btn(btn_del_supply, Color(0.10, 0.22, 0.18, 0.94), COL_EMERALD, COL_TEXT, 10)

		if can_sabotage:
			btn_del_sabotage.disabled = false
			btn_del_sabotage.text = "SABOTAR ARQUEIROS\n-30% Flechas · +12 Imp"
			_style_btn(btn_del_sabotage, Color(0.28, 0.14, 0.08, 0.95), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 10)
		else:
			btn_del_sabotage.disabled = true
			btn_del_sabotage.text = "SABOTAR ARQUEIROS\n[Requer Capitao]"
			_style_btn(btn_del_sabotage, Color(0.07, 0.08, 0.10, 0.72), COL_IRON, COL_TEXT_DIM, 10)

	# Aba 4: Comando (CP + Arvore Estrategista/Instintivo + Plano Pre-Batalha)
	_sync_command_tab(c, avail_cp, total_cp)

	# Aba 5: Mapa de Guerra (6 Batalhas)
	_sync_map_tab(c)


func _sync_command_tab(c: CampaignState, avail_cp: int, total_cp: int) -> void:
	lbl_cmd_cp.text = "PONTOS DE COMANDO (CP): %d DISPONIVEL(IS)  ·  Total ganho: %d" % [avail_cp, total_cp]
	if c.specialization == "strategist":
		lbl_cmd_spec.text = "ESPECIALIZACAO SUPREMA: ESTRATEGISTA SUPREMO (Leitura de Brecha ativa · Instintivo Supremo travado)"
		lbl_cmd_spec.add_theme_color_override("font_color", Color(0.48, 0.88, 1.0))
	elif c.specialization == "instinctive":
		lbl_cmd_spec.text = "ESPECIALIZACAO SUPREMA: INSTINTIVO SUPREMO (Grito da Virada ativo · Estrategista Supremo travado)"
		lbl_cmd_spec.add_theme_color_override("font_color", Color(1.0, 0.62, 0.34))
	else:
		lbl_cmd_spec.text = "Especializacao Suprema: Livre (misture T1/T2; com 2 talentos + Capitao, sele sua doutrina!)"
		lbl_cmd_spec.add_theme_color_override("font_color", COL_TEXT_DIM)

	for pid in StoryData.COMMAND_PERK_ORDER:
		var perk := StoryData.get_command_perk(pid)
		var btn: Button = perk_btns[pid]
		var card: PanelContainer = perk_cards[pid]
		var branch: String = str(perk.get("branch", "strategist"))
		var is_sup: bool = bool(perk.get("is_supreme", false))
		var cost: int = int(perk.get("cost", 1))
		var branch_col := COL_COBALT if branch == "strategist" else COL_CRIMSON

		if c.has_perk(pid):
			btn.text = "[DESBLOQUEADO]"
			btn.disabled = true
			_style_btn(btn, Color(0.10, 0.24, 0.14, 0.94), COL_EMERALD, Color(0.78, 1.0, 0.84), 10)
			card.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.13, 0.09, 0.94), COL_EMERALD, COL_EMERALD, 4 if is_sup else 3, 2, 10, 6))
		elif is_sup and c.specialization != "" and c.specialization != branch:
			btn.text = "[BLOQUEADO PELO RAMO OPOSTO]"
			btn.disabled = true
			_style_btn(btn, Color(0.14, 0.07, 0.07, 0.82), COL_CRIMSON.darkened(0.25), Color(0.82, 0.52, 0.50), 9)
			card.add_theme_stylebox_override("panel", _accent_box(Color(0.08, 0.06, 0.06, 0.82), COL_IRON, COL_IRON, 3, 2, 10, 6))
		else:
			var check := c.can_unlock_perk(pid)
			var can_buy := bool(check.get("ok", false))
			btn.disabled = false
			if can_buy:
				btn.text = "[CUSTO: %d CP]" % cost
				_style_btn(
					btn,
					Color(0.26, 0.18, 0.07, 0.96) if is_sup else (Color(0.11, 0.22, 0.34, 0.95) if branch == "strategist" else Color(0.30, 0.12, 0.08, 0.95)),
					COL_GOLD_BRIGHT,
					COL_GOLD_BRIGHT,
					10
				)
				card.add_theme_stylebox_override("panel", _accent_box(Color(0.10, 0.10, 0.12, 0.95), COL_GOLD_DIM, COL_GOLD_BRIGHT if is_sup else branch_col, 4 if is_sup else 3, 2, 10, 6))
			else:
				btn.text = "[CUSTO: %d CP]" % cost
				_style_btn(btn, Color(0.08, 0.09, 0.11, 0.84), COL_IRON, COL_TEXT_DIM, 10)
				card.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.075, 0.095, 0.88), COL_IRON, branch_col.darkened(0.25), 4 if is_sup else 3, 2, 10, 6))

	# Mesa Tatica: Plano Pre-Batalha
	var plan_unlocked := c.is_capitao_or_higher()
	if plan_unlocked:
		lbl_plan_header.text = "MESA TATICA: PLANO PRE-BATALHA (ATIVO: %s)" % c.get_pre_battle_plan_label().to_upper()
		lbl_plan_header.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	else:
		lbl_plan_header.text = "MESA TATICA: PLANO PRE-BATALHA [TRAVADA — LIBERA COMO CAPITAO (100)]"
		lbl_plan_header.add_theme_color_override("font_color", COL_TEXT_DIM)

	for plan_id in StoryData.PRE_BATTLE_PLAN_ORDER:
		var pbtn: Button = plan_btns[plan_id]
		var pcard: PanelContainer = plan_cards[plan_id]
		var is_active := (c.pre_battle_plan == plan_id)
		if not plan_unlocked:
			pbtn.disabled = true
			pbtn.text = "TRAVADO (CAP+)"
			_style_btn(pbtn, Color(0.07, 0.08, 0.10, 0.72), COL_IRON, COL_TEXT_DIM, 10)
			pcard.add_theme_stylebox_override("panel", _accent_box(Color(0.06, 0.065, 0.08, 0.80), COL_IRON, COL_IRON, 3, 2, 10, 6))
		else:
			pbtn.disabled = false
			pbtn.text = "ATIVO" if is_active else "SELECIONAR"
			_style_btn(
				pbtn,
				Color(0.28, 0.20, 0.07, 0.96) if is_active else Color(0.09, 0.11, 0.14, 0.88),
				COL_GOLD_BRIGHT if is_active else COL_IRON,
				COL_GOLD_BRIGHT if is_active else COL_TEXT,
				10
			)
			pcard.add_theme_stylebox_override(
				"panel",
				_accent_box(
					Color(0.12, 0.10, 0.07, 0.95) if is_active else Color(0.07, 0.08, 0.10, 0.90),
					COL_GOLD_BRIGHT if is_active else COL_IRON,
					COL_GOLD_BRIGHT if is_active else COL_GOLD_DIM,
					4 if is_active else 3,
					2,
					10,
					6
				)
			)


func _sync_map_tab(c: CampaignState) -> void:
	selected_battle_id = c.selected_battle
	if not c.is_battle_unlocked(selected_battle_id):
		selected_battle_id = c.get_next_recommended_battle()

	for b in StoryData.BATTLES:
		var bid: String = str(b.get("id", "1.1"))
		var unlocked := c.is_battle_unlocked(bid)
		var st := c.get_battle_status(bid)
		var is_sel := (bid == selected_battle_id)
		var enemy_col: Color = b.get("enemy_color", COL_CRIMSON)

		var badge_lbl: Label = battle_status_badges[bid]
		var desc_lbl: Label = battle_desc_labels[bid]
		var sel_btn: Button = battle_sel_btns[bid]
		var card: PanelContainer = battle_cards[bid]

		if not unlocked:
			badge_lbl.text = "BLOQUEADA"
			badge_lbl.add_theme_color_override("font_color", COL_TEXT_DIM)
		elif st == "destaque_cabo":
			badge_lbl.text = "DISTINCAO"
			badge_lbl.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
		elif st == "promovido":
			badge_lbl.text = "PROMOVIDO"
			badge_lbl.add_theme_color_override("font_color", COL_EMERALD)
		elif st == "basica":
			badge_lbl.text = "BASICA"
			badge_lbl.add_theme_color_override("font_color", COL_GOLD)
		else:
			badge_lbl.text = "JOGAVEL"
			badge_lbl.add_theme_color_override("font_color", COL_GOLD_BRIGHT)

		var basic_obj := StoryData.get_battle_basic_obj(bid, c.rank_id)
		var feat_obj := StoryData.get_battle_feat_obj(bid, c.rank_id)
		desc_lbl.text = "Basico: %s\nFeito: %s" % [basic_obj, feat_obj]

		if not unlocked:
			sel_btn.disabled = true
			sel_btn.text = "TRAVADA"
			_style_btn(sel_btn, Color(0.07, 0.075, 0.09, 0.72), COL_IRON, COL_TEXT_DIM, 10)
			card.add_theme_stylebox_override("panel", _accent_box(Color(0.06, 0.065, 0.08, 0.76), COL_IRON, enemy_col.darkened(0.45), 4, 3, 10, 7))
		else:
			sel_btn.disabled = false
			sel_btn.text = "SELECIONADA" if is_sel else "SELECIONAR"
			_style_btn(
				sel_btn,
				Color(0.28, 0.20, 0.07, 0.96) if is_sel else Color(0.09, 0.11, 0.14, 0.88),
				COL_GOLD_BRIGHT if is_sel else COL_IRON,
				COL_GOLD_BRIGHT if is_sel else COL_TEXT,
				10
			)
			card.add_theme_stylebox_override(
				"panel",
				_accent_box(
					Color(0.12, 0.10, 0.08, 0.96) if is_sel else Color(0.08, 0.085, 0.105, 0.92),
					COL_GOLD_BRIGHT if is_sel else COL_IRON,
					enemy_col,
					5 if is_sel else 4,
					3,
					10,
					7
				)
			)

	var sel_battle := StoryData.get_battle(selected_battle_id)
	var b_short := str(sel_battle.get("short_title", selected_battle_id)).to_upper()
	btn_march_main.text = "MARCHAR: %s (%s)" % [b_short, c.get_rank_short()]

	var is_vet := (c.difficulty_mode == "veterano")
	_style_btn(
		btn_diff_padrao,
		Color(0.14, 0.22, 0.34, 0.94) if not is_vet else Color(0.08, 0.09, 0.11, 0.78),
		COL_GOLD_BRIGHT if not is_vet else COL_IRON,
		COL_GOLD_BRIGHT if not is_vet else COL_TEXT_DIM,
		11
	)
	_style_btn(
		btn_diff_vet,
		Color(0.32, 0.10, 0.08, 0.95) if is_vet else Color(0.08, 0.09, 0.11, 0.78),
		COL_CRIMSON if is_vet else COL_IRON,
		COL_GOLD_BRIGHT if is_vet else COL_TEXT_DIM,
		11
	)


func _refresh_officer_dialogue() -> void:
	if last_campaign == null:
		return
	var d := last_campaign.get_officer_dialogue(active_officer)
	lbl_off_name.text = str(d.get("name", ""))
	lbl_off_role.text = str(d.get("role", ""))
	lbl_off_line.text = str(d.get("line", ""))
	lbl_off_hint.text = str(d.get("hint", ""))

	var colors_on := {
		"bento": Color(0.12, 0.24, 0.30, 0.96),
		"teodoro": Color(0.22, 0.17, 0.08, 0.96),
		"helena": Color(0.20, 0.12, 0.28, 0.96),
	}
	for oid_raw in officer_btns.keys():
		var oid: String = str(oid_raw)
		var btn: Button = officer_btns[oid]
		var on := (oid == active_officer)
		_style_btn(
			btn,
			colors_on.get(oid, Color(0.18, 0.15, 0.08, 0.95)) if on else Color(0.08, 0.09, 0.12, 0.80),
			COL_GOLD_BRIGHT if on else COL_IRON,
			COL_GOLD_BRIGHT if on else COL_TEXT_DIM,
			10
		)

class_name VauHUD
extends CanvasLayer

## Interface completa de COROA DO PLANALTO (estilo Mount & Blade + For Honor).
## Menu Principal com cena 3D viva, Arsenal 3D (3 Skills + Passiva), Guia de Combate,
## Opcoes, Pausa real no Esc, HUD medieval completo (Vida, Folego, Impeto, 3 Skills,
## Postura do Chefe, Mira Travada) e Tela de Resultado.

signal ui_sound_requested(sfx_name: String)
signal weapon_preview_selected(weapon_style: String)
signal hero_rotate_requested(step_rad: float)
signal weapon_battle_started(weapon_style: String)
signal difficulty_changed(mode: String)
signal skill_slot_pressed(slot: int)
signal rally_button_pressed()
signal formation_requested(mode: String)
signal tactical_eye_requested()
signal cursor_toggle_pressed()
signal pause_requested()
signal resume_requested()
signal volume_changed(val: float)
signal cam_speed_changed(val: float)
signal toggle_greybox_pressed(enabled: bool)
signal toggle_mute_pressed()
signal return_menu_pressed()
signal open_armory_from_end_pressed()
signal return_camp_from_end_pressed()
signal camp_entered_requested(initial_tab: String)
signal new_campaign_requested()
signal camp_tab_changed(tab_id: String)
signal camp_prep_requested(prep_id: String)
signal camp_delegate_requested(task_id: String)
signal camp_battle_selected(battle_id: String)
signal camp_march_requested(battle_id: String)
signal camp_perk_unlock_requested(perk_id: String)
signal camp_plan_selected(plan_id: String)
signal briefing_march_confirmed(battle_id: String)
signal mount_button_pressed()
signal prologue_replay_requested()
signal retry_pressed()
signal revive_chosen(spawn_choice: String)
signal retreat_chosen()
signal quit_requested()

const COL_BG := Color(0.055, 0.058, 0.072, 0.88)
const COL_BG_SOFT := Color(0.05, 0.055, 0.068, 0.80)
const COL_CARD := Color(0.08, 0.084, 0.102, 0.94)
const COL_GOLD := Color(0.86, 0.70, 0.34, 0.92)
const COL_GOLD_BRIGHT := Color(0.98, 0.85, 0.48, 1.0)
const COL_GOLD_DIM := Color(0.56, 0.46, 0.24, 0.65)
const COL_IRON := Color(0.32, 0.34, 0.40, 0.78)
const COL_TEXT := Color(0.94, 0.92, 0.87, 1.0)
const COL_TEXT_DIM := Color(0.70, 0.68, 0.64, 1.0)
const COL_COBALT := Color(0.20, 0.48, 0.86, 1.0)
const COL_CRIMSON := Color(0.84, 0.22, 0.18, 1.0)
const COL_EMERALD := Color(0.30, 0.82, 0.50, 1.0)
const COL_STAMINA := Color(0.24, 0.78, 0.72, 1.0)

const WEAPON_META := {
	"sword_shield": {
		"title": "ESPADA E ESCUDO",
		"role": "Duelista Tecnico · Parry Amplo",
		"passive": "Mestre do Aparar: Parry recupera +48 Folego e sobe +14 Moral aliada.",
		"skills": [
			"[1] Encontrao de Escudo (35 Imp): quebra guarda e atordoa",
			"[2] Estocada de Brecha (45 Imp): avanco letal (+65% apos Parry)",
			"[3] Bastilha de Ferro (65 Imp): 8s onde cada Parry derruba em 360 graus",
		],
		"stats": {"Alcance": 0.52, "Velocidade": 0.92, "Defesa / Parry": 0.96, "Quebra-Escudo": 0.62},
		"accent": Color(0.34, 0.68, 0.96),
	},
	"halberd": {
		"title": "ALABARDA / LANCA LONGA",
		"role": "Alcance Dominante · Anti-Investida",
		"passive": "Alcance Dominante: ponta da haste da +25% dano e interrompe golpes inimigos.",
		"skills": [
			"[1] Varredura em Arco (35 Imp): corte 360 graus que limpa a linha",
			"[2] Lanca Fincada (45 Imp): trava investida de chefe com contra-golpe critico",
			"[3] Turbilhao da Vanguarda (65 Imp): 3 giros avancando rasgando linhas",
		],
		"stats": {"Alcance": 0.98, "Velocidade": 0.72, "Defesa / Parry": 0.68, "Quebra-Escudo": 0.76},
		"accent": Color(0.46, 0.84, 0.46),
	},
	"greatsword": {
		"title": "MONTANTE (ESPADAO)",
		"role": "Hiper-Armadura · Terror na Moral",
		"passive": "Furia Inabalavel: Hiper-Armadura em golpes fortes e choque de medo ao abater.",
		"skills": [
			"[1] Quebra-Muralha (35 Imp): impacto vertical que estilhaca escudos",
			"[2] Corte da Tempestade (50 Imp): corte amplo que arremessa soldados longe",
			"[3] Peso do General (70 Imp): treme o chao, derruba rivais e +18 Moral",
		],
		"stats": {"Alcance": 0.80, "Velocidade": 0.54, "Defesa / Parry": 0.62, "Quebra-Escudo": 0.98},
		"accent": Color(0.96, 0.54, 0.24),
	},
}

var current_screen := "main_menu"
var parent_screen := "main_menu"
var selected_weapon := "sword_shield"
var selected_difficulty := "padrao"
var mastery_cache: Dictionary = {"sword_shield": 1, "halberd": 1, "greatsword": 1}

var screen_main_menu: Control
var screen_camp: CampPanel
var screen_briefing: Control
var screen_armory: Control
var screen_controls: Control
var screen_options: Control
var screen_pause: Control
var screen_battle: Control
var screen_downed: Control
var screen_ended: Control

var lbl_menu_act: Label
var lbl_menu_rank: Label
var btn_menu_play: Button
var btn_menu_new: Button
var _confirm_new_campaign := false
var lbl_menu_equipped: Label
var lbl_menu_brief_tag: Label
var lbl_menu_brief_name: Label
var lbl_menu_brief_info: Label

# Pre-Battle War Briefing modal nodes
var briefing_battle_id := "1.1"
var lbl_brief_sub: Label
var lbl_brief_title: Label
var brief_faction_panel: PanelContainer
var lbl_brief_faction: Label
var lbl_brief_quote: Label
var lbl_brief_body: Label
var lbl_brief_basic: Label
var lbl_brief_feat: Label
var lbl_brief_prep: Label
var btn_brief_march: Button

# Armory dynamic nodes
var armory_weapon_btns: Dictionary = {}
var armory_stat_bars: Dictionary = {}
var lbl_armory_weapon_title: Label
var lbl_armory_passive: Label
var lbl_armory_skills: Label
var btn_diff_padrao_arm: Button
var btn_diff_vet_arm: Button

# Options dynamic nodes
var sld_volume: HSlider
var lbl_vol_val: Label
var chk_mute: CheckButton
var sld_cam: HSlider
var lbl_cam_val: Label
var chk_greybox: CheckButton
var chk_veterano_opt: CheckButton
var _syncing_options := false

# Battle HUD dynamic nodes
var damage_vignette: ColorRect
var damage_flash_alpha := 0.0
var low_hp_pulse := false
var lbl_rank: Label
var lbl_squad_counts: Label
var lbl_morale_val: Label
var bar_morale: ProgressBar
var medic_tokens: MedicTokensBar
var lbl_terrain_pill: Label

var basic_obj_panel: PanelContainer
var feat_obj_panel: PanelContainer
var conquest_panel: PanelContainer
var lbl_conquest_status: Label
var bar_conquest: ProgressBar
var ko_panel: PanelContainer
var lbl_ko_count: Label
var lbl_combo_count: Label
var lbl_basic_obj: Label
var lbl_feat_obj: Label
var boss_box: PanelContainer
var lbl_boss_name: Label
var bar_boss: ProgressBar
var bar_boss_posture: ProgressBar
var lock_pill: PanelContainer
var lbl_lock_pill: Label
var lbl_alert: Label
var alert_timer := 0.0

var lbl_hp_num: Label
var lbl_hp_flags: Label
var bar_hp: ProgressBar
var lbl_stam_num: Label
var lbl_combat_state: Label
var bar_stamina: ProgressBar
var lbl_impetus_num: Label
var bar_impetus: ImpetusBarCustom

var lbl_weapon_hud: Label
var skill_btns: Array[Button] = []
var btn_rally: Button
var btn_cursor_mode: Button
var lbl_key_hints: Label
var minimap: CompassMinimap
var fh_guard_widget: ForHonorGuardWidget
var squad_side_panel: SquadSidePanel

# Comando de Patente (Cabo -> General: Formacoes [Z/X/C] + Olhar [V] + Cavalo [H])
var cabo_cmd_panel: PanelContainer
var lbl_cabo_squad_hdr: Label
var btn_form_wedge: Button
var btn_form_wall: Button
var btn_form_pincer: Button
var btn_tactical_eye: Button
var btn_horse_mount: Button
var tactical_eye_overlay: PanelContainer
var lbl_tactical_eye_banner: Label
var _cursor_free_state := false
var _has_horse_hint := false
var _last_mor_col := Color(-1, -1, -1)
var _last_hp_col := Color(-1, -1, -1)
var _last_stam_col := Color(-1, -1, -1)
var _last_form_styled := ""
var _last_eye_styled := ""
var _last_horse_styled := ""

# Downed / Medic decision nodes
var lbl_downed_badge: Label
var lbl_downed_debuffs: Label
var lbl_downed_places: Label
var btn_revive_medic: Button
var btn_revive_squad: Button

# End screen nodes
var lbl_pause_sub: Label
var lbl_end_sub: Label
var lbl_end_title: Label
var lbl_end_badge: Label
var lbl_end_col_left: Label
var lbl_end_col_right: Label


func _ready() -> void:
	_build_battle_hud()
	_build_main_menu()
	_build_camp_screen()
	_build_briefing_screen()
	_build_armory_screen()
	_build_controls_screen()
	_build_options_screen()
	_build_pause_screen()
	_build_downed_screen()
	_build_end_screen()
	show_screen("main_menu")


func _process(delta: float) -> void:
	if alert_timer > 0.0:
		alert_timer -= delta
		if alert_timer <= 0.0 and lbl_alert:
			lbl_alert.visible = false
	if damage_vignette:
		damage_flash_alpha = maxf(0.0, damage_flash_alpha - delta * 2.1)
		var pulse_a := (0.10 + sin(Time.get_ticks_msec() * 0.008) * 0.05) if (low_hp_pulse and current_screen == "battle") else 0.0
		var final_a := maxf(damage_flash_alpha, pulse_a)
		damage_vignette.color = Color(0.75, 0.06, 0.05, final_a)
		damage_vignette.visible = final_a > 0.01


func trigger_damage_flash(strength := 0.45) -> void:
	damage_flash_alpha = maxf(damage_flash_alpha, clampf(strength * 0.42, 0.12, 0.42))


# ============================================================================
# ESTILOS MEDIEVAIS (FERRO ESCURO, COURO E FILETE DOURADO FINO)
# ============================================================================

func _box(bg: Color, border: Color, bw := 1, rad := 3, pad_x := 14, pad_y := 9) -> StyleBoxFlat:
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


func _accent_box(bg: Color, border: Color, left_col: Color, left_w := 3, rad := 2, pad_x := 14, pad_y := 9) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = left_w
	s.border_width_right = 1
	s.border_width_top = 1
	s.border_width_bottom = 1
	s.set_corner_radius_all(rad)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	if left_w > 1:
		s.border_color = left_col
	return s


func _fill(col: Color, rad := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(rad)
	return s


func _style_nav_btn(btn: Button, primary := false) -> void:
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 18 if primary else 16)
	btn.add_theme_color_override("font_color", COL_GOLD_BRIGHT if primary else COL_TEXT)
	btn.add_theme_color_override("font_hover_color", COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_pressed_color", COL_GOLD)

	var norm := StyleBoxFlat.new()
	norm.bg_color = Color(0.16, 0.12, 0.06, 0.88) if primary else Color(0.08, 0.085, 0.105, 0.56)
	norm.border_color = COL_GOLD if primary else Color(0.32, 0.34, 0.40, 0.55)
	norm.border_width_left = 4 if primary else 2
	norm.border_width_top = 1 if primary else 0
	norm.border_width_right = 1 if primary else 0
	norm.border_width_bottom = 1 if primary else 0
	norm.set_corner_radius_all(2)
	norm.content_margin_left = 18
	norm.content_margin_right = 16
	norm.content_margin_top = 12 if primary else 10
	norm.content_margin_bottom = 12 if primary else 10

	var hov := norm.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.24, 0.18, 0.08, 0.94) if primary else Color(0.14, 0.13, 0.12, 0.82)
	hov.border_color = COL_GOLD_BRIGHT
	hov.border_width_left = 5

	var prs := norm.duplicate() as StyleBoxFlat
	prs.bg_color = Color(0.11, 0.09, 0.05, 0.95)
	prs.border_color = COL_GOLD

	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", prs)
	btn.add_theme_stylebox_override("focus", hov)


func _style_action_btn(btn: Button, bg: Color, border: Color, font_col := COL_TEXT, font_sz := 13) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD_BRIGHT)
	var n := _box(bg, border, 1, 3, 10, 7)
	var h := _box(bg.lightened(0.12), COL_GOLD_BRIGHT, 1, 3, 10, 7)
	var p := _box(bg.darkened(0.15), border, 1, 3, 10, 7)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", h)


func _make_left_vignette() -> TextureRect:
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.30, 0.58, 1.0])
	g.colors = PackedColorArray([
		Color(0.025, 0.030, 0.044, 0.94),
		Color(0.025, 0.030, 0.044, 0.72),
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


func _add_divider(parent: Control, col := COL_GOLD_DIM, thickness := 1) -> void:
	var sep := ColorRect.new()
	sep.color = col
	sep.custom_minimum_size = Vector2(0, thickness)
	parent.add_child(sep)


# ============================================================================
# 1. MENU PRINCIPAL
# ============================================================================

func _build_main_menu() -> void:
	screen_main_menu = Control.new()
	screen_main_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(screen_main_menu)

	screen_main_menu.add_child(_make_left_vignette())

	var col := VBoxContainer.new()
	col.anchor_left = 0.0
	col.anchor_top = 0.0
	col.anchor_bottom = 1.0
	col.offset_left = 44
	col.offset_right = 430
	col.offset_top = 38
	col.offset_bottom = -28
	col.add_theme_constant_override("separation", 10)
	screen_main_menu.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	header.alignment = BoxContainer.ALIGNMENT_BEGIN
	col.add_child(header)

	var crest := GaviaoCrest.new()
	crest.custom_minimum_size = Vector2(56, 66)
	header.add_child(crest)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 2)
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(title_box)

	var lbl_sup := Label.new()
	lbl_sup.text = "BRASIL MEDIEVAL · GUERRA CIVIL"
	lbl_sup.add_theme_font_size_override("font_size", 11)
	lbl_sup.add_theme_color_override("font_color", COL_GOLD)
	title_box.add_child(lbl_sup)

	var lbl_title := Label.new()
	lbl_title.text = "COROA DO PLANALTO"
	lbl_title.add_theme_font_size_override("font_size", 27)
	lbl_title.add_theme_color_override("font_color", COL_TEXT)
	lbl_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	lbl_title.add_theme_constant_override("shadow_offset_x", 2)
	lbl_title.add_theme_constant_override("shadow_offset_y", 2)
	title_box.add_child(lbl_title)

	lbl_menu_act = Label.new()
	lbl_menu_act.text = "ATO I · FRONTEIRA DO SERTAO VERMELHO"
	lbl_menu_act.add_theme_font_size_override("font_size", 12)
	lbl_menu_act.add_theme_color_override("font_color", COL_TEXT_DIM)
	title_box.add_child(lbl_menu_act)

	_add_divider(col, COL_GOLD, 2)

	var rank_strip := PanelContainer.new()
	rank_strip.add_theme_stylebox_override("panel", _box(Color(0.08, 0.11, 0.18, 0.72), Color(0.28, 0.54, 0.88, 0.55), 1, 2, 12, 7))
	col.add_child(rank_strip)
	lbl_menu_rank = Label.new()
	lbl_menu_rank.text = "PATENTE: SOLDADO RASO  ·  CAPITANIA: COROA DO PLANALTO"
	lbl_menu_rank.add_theme_font_size_override("font_size", 11)
	lbl_menu_rank.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	rank_strip.add_child(lbl_menu_rank)

	var sp1 := Control.new()
	sp1.custom_minimum_size = Vector2(0, 12)
	col.add_child(sp1)

	btn_menu_play = Button.new()
	btn_menu_play.text = "INICIAR CAMPANHA (ACAMPAMENTO)"
	_style_nav_btn(btn_menu_play, true)
	btn_menu_play.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		_confirm_new_campaign = false
		camp_entered_requested.emit("officers")
	)
	col.add_child(btn_menu_play)

	btn_menu_new = Button.new()
	btn_menu_new.text = "NOVA CAMPANHA (ZERAR PROGRESSO)"
	btn_menu_new.visible = false
	_style_nav_btn(btn_menu_new, false)
	btn_menu_new.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		if not _confirm_new_campaign:
			_confirm_new_campaign = true
			btn_menu_new.text = "CLIQUE NOVAMENTE PARA ZERAR SAVE!"
			btn_menu_new.add_theme_color_override("font_color", COL_CRIMSON)
		else:
			_confirm_new_campaign = false
			btn_menu_new.text = "NOVA CAMPANHA (ZERAR PROGRESSO)"
			btn_menu_new.add_theme_color_override("font_color", COL_TEXT)
			new_campaign_requested.emit()
	)
	col.add_child(btn_menu_new)

	var b_armory := Button.new()
	b_armory.text = "ARSENAL 3D & MAESTRIA"
	_style_nav_btn(b_armory, false)
	b_armory.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		_confirm_new_campaign = false
		camp_entered_requested.emit("armory")
	)
	col.add_child(b_armory)

	var b_guide := Button.new()
	b_guide.text = "GUIA DE COMBATE & PROMOCAO"
	_style_nav_btn(b_guide, false)
	b_guide.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		parent_screen = "main_menu"
		show_screen("controls")
	)
	col.add_child(b_guide)

	var b_opts := Button.new()
	b_opts.text = "OPCOES"
	_style_nav_btn(b_opts, false)
	b_opts.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		parent_screen = "main_menu"
		show_screen("options")
	)
	col.add_child(b_opts)

	var b_quit := Button.new()
	b_quit.text = "SAIR"
	_style_nav_btn(b_quit, false)
	b_quit.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		quit_requested.emit()
	)
	col.add_child(b_quit)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)

	_add_divider(col, COL_IRON, 1)

	lbl_menu_equipped = Label.new()
	lbl_menu_equipped.text = "Equipado: Espada e Escudo (Maestria Nv.1)"
	lbl_menu_equipped.add_theme_font_size_override("font_size", 12)
	lbl_menu_equipped.add_theme_color_override("font_color", COL_GOLD)
	col.add_child(lbl_menu_equipped)

	var lbl_ver := Label.new()
	lbl_ver.text = "Campanha Completa · 6 Batalhas · Atos I-III · Godot 4"
	lbl_ver.add_theme_font_size_override("font_size", 11)
	lbl_ver.add_theme_color_override("font_color", COL_TEXT_DIM)
	col.add_child(lbl_ver)

	var brief := PanelContainer.new()
	brief.anchor_left = 1.0
	brief.anchor_right = 1.0
	brief.anchor_top = 1.0
	brief.anchor_bottom = 1.0
	brief.offset_left = -390
	brief.offset_right = -26
	brief.offset_top = -112
	brief.offset_bottom = -26
	brief.add_theme_stylebox_override("panel", _accent_box(COL_BG_SOFT, COL_IRON, COL_GOLD, 3, 2, 14, 10))
	screen_main_menu.add_child(brief)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 3)
	brief.add_child(bv)

	lbl_menu_brief_tag = Label.new()
	lbl_menu_brief_tag.text = "PROXIMA OPERACAO · BATALHA 1.1"
	lbl_menu_brief_tag.add_theme_font_size_override("font_size", 11)
	lbl_menu_brief_tag.add_theme_color_override("font_color", COL_GOLD)
	bv.add_child(lbl_menu_brief_tag)

	lbl_menu_brief_name = Label.new()
	lbl_menu_brief_name.text = "O Choque do Vau Seco"
	lbl_menu_brief_name.add_theme_font_size_override("font_size", 16)
	lbl_menu_brief_name.add_theme_color_override("font_color", COL_TEXT)
	bv.add_child(lbl_menu_brief_name)

	lbl_menu_brief_info = Label.new()
	lbl_menu_brief_info.text = "Lider: Sargento Teodoro · Duelo: Alferes Gaspar"
	lbl_menu_brief_info.add_theme_font_size_override("font_size", 12)
	lbl_menu_brief_info.add_theme_color_override("font_color", COL_TEXT_DIM)
	bv.add_child(lbl_menu_brief_info)


func _build_camp_screen() -> void:
	screen_camp = CampPanel.new()
	add_child(screen_camp)
	screen_camp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_camp.visible = false
	screen_camp.ui_sound_requested.connect(func(sfx: String) -> void: ui_sound_requested.emit(sfx))
	screen_camp.prologue_replay_requested.connect(func() -> void: prologue_replay_requested.emit())
	screen_camp.tab_changed.connect(func(tid: String) -> void: camp_tab_changed.emit(tid))
	screen_camp.weapon_selected.connect(func(st: String) -> void: weapon_preview_selected.emit(st))
	screen_camp.hero_rotate_requested.connect(func(step: float) -> void: hero_rotate_requested.emit(step))
	screen_camp.difficulty_changed.connect(func(m: String) -> void: difficulty_changed.emit(m))
	screen_camp.prep_requested.connect(func(pid: String) -> void: camp_prep_requested.emit(pid))
	screen_camp.delegate_requested.connect(func(tid: String) -> void: camp_delegate_requested.emit(tid))
	screen_camp.battle_selected.connect(func(bid: String) -> void: camp_battle_selected.emit(bid))
	screen_camp.march_requested.connect(func(bid: String) -> void: camp_march_requested.emit(bid))
	screen_camp.perk_unlock_requested.connect(func(pid: String) -> void: camp_perk_unlock_requested.emit(pid))
	screen_camp.pre_battle_plan_selected.connect(func(pid: String) -> void: camp_plan_selected.emit(pid))
	screen_camp.back_to_menu_requested.connect(func() -> void: return_menu_pressed.emit())


func _build_briefing_screen() -> void:
	var m := _make_modal(760, 565, "CONSELHO DE GUERRA", "ATO I · BRIEFING DE BATALHA")
	screen_briefing = m["root"]
	var v: VBoxContainer = m["vbox"]
	lbl_brief_sub = v.get_child(0) as Label
	lbl_brief_title = v.get_child(1) as Label

	# Faixa de Capitania Rival, Bioma e Chefe
	brief_faction_panel = PanelContainer.new()
	brief_faction_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.08, 0.11, 0.94), COL_IRON, COL_CRIMSON, 4, 2, 12, 7))
	v.add_child(brief_faction_panel)
	lbl_brief_faction = Label.new()
	lbl_brief_faction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_brief_faction.add_theme_font_size_override("font_size", 12)
	lbl_brief_faction.add_theme_color_override("font_color", COL_TEXT)
	brief_faction_panel.add_child(lbl_brief_faction)

	# Citacao do General Rival em destaque dourado
	var q_box := PanelContainer.new()
	q_box.add_theme_stylebox_override("panel", _accent_box(Color(0.14, 0.11, 0.05, 0.92), COL_GOLD_DIM, COL_GOLD_BRIGHT, 4, 2, 14, 8))
	v.add_child(q_box)
	lbl_brief_quote = Label.new()
	lbl_brief_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_brief_quote.add_theme_font_size_override("font_size", 12)
	lbl_brief_quote.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	q_box.add_child(lbl_brief_quote)

	# Corpo do briefing dentro de ScrollContainer para zero overflow
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	var body_v := VBoxContainer.new()
	body_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_v.add_theme_constant_override("separation", 8)
	sc.add_child(body_v)

	lbl_brief_body = Label.new()
	lbl_brief_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_brief_body.add_theme_font_size_override("font_size", 12)
	lbl_brief_body.add_theme_color_override("font_color", COL_TEXT)
	body_v.add_child(lbl_brief_body)

	var obj_cols := HBoxContainer.new()
	obj_cols.add_theme_constant_override("separation", 10)
	body_v.add_child(obj_cols)

	var basic_card := PanelContainer.new()
	basic_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	basic_card.add_theme_stylebox_override("panel", _accent_box(Color(0.06, 0.09, 0.14, 0.92), COL_IRON, COL_COBALT, 3, 2, 11, 8))
	obj_cols.add_child(basic_card)
	lbl_brief_basic = Label.new()
	lbl_brief_basic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_brief_basic.add_theme_font_size_override("font_size", 11)
	lbl_brief_basic.add_theme_color_override("font_color", Color(0.84, 0.92, 1.0))
	basic_card.add_child(lbl_brief_basic)

	var feat_card := PanelContainer.new()
	feat_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feat_card.add_theme_stylebox_override("panel", _accent_box(Color(0.12, 0.095, 0.05, 0.94), COL_GOLD_DIM, COL_GOLD_BRIGHT, 3, 2, 11, 8))
	obj_cols.add_child(feat_card)
	lbl_brief_feat = Label.new()
	lbl_brief_feat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_brief_feat.add_theme_font_size_override("font_size", 11)
	lbl_brief_feat.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	feat_card.add_child(lbl_brief_feat)

	# Resumo de Preparo, Plano Pre-Batalha e Patente
	var prep_box := PanelContainer.new()
	prep_box.add_theme_stylebox_override("panel", _box(Color(0.06, 0.068, 0.085, 0.92), COL_IRON, 1, 2, 12, 7))
	v.add_child(prep_box)
	lbl_brief_prep = Label.new()
	lbl_brief_prep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_brief_prep.add_theme_font_size_override("font_size", 11)
	lbl_brief_prep.add_theme_color_override("font_color", COL_TEXT_DIM)
	prep_box.add_child(lbl_brief_prep)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	v.add_child(btn_row)

	var b_back := Button.new()
	b_back.text = "VOLTAR AO ACAMPAMENTO"
	b_back.custom_minimum_size = Vector2(220, 44)
	_style_action_btn(b_back, Color(0.11, 0.12, 0.15, 0.94), COL_IRON, COL_TEXT, 12)
	b_back.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		show_screen("camp")
	)
	btn_row.add_child(b_back)

	btn_brief_march = Button.new()
	btn_brief_march.text = "MARCHAR PARA A BATALHA"
	btn_brief_march.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_brief_march.custom_minimum_size = Vector2(0, 44)
	_style_action_btn(btn_brief_march, Color(0.32, 0.21, 0.06, 0.98), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 14)
	btn_brief_march.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		briefing_march_confirmed.emit(briefing_battle_id)
	)
	btn_row.add_child(btn_brief_march)


func show_battle_briefing(battle_id: String, campaign: CampaignState) -> void:
	briefing_battle_id = battle_id
	var b := StoryData.get_battle(battle_id)
	var enemy_col: Color = b.get("enemy_color", COL_CRIMSON)

	lbl_brief_sub.text = str(b.get("act_title", "BRIEFING DE GUERRA")).to_upper()
	lbl_brief_title.text = str(b.get("title", "BATALHA " + battle_id)).to_upper()

	brief_faction_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.07, 0.08, 0.11, 0.94), COL_IRON, enemy_col, 4, 2, 12, 7))
	lbl_brief_faction.text = "CAPITANIA RIVAL: %s  ·  CHEFE: %s (%s)\nTERRENO & CLIMA: %s  ·  %s" % [
		str(b.get("enemy_faction_name", "")),
		str(b.get("boss_name", "")),
		str(b.get("boss_archetype", "")),
		str(b.get("biome", "")),
		str(b.get("weather", "")),
	]

	lbl_brief_quote.text = str(b.get("rival_quote", ""))
	lbl_brief_body.text = str(b.get("briefing", ""))

	var r_short := campaign.get_rank_short()
	lbl_brief_basic.text = "OBJETIVO BASICO (%s)\n%s" % [
		r_short,
		StoryData.get_battle_basic_obj(battle_id, campaign.rank_id),
	]
	lbl_brief_feat.text = "FEITO EXTRAORDINARIO (%s)\n%s" % [
		r_short,
		StoryData.get_battle_feat_obj(battle_id, campaign.rank_id),
	]

	var plan_txt := campaign.get_pre_battle_plan_label() if campaign.is_capitao_or_higher() else "Travado (libera como Capitao 100)"
	var spec_txt := "Estrategista Supremo" if campaign.specialization == "strategist" else ("Instintivo Supremo" if campaign.specialization == "instinctive" else "Livre")
	var diff_txt := "VETERANO (+25% Fama)" if campaign.difficulty_mode == "veterano" else "PADRAO"
	lbl_brief_prep.text = "PREPARO ATIVO: %s\nPLANO PRE-BATALHA: %s  ·  DOUTRINA: %s  ·  DESAFIO: %s" % [
		campaign.get_active_prep_label(),
		plan_txt,
		spec_txt,
		diff_txt,
	]
	btn_brief_march.text = "MARCHAR PARA A BATALHA: %s" % str(b.get("short_title", battle_id)).to_upper()
	show_screen("briefing")


func sync_campaign(c: CampaignState) -> void:
	if screen_camp:
		screen_camp.sync_campaign(c)

	var has_prog := c.has_saved_progress and (c.battles_played > 0 or c.fame > 0 or c.prep_done_this_cycle or c.get_mastery_level("sword_shield") > 1 or c.get_mastery_level("halberd") > 1 or c.get_mastery_level("greatsword") > 1)
	if lbl_menu_act:
		var chron := c.get_current_chronicle()
		lbl_menu_act.text = str(chron.get("title", "ATO I · FRONTEIRA DO SERTAO VERMELHO"))
	if lbl_menu_rank:
		lbl_menu_rank.text = "PATENTE: %s  ·  FAMA: %d  ·  CP: %d  ·  BATALHAS: %d" % [
			c.get_rank_short(),
			c.fame,
			c.get_available_command_points(),
			c.battles_played,
		]
	if btn_menu_play:
		btn_menu_play.text = "CONTINUAR CAMPANHA (ACAMPAMENTO)" if has_prog else "INICIAR CAMPANHA (ACAMPAMENTO)"
	if btn_menu_new:
		btn_menu_new.visible = has_prog
		if not has_prog:
			_confirm_new_campaign = false
			btn_menu_new.text = "NOVA CAMPANHA (ZERAR PROGRESSO)"
			btn_menu_new.add_theme_color_override("font_color", COL_TEXT)
	if lbl_menu_brief_tag:
		var b := StoryData.get_battle(c.selected_battle)
		var tag_prefix := "PLANALTO UNIFICADO · " if c.campaign_completed else "PROXIMA OPERACAO · "
		lbl_menu_brief_tag.text = "%sBATALHA %s (%s)" % [tag_prefix, str(b.get("id", c.selected_battle)), c.get_rank_short()]
		lbl_menu_brief_name.text = str(b.get("title", "O Choque do Vau Seco"))
		lbl_menu_brief_info.text = "%s · Chefe: %s (%s)" % [
			str(b.get("enemy_faction_name", "")),
			str(b.get("boss_name", "")),
			str(b.get("weather", "")),
		]


func show_camp_feedback(msg: String, is_good := true) -> void:
	if screen_camp:
		screen_camp.show_feedback(msg, is_good)


func set_camp_tab(tab_id: String, emit_sig := true) -> void:
	if screen_camp:
		screen_camp.set_tab(tab_id, emit_sig)


# ============================================================================
# 2. ARSENAL 3D (3 SKILLS + PASSIVA POR ARMA)
# ============================================================================

func _build_armory_screen() -> void:
	screen_armory = Control.new()
	screen_armory.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(screen_armory)

	screen_armory.add_child(_make_left_vignette())

	var left := PanelContainer.new()
	left.anchor_left = 0.0
	left.anchor_top = 0.0
	left.anchor_bottom = 1.0
	left.offset_left = 24
	left.offset_right = 492
	left.offset_top = 18
	left.offset_bottom = -18
	left.add_theme_stylebox_override("panel", _box(COL_BG, COL_GOLD_DIM, 1, 3, 16, 12))
	screen_armory.add_child(left)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	left.add_child(v)

	var top_tag := Label.new()
	top_tag.text = "PREPARO DE MARCHA · BATALHA 1.1"
	top_tag.add_theme_font_size_override("font_size", 11)
	top_tag.add_theme_color_override("font_color", COL_GOLD)
	v.add_child(top_tag)

	var title := Label.new()
	title.text = "ARSENAL DO RECRUTA"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", COL_TEXT)
	v.add_child(title)

	_add_divider(v, COL_GOLD_DIM, 1)

	for style_id in ["sword_shield", "halberd", "greatsword"]:
		var meta: Dictionary = WEAPON_META[style_id]
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 44)
		btn.text = "%s\n%s" % [meta["title"], meta["role"]]
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func() -> void: weapon_preview_selected.emit(style_id))
		v.add_child(btn)
		armory_weapon_btns[style_id] = btn

	_add_divider(v, COL_IRON, 1)

	lbl_armory_weapon_title = Label.new()
	lbl_armory_weapon_title.add_theme_font_size_override("font_size", 13)
	lbl_armory_weapon_title.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	v.add_child(lbl_armory_weapon_title)

	var stat_grid := VBoxContainer.new()
	stat_grid.add_theme_constant_override("separation", 3)
	v.add_child(stat_grid)

	for s_name in ["Alcance", "Velocidade", "Defesa / Parry", "Quebra-Escudo"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		stat_grid.add_child(row)

		var sl := Label.new()
		sl.text = s_name
		sl.custom_minimum_size = Vector2(110, 0)
		sl.add_theme_font_size_override("font_size", 11)
		sl.add_theme_color_override("font_color", COL_TEXT_DIM)
		row.add_child(sl)

		var bar := ProgressBar.new()
		bar.max_value = 100.0
		bar.value = 50.0
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0, 7)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("background", _fill(Color(0.14, 0.15, 0.19), 2))
		bar.add_theme_stylebox_override("fill", _fill(COL_GOLD, 2))
		row.add_child(bar)
		armory_stat_bars[s_name] = bar

	var sk_box := PanelContainer.new()
	sk_box.add_theme_stylebox_override("panel", _accent_box(Color(0.10, 0.09, 0.08, 0.90), COL_IRON, COL_GOLD, 3, 2, 10, 7))
	v.add_child(sk_box)
	var sk_v := VBoxContainer.new()
	sk_v.add_theme_constant_override("separation", 4)
	sk_box.add_child(sk_v)

	lbl_armory_passive = Label.new()
	lbl_armory_passive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_armory_passive.add_theme_font_size_override("font_size", 11)
	lbl_armory_passive.add_theme_color_override("font_color", Color(0.54, 0.92, 0.72))
	sk_v.add_child(lbl_armory_passive)

	lbl_armory_skills = Label.new()
	lbl_armory_skills.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_armory_skills.add_theme_font_size_override("font_size", 11)
	lbl_armory_skills.add_theme_color_override("font_color", COL_TEXT)
	sk_v.add_child(lbl_armory_skills)

	var merit := Label.new()
	merit.text = "MERITO: Sobreviver mantem Soldado Raso. Reagrupe Bento [R] e venca o Duelo contra o Alferes Gaspar para subir a CABO (5)!"
	merit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	merit.add_theme_font_size_override("font_size", 11)
	merit.add_theme_color_override("font_color", Color(0.95, 0.82, 0.44))
	v.add_child(merit)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	v.add_child(diff_row)

	var lbl_diff := Label.new()
	lbl_diff.text = "DESAFIO:"
	lbl_diff.add_theme_font_size_override("font_size", 11)
	lbl_diff.add_theme_color_override("font_color", COL_TEXT_DIM)
	lbl_diff.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	diff_row.add_child(lbl_diff)

	btn_diff_padrao_arm = Button.new()
	btn_diff_padrao_arm.text = "PADRAO (Guerra)"
	btn_diff_padrao_arm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_diff_padrao_arm.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		difficulty_changed.emit("padrao")
	)
	diff_row.add_child(btn_diff_padrao_arm)

	btn_diff_vet_arm = Button.new()
	btn_diff_vet_arm.text = "VETERANO (+25% Fama)"
	btn_diff_vet_arm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_diff_vet_arm.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		difficulty_changed.emit("veterano")
	)
	diff_row.add_child(btn_diff_vet_arm)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	v.add_child(btn_row)

	var b_back := Button.new()
	b_back.text = "VOLTAR"
	b_back.custom_minimum_size = Vector2(100, 42)
	_style_action_btn(b_back, Color(0.11, 0.12, 0.15, 0.92), COL_IRON, COL_TEXT, 13)
	b_back.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		show_screen("main_menu")
	)
	btn_row.add_child(b_back)

	var b_march := Button.new()
	b_march.text = "MARCHAR PARA O VAU SECO"
	b_march.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_march.custom_minimum_size = Vector2(0, 42)
	_style_action_btn(b_march, Color(0.30, 0.20, 0.08, 0.96), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 14)
	b_march.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		weapon_battle_started.emit(selected_weapon)
	)
	btn_row.add_child(b_march)

	var rot_bar := HBoxContainer.new()
	rot_bar.anchor_left = 1.0
	rot_bar.anchor_right = 1.0
	rot_bar.anchor_top = 1.0
	rot_bar.anchor_bottom = 1.0
	rot_bar.offset_left = -290
	rot_bar.offset_right = -28
	rot_bar.offset_top = -62
	rot_bar.offset_bottom = -24
	rot_bar.alignment = BoxContainer.ALIGNMENT_END
	rot_bar.add_theme_constant_override("separation", 6)
	screen_armory.add_child(rot_bar)

	var b_rot_l := Button.new()
	b_rot_l.text = "< [Q] Girar"
	_style_action_btn(b_rot_l, COL_BG_SOFT, COL_IRON, COL_TEXT, 12)
	b_rot_l.pressed.connect(func() -> void: hero_rotate_requested.emit(-0.55))
	rot_bar.add_child(b_rot_l)

	var b_rot_r := Button.new()
	b_rot_r.text = "Girar [E] >"
	_style_action_btn(b_rot_r, COL_BG_SOFT, COL_IRON, COL_TEXT, 12)
	b_rot_r.pressed.connect(func() -> void: hero_rotate_requested.emit(0.55))
	rot_bar.add_child(b_rot_r)


func sync_armory_weapon(style: String, mastery_map: Dictionary) -> void:
	selected_weapon = style
	mastery_cache = mastery_map.duplicate()

	for s_id_raw in armory_weapon_btns.keys():
		var s_id: String = str(s_id_raw)
		var btn: Button = armory_weapon_btns[s_id]
		var meta: Dictionary = WEAPON_META[s_id]
		var lvl: int = int(mastery_cache.get(s_id, 1))
		var is_sel: bool = (s_id == style)
		btn.text = "%s  (Maestria Nv.%d)\n%s" % [meta["title"], lvl, meta["role"]]
		var norm := StyleBoxFlat.new()
		norm.bg_color = Color(0.18, 0.14, 0.08, 0.94) if is_sel else Color(0.08, 0.09, 0.11, 0.78)
		norm.border_color = COL_GOLD_BRIGHT if is_sel else COL_IRON
		norm.border_width_left = 4 if is_sel else 2
		norm.border_width_top = 1
		norm.border_width_right = 1
		norm.border_width_bottom = 1
		norm.set_corner_radius_all(2)
		norm.content_margin_left = 10
		norm.content_margin_right = 10
		norm.content_margin_top = 4
		norm.content_margin_bottom = 4
		var hov := norm.duplicate() as StyleBoxFlat
		hov.bg_color = norm.bg_color.lightened(0.08)
		hov.border_color = COL_GOLD_BRIGHT
		btn.add_theme_stylebox_override("normal", norm)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("pressed", norm)
		btn.add_theme_stylebox_override("focus", hov)
		btn.add_theme_color_override("font_color", COL_GOLD_BRIGHT if is_sel else COL_TEXT)

	var active_meta: Dictionary = WEAPON_META[style]
	var active_lvl := int(mastery_cache.get(style, 1))
	lbl_armory_weapon_title.text = "%s · MAESTRIA NV.%d" % [active_meta["title"], active_lvl]
	lbl_armory_passive.text = "PASSIVA: %s" % str(active_meta["passive"])
	var sk_list: Array = active_meta["skills"]
	lbl_armory_skills.text = "\n".join(sk_list)

	var stats: Dictionary = active_meta["stats"]
	var accent: Color = active_meta["accent"]
	for s_name in armory_stat_bars.keys():
		var bar: ProgressBar = armory_stat_bars[s_name]
		bar.value = float(stats.get(s_name, 0.5)) * 100.0
		bar.add_theme_stylebox_override("fill", _fill(accent, 2))

	if lbl_menu_equipped:
		var d_tag := " · VETERANO" if selected_difficulty == "veterano" else ""
		lbl_menu_equipped.text = "Equipado: %s (Maestria Nv.%d)%s" % [active_meta["title"], active_lvl, d_tag]


func sync_difficulty(mode: String) -> void:
	selected_difficulty = mode
	var is_vet := (mode == "veterano")
	if btn_diff_padrao_arm:
		_style_action_btn(
			btn_diff_padrao_arm,
			Color(0.14, 0.22, 0.34, 0.94) if not is_vet else Color(0.08, 0.09, 0.11, 0.78),
			COL_GOLD_BRIGHT if not is_vet else COL_IRON,
			COL_GOLD_BRIGHT if not is_vet else COL_TEXT_DIM,
			11
		)
	if btn_diff_vet_arm:
		_style_action_btn(
			btn_diff_vet_arm,
			Color(0.32, 0.10, 0.08, 0.95) if is_vet else Color(0.08, 0.09, 0.11, 0.78),
			COL_CRIMSON if is_vet else COL_IRON,
			COL_GOLD_BRIGHT if is_vet else COL_TEXT_DIM,
			11
		)
	if chk_veterano_opt:
		_syncing_options = true
		chk_veterano_opt.button_pressed = is_vet
		_syncing_options = false
	if lbl_menu_equipped:
		var active_meta: Dictionary = WEAPON_META[selected_weapon]
		var active_lvl := int(mastery_cache.get(selected_weapon, 1))
		var d_tag := " · VETERANO" if is_vet else ""
		lbl_menu_equipped.text = "Equipado: %s (Maestria Nv.%d)%s" % [active_meta["title"], active_lvl, d_tag]


# ============================================================================
# 3. GUIA DE COMBATE + OPCOES + MENU DE PAUSA REAL (ESC)
# ============================================================================

func _make_modal(w: int, h: int, title_txt: String, subtitle_txt: String) -> Dictionary:
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.025, 0.035, 0.72)
	add_child(backdrop)

	var card := PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = -w * 0.5
	card.offset_right = w * 0.5
	card.offset_top = -h * 0.5
	card.offset_bottom = h * 0.5
	card.add_theme_stylebox_override("panel", _box(COL_CARD, COL_GOLD, 1, 3, 24, 20))
	backdrop.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)

	var lbl_s := Label.new()
	lbl_s.text = subtitle_txt
	lbl_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_s.add_theme_font_size_override("font_size", 11)
	lbl_s.add_theme_color_override("font_color", COL_GOLD)
	v.add_child(lbl_s)

	var lbl_t := Label.new()
	lbl_t.text = title_txt
	lbl_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_t.add_theme_font_size_override("font_size", 22)
	lbl_t.add_theme_color_override("font_color", COL_TEXT)
	v.add_child(lbl_t)

	_add_divider(v, COL_GOLD_DIM, 1)
	return {"root": backdrop, "vbox": v}


func _build_controls_screen() -> void:
	var m := _make_modal(750, 540, "GUIA DE COMBATE & REGRAS", "COROA DO PLANALTO · MANUAL DE CAMPO")
	screen_controls = m["root"]
	var v: VBoxContainer = m["vbox"]

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(cols)

	var c1 := VBoxContainer.new()
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1.add_theme_constant_override("separation", 4)
	cols.add_child(c1)

	var h1 := Label.new()
	h1.text = "CONTROLES DE COMBATE"
	h1.add_theme_font_size_override("font_size", 13)
	h1.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	c1.add_child(h1)

	var ctrl_lines := [
		"WASD / Setas : Mover (alinhado a camera)",
		"Mouse : Camera livre · Em Duelo [Q]: Guarda Esq / Cima / Dir",
		"Clique Esq. / J : Ataque Leve (na direcao da guarda)",
		"Clique Esq. apos Parry : CONTRA-ATAQUE LETAL!",
		"E / K : Ataque Forte (ou PARRY no clarao branco em Duelo)",
		"Clique Dir. / Shift : Bloqueio/Parry · No Forte: FINTA!",
		"F / Botao Meio (em Duelo) : QUEBRA DE GUARDA / Contra-Quebra",
		"Q : Ligar / Desligar Modo Duelo (Triangulo For Honor)",
		"Espaco : Esquiva direcional (consome Folego)",
		"1 / 2 / 3 : As 3 Skills da Arma",
		"R : Reagrupar pelotao (Grito da Virada se Instintivo)",
		"Z / X / C (CABO+) : Formacoes (Cunha / Muralha / Pinca)",
		"V (CABO+) : Olhar de General · H (CAPITAO+) : Cavalo",
		"Esc : Pausa · M : Silenciar · Tab/Alt : Soltar Mouse",
	]
	for line in ctrl_lines:
		var l := Label.new()
		l.text = line
		l.add_theme_font_size_override("font_size", 11)
		l.add_theme_color_override("font_color", COL_TEXT)
		c1.add_child(l)

	var c2 := VBoxContainer.new()
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c2.add_theme_constant_override("separation", 6)
	cols.add_child(c2)

	var h2 := Label.new()
	h2.text = "LEITURA TATICA & ESCADA DE PATENTES"
	h2.add_theme_font_size_override("font_size", 13)
	h2.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	c2.add_child(h2)

	var rules := [
		["MODO DUELO FOR HONOR [Q]:", "Ao travar mira [Q] (ou no Circulo de Duelo), abre o Triangulo de 3 Direcoes! Mova o mouse (Esq/Cima/Dir) para bloquear automaticamente naquela direcao."],
		["PARRY, QUEBRA [F] E FINTA:", "No clarao branco do triangulo, aperte [E] ou [Dir] para Parry (funciona ate em golpes laranja!). Use [F] Quebra de Guarda contra quem defende, e [Dir] no preparo do Forte para Finta!"],
		["ESCADA DE 5 PATENTES:", "Soldado Raso -> Cabo (5) -> Capitao (100, libera Cavalo [H] e Plano Pre-Batalha) -> Mestre de Campo (1.000) -> Grande General da Coroa!"],
		["ESTRATEGISTA vs INSTINTIVO:", "Gaste Pontos de Comando na aba COMANDO. Misture T1/T2 livremente; a Especializacao Suprema trava o ramo oposto."],
		["MEDICO & MERITO:", "Realize o Feito Extraordinario em cada uma das 6 batalhas para conquistar promocoes, Fama e unificar o Planalto na 3.1!"],
	]
	for r in rules:
		var lr := Label.new()
		lr.text = "%s %s" % [r[0], r[1]]
		lr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lr.add_theme_font_size_override("font_size", 11)
		lr.add_theme_color_override("font_color", COL_TEXT_DIM)
		c2.add_child(lr)

	var b_close := Button.new()
	b_close.text = "VOLTAR [ESC]"
	b_close.custom_minimum_size = Vector2(180, 40)
	b_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_action_btn(b_close, Color(0.16, 0.14, 0.10), COL_GOLD, COL_GOLD_BRIGHT, 14)
	b_close.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		go_back()
	)
	v.add_child(b_close)


func _build_options_screen() -> void:
	var m := _make_modal(500, 360, "OPCOES", "AUDIO, CAMERA E VISUAL")
	screen_options = m["root"]
	var v: VBoxContainer = m["vbox"]

	var r_vol := HBoxContainer.new()
	r_vol.add_theme_constant_override("separation", 12)
	v.add_child(r_vol)
	var l_vol := Label.new()
	l_vol.text = "Volume Geral"
	l_vol.custom_minimum_size = Vector2(150, 0)
	l_vol.add_theme_font_size_override("font_size", 14)
	r_vol.add_child(l_vol)
	sld_volume = HSlider.new()
	sld_volume.min_value = 0.0
	sld_volume.max_value = 1.0
	sld_volume.step = 0.05
	sld_volume.value = 0.85
	sld_volume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sld_volume.value_changed.connect(func(val: float) -> void:
		lbl_vol_val.text = "%d%%" % int(round(val * 100.0))
		if not _syncing_options:
			volume_changed.emit(val)
	)
	r_vol.add_child(sld_volume)
	lbl_vol_val = Label.new()
	lbl_vol_val.text = "85%"
	lbl_vol_val.custom_minimum_size = Vector2(45, 0)
	lbl_vol_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	r_vol.add_child(lbl_vol_val)

	chk_mute = CheckButton.new()
	chk_mute.text = "Silenciar todo o audio [M]"
	chk_mute.add_theme_font_size_override("font_size", 14)
	chk_mute.toggled.connect(func(_on: bool) -> void:
		if not _syncing_options:
			toggle_mute_pressed.emit()
	)
	v.add_child(chk_mute)

	var r_cam := HBoxContainer.new()
	r_cam.add_theme_constant_override("separation", 12)
	v.add_child(r_cam)
	var l_cam := Label.new()
	l_cam.text = "Sensibilidade Mouse"
	l_cam.custom_minimum_size = Vector2(150, 0)
	l_cam.add_theme_font_size_override("font_size", 14)
	r_cam.add_child(l_cam)
	sld_cam = HSlider.new()
	sld_cam.min_value = 0.4
	sld_cam.max_value = 2.2
	sld_cam.step = 0.1
	sld_cam.value = 1.0
	sld_cam.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sld_cam.value_changed.connect(func(val: float) -> void:
		lbl_cam_val.text = "%.1fx" % val
		if not _syncing_options:
			cam_speed_changed.emit(val)
	)
	r_cam.add_child(sld_cam)
	lbl_cam_val = Label.new()
	lbl_cam_val.text = "1.0x"
	lbl_cam_val.custom_minimum_size = Vector2(45, 0)
	lbl_cam_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	r_cam.add_child(lbl_cam_val)

	_add_divider(v, COL_IRON, 1)

	chk_veterano_opt = CheckButton.new()
	chk_veterano_opt.text = "Modo Veterano (Inimigos mais letais, 2 invasores no duelo, +25% Fama)"
	chk_veterano_opt.add_theme_font_size_override("font_size", 13)
	chk_veterano_opt.toggled.connect(func(on: bool) -> void:
		if not _syncing_options:
			difficulty_changed.emit("veterano" if on else "padrao")
	)
	v.add_child(chk_veterano_opt)

	chk_greybox = CheckButton.new()
	chk_greybox.text = "Modo Caixa Cinza / Greybox [G] (teste de leitura do terreno)"
	chk_greybox.add_theme_font_size_override("font_size", 13)
	chk_greybox.toggled.connect(func(on: bool) -> void:
		if not _syncing_options:
			toggle_greybox_pressed.emit(on)
	)
	v.add_child(chk_greybox)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)

	var b_ok := Button.new()
	b_ok.text = "FECHAR [ESC]"
	b_ok.custom_minimum_size = Vector2(180, 40)
	b_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_action_btn(b_ok, Color(0.16, 0.14, 0.10), COL_GOLD, COL_GOLD_BRIGHT, 14)
	b_ok.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		go_back()
	)
	v.add_child(b_ok)


func sync_options(vol: float, muted: bool, cam_spd: float, greybox: bool) -> void:
	_syncing_options = true
	if sld_volume:
		sld_volume.value = vol
		lbl_vol_val.text = "%d%%" % int(round(vol * 100.0))
	if chk_mute:
		chk_mute.button_pressed = muted
	if sld_cam:
		sld_cam.value = cam_spd
		lbl_cam_val.text = "%.1fx" % cam_spd
	if chk_greybox:
		chk_greybox.button_pressed = greybox
	_syncing_options = false


func _build_pause_screen() -> void:
	var m := _make_modal(380, 390, "BATALHA PAUSADA", "1.1 O CHOQUE DO VAU SECO")
	screen_pause = m["root"]
	var v: VBoxContainer = m["vbox"]
	lbl_pause_sub = v.get_child(0) as Label

	var b_res := Button.new()
	b_res.text = "CONTINUAR BATALHA"
	_style_nav_btn(b_res, true)
	b_res.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		resume_requested.emit()
	)
	v.add_child(b_res)

	var b_ctl := Button.new()
	b_ctl.text = "GUIA DE COMBATE & CONTROLES"
	_style_nav_btn(b_ctl, false)
	b_ctl.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		parent_screen = "paused"
		show_screen("controls")
	)
	v.add_child(b_ctl)

	var b_opt := Button.new()
	b_opt.text = "OPCOES"
	_style_nav_btn(b_opt, false)
	b_opt.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		parent_screen = "paused"
		show_screen("options")
	)
	v.add_child(b_opt)

	var b_ret := Button.new()
	b_ret.text = "REINICIAR BATALHA"
	_style_nav_btn(b_ret, false)
	b_ret.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		retry_pressed.emit()
	)
	v.add_child(b_ret)

	var b_mnu := Button.new()
	b_mnu.text = "VOLTAR AO MENU PRINCIPAL"
	_style_nav_btn(b_mnu, false)
	b_mnu.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		return_menu_pressed.emit()
	)
	v.add_child(b_mnu)


# ============================================================================
# 4. HUD MEDIEVAL COMPLETO (VIDA, FOLEGO, IMPETO, 3 SKILLS, POSTURA DO CHEFE)
# ============================================================================

func _build_battle_hud() -> void:
	screen_battle = Control.new()
	screen_battle.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_battle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen_battle)

	damage_vignette = ColorRect.new()
	damage_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	damage_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	damage_vignette.color = Color(0.75, 0.06, 0.05, 0.0)
	damage_vignette.visible = false
	screen_battle.add_child(damage_vignette)

	# --- TRIANGULO DE GUARDA COMPACTO (ESTILO FOR HONOR, DISCRETO NA CINTURA DO HEROI) ---
	fh_guard_widget = ForHonorGuardWidget.new()
	fh_guard_widget.custom_minimum_size = Vector2(116, 110)
	fh_guard_widget.size = Vector2(116, 110)
	fh_guard_widget.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fh_guard_widget.visible = false
	screen_battle.add_child(fh_guard_widget)

	# --- PAINEL LATERAL ESQUERDO DO ESQUADRAO (ESTILO SMASH + GRAB) ---
	squad_side_panel = SquadSidePanel.new()
	squad_side_panel.position = Vector2(14, 116)
	squad_side_panel.custom_minimum_size = Vector2(154, 296)
	squad_side_panel.size = Vector2(154, 296)
	squad_side_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_battle.add_child(squad_side_panel)

	# --- TOPO ESQUERDO (COMPACTO) ---
	var tl := PanelContainer.new()
	tl.position = Vector2(14, 14)
	tl.custom_minimum_size = Vector2(246, 0)
	tl.add_theme_stylebox_override("panel", _accent_box(Color(0.045, 0.050, 0.065, 0.56), Color(0.28, 0.30, 0.36, 0.45), COL_GOLD, 2, 2, 9, 5))
	screen_battle.add_child(tl)

	var vtl := VBoxContainer.new()
	vtl.add_theme_constant_override("separation", 4)
	tl.add_child(vtl)

	var r_top := HBoxContainer.new()
	r_top.add_theme_constant_override("separation", 6)
	vtl.add_child(r_top)

	lbl_rank = Label.new()
	lbl_rank.text = "SOLDADO RASO"
	lbl_rank.add_theme_font_size_override("font_size", 12)
	lbl_rank.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	lbl_rank.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_top.add_child(lbl_rank)

	lbl_squad_counts = Label.new()
	lbl_squad_counts.text = "Aliados 5 · Rivais 8"
	lbl_squad_counts.add_theme_font_size_override("font_size", 11)
	lbl_squad_counts.add_theme_color_override("font_color", COL_TEXT)
	r_top.add_child(lbl_squad_counts)

	var r_mor := HBoxContainer.new()
	r_mor.add_theme_constant_override("separation", 8)
	vtl.add_child(r_mor)

	lbl_morale_val = Label.new()
	lbl_morale_val.text = "MORAL 58%"
	lbl_morale_val.custom_minimum_size = Vector2(92, 0)
	lbl_morale_val.add_theme_font_size_override("font_size", 11)
	lbl_morale_val.add_theme_color_override("font_color", COL_TEXT_DIM)
	r_mor.add_child(lbl_morale_val)

	bar_morale = ProgressBar.new()
	bar_morale.max_value = 100.0
	bar_morale.value = 58.0
	bar_morale.show_percentage = false
	bar_morale.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_morale.custom_minimum_size = Vector2(0, 8)
	bar_morale.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar_morale.add_theme_stylebox_override("background", _fill(Color(0.14, 0.14, 0.17), 1))
	bar_morale.add_theme_stylebox_override("fill", _fill(COL_GOLD, 1))
	r_mor.add_child(bar_morale)

	var r_med := HBoxContainer.new()
	r_med.add_theme_constant_override("separation", 10)
	vtl.add_child(r_med)

	var l_med := Label.new()
	l_med.text = "MEDICO"
	l_med.add_theme_font_size_override("font_size", 11)
	l_med.add_theme_color_override("font_color", COL_TEXT_DIM)
	r_med.add_child(l_med)

	medic_tokens = MedicTokensBar.new()
	medic_tokens.custom_minimum_size = Vector2(54, 18)
	r_med.add_child(medic_tokens)

	var sep_m := Control.new()
	sep_m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_med.add_child(sep_m)

	lbl_terrain_pill = Label.new()
	lbl_terrain_pill.text = "SOLO FIRME · VENTO ->"
	lbl_terrain_pill.add_theme_font_size_override("font_size", 11)
	lbl_terrain_pill.add_theme_color_override("font_color", Color(0.84, 0.82, 0.72))
	r_med.add_child(lbl_terrain_pill)

	# --- TOPO CENTRAL: Objetivos compactos + Barra do Chefe (Vida + Postura) ---
	var tc := VBoxContainer.new()
	tc.anchor_left = 0.5
	tc.anchor_right = 0.5
	tc.offset_left = -255
	tc.offset_right = 255
	tc.offset_top = 10
	tc.add_theme_constant_override("separation", 3)
	tc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_battle.add_child(tc)

	# --- BARRA DE CONQUISTA DE SETORES (ESTILO DYNASTY WARRIORS, COMPACTA) ---
	conquest_panel = PanelContainer.new()
	conquest_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.045, 0.055, 0.075, 0.62), Color(0.36, 0.34, 0.28, 0.50), COL_GOLD_BRIGHT, 2, 2, 10, 3))
	tc.add_child(conquest_panel)

	var vconq := VBoxContainer.new()
	vconq.add_theme_constant_override("separation", 2)
	conquest_panel.add_child(vconq)

	lbl_conquest_status = Label.new()
	lbl_conquest_status.text = "FASE 1 · SETORES 0/3 · CAPITAES 0/3 · TROPAS RIVAIS ~90"
	lbl_conquest_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_conquest_status.add_theme_font_size_override("font_size", 11)
	lbl_conquest_status.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	vconq.add_child(lbl_conquest_status)

	bar_conquest = ProgressBar.new()
	bar_conquest.max_value = 100.0
	bar_conquest.value = 18.0
	bar_conquest.show_percentage = false
	bar_conquest.custom_minimum_size = Vector2(0, 6)
	bar_conquest.add_theme_stylebox_override("background", _fill(Color(0.56, 0.14, 0.12, 0.90), 1))
	bar_conquest.add_theme_stylebox_override("fill", _fill(COL_COBALT, 1))
	vconq.add_child(bar_conquest)

	basic_obj_panel = PanelContainer.new()
	basic_obj_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.045, 0.050, 0.065, 0.54), Color(0.28, 0.30, 0.36, 0.40), COL_COBALT, 2, 2, 10, 2))
	tc.add_child(basic_obj_panel)

	lbl_basic_obj = Label.new()
	lbl_basic_obj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_basic_obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_basic_obj.add_theme_font_size_override("font_size", 11)
	lbl_basic_obj.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86, 0.92))
	basic_obj_panel.add_child(lbl_basic_obj)

	feat_obj_panel = PanelContainer.new()
	feat_obj_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.10, 0.08, 0.04, 0.56), Color(0.56, 0.46, 0.24, 0.42), COL_GOLD_BRIGHT, 2, 2, 10, 2))
	tc.add_child(feat_obj_panel)

	lbl_feat_obj = Label.new()
	lbl_feat_obj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_feat_obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_feat_obj.add_theme_font_size_override("font_size", 11)
	lbl_feat_obj.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	feat_obj_panel.add_child(lbl_feat_obj)

	boss_box = PanelContainer.new()
	boss_box.add_theme_stylebox_override("panel", _box(Color(0.12, 0.035, 0.035, 0.72), COL_CRIMSON, 1, 2, 12, 5))
	boss_box.visible = false
	tc.add_child(boss_box)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 3)
	boss_box.add_child(bv)

	lbl_boss_name = Label.new()
	lbl_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_boss_name.add_theme_font_size_override("font_size", 13)
	lbl_boss_name.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	bv.add_child(lbl_boss_name)

	bar_boss = ProgressBar.new()
	bar_boss.max_value = 100.0
	bar_boss.value = 100.0
	bar_boss.show_percentage = false
	bar_boss.custom_minimum_size = Vector2(0, 10)
	bar_boss.add_theme_stylebox_override("background", _fill(Color(0.16, 0.06, 0.06), 1))
	bar_boss.add_theme_stylebox_override("fill", _fill(COL_CRIMSON, 1))
	bv.add_child(bar_boss)

	bar_boss_posture = ProgressBar.new()
	bar_boss_posture.max_value = 100.0
	bar_boss_posture.value = 0.0
	bar_boss_posture.show_percentage = false
	bar_boss_posture.custom_minimum_size = Vector2(0, 6)
	bar_boss_posture.add_theme_stylebox_override("background", _fill(Color(0.12, 0.10, 0.06), 1))
	bar_boss_posture.add_theme_stylebox_override("fill", _fill(COL_GOLD_BRIGHT, 1))
	bv.add_child(bar_boss_posture)

	lock_pill = PanelContainer.new()
	lock_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	lock_pill.add_theme_stylebox_override("panel", _box(Color(0.10, 0.09, 0.05, 0.85), COL_GOLD, 1, 2, 12, 3))
	lock_pill.visible = false
	tc.add_child(lock_pill)

	lbl_lock_pill = Label.new()
	lbl_lock_pill.add_theme_font_size_override("font_size", 11)
	lbl_lock_pill.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	lock_pill.add_child(lbl_lock_pill)

	lbl_alert = Label.new()
	lbl_alert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_alert.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_alert.add_theme_font_size_override("font_size", 14)
	lbl_alert.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.96))
	lbl_alert.add_theme_constant_override("shadow_offset_x", 2)
	lbl_alert.add_theme_constant_override("shadow_offset_y", 2)
	lbl_alert.visible = false
	tc.add_child(lbl_alert)

	# Banner de Olhar de General (visivel so quando [V] esta ativo)
	tactical_eye_overlay = PanelContainer.new()
	tactical_eye_overlay.visible = false
	tactical_eye_overlay.add_theme_stylebox_override("panel", _accent_box(Color(0.08, 0.12, 0.20, 0.92), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 4, 3, 14, 6))
	tc.add_child(tactical_eye_overlay)
	lbl_tactical_eye_banner = Label.new()
	lbl_tactical_eye_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_tactical_eye_banner.add_theme_font_size_override("font_size", 12)
	lbl_tactical_eye_banner.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	tactical_eye_overlay.add_child(lbl_tactical_eye_banner)

	# --- TOPO DIREITO: Minimapa compacto + Pausa/Mouse na mesma linha ---
	var tr := VBoxContainer.new()
	tr.anchor_left = 1.0
	tr.anchor_right = 1.0
	tr.offset_left = -144
	tr.offset_right = -14
	tr.offset_top = 12
	tr.add_theme_constant_override("separation", 4)
	screen_battle.add_child(tr)

	minimap = CompassMinimap.new()
	minimap.custom_minimum_size = Vector2(128, 128)
	tr.add_child(minimap)

	var tr_btns := HBoxContainer.new()
	tr_btns.add_theme_constant_override("separation", 4)
	tr.add_child(tr_btns)

	var b_pause := Button.new()
	b_pause.text = "[Esc]"
	b_pause.focus_mode = Control.FOCUS_NONE
	b_pause.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_btn(b_pause, Color(0.05, 0.055, 0.07, 0.56), Color(0.30, 0.32, 0.38, 0.45), COL_TEXT_DIM, 10)
	b_pause.pressed.connect(func() -> void: pause_requested.emit())
	tr_btns.add_child(b_pause)

	btn_cursor_mode = Button.new()
	btn_cursor_mode.text = "[Tab] Mouse"
	btn_cursor_mode.focus_mode = Control.FOCUS_NONE
	btn_cursor_mode.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_action_btn(btn_cursor_mode, Color(0.05, 0.055, 0.07, 0.56), Color(0.30, 0.32, 0.38, 0.45), COL_TEXT_DIM, 10)
	btn_cursor_mode.pressed.connect(func() -> void: cursor_toggle_pressed.emit())
	tr_btns.add_child(btn_cursor_mode)

	# --- CONTADOR MUSOU DE K.O. & COMBO (ABAIXO DO MINIMAPA) ---
	ko_panel = PanelContainer.new()
	ko_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.05, 0.055, 0.075, 0.64), COL_GOLD_DIM, COL_GOLD_BRIGHT, 2, 2, 8, 4))
	tr.add_child(ko_panel)

	var vko := VBoxContainer.new()
	vko.add_theme_constant_override("separation", 1)
	ko_panel.add_child(vko)

	lbl_ko_count = Label.new()
	lbl_ko_count.text = "K.O.  0"
	lbl_ko_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_ko_count.add_theme_font_size_override("font_size", 15)
	lbl_ko_count.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	vko.add_child(lbl_ko_count)

	lbl_combo_count = Label.new()
	lbl_combo_count.text = ""
	lbl_combo_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_combo_count.add_theme_font_size_override("font_size", 12)
	lbl_combo_count.add_theme_color_override("font_color", Color(1.0, 0.64, 0.20))
	lbl_combo_count.visible = false
	vko.add_child(lbl_combo_count)

	# --- BASE ESQUERDA: Vida + Folego (Stamina) + Impeto (vidro fume compacto) ---
	var bl := PanelContainer.new()
	bl.anchor_top = 1.0
	bl.anchor_bottom = 1.0
	bl.offset_left = 14
	bl.offset_right = 276
	bl.offset_top = -104
	bl.offset_bottom = -12
	bl.add_theme_stylebox_override("panel", _accent_box(Color(0.045, 0.050, 0.065, 0.58), Color(0.28, 0.30, 0.36, 0.45), COL_GOLD, 2, 2, 10, 6))
	screen_battle.add_child(bl)

	var vbl := VBoxContainer.new()
	vbl.add_theme_constant_override("separation", 4)
	bl.add_child(vbl)

	var r_hp := HBoxContainer.new()
	vbl.add_child(r_hp)

	lbl_hp_num = Label.new()
	lbl_hp_num.text = "VIDA  200 / 200"
	lbl_hp_num.add_theme_font_size_override("font_size", 12)
	lbl_hp_num.add_theme_color_override("font_color", COL_TEXT)
	lbl_hp_num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_hp.add_child(lbl_hp_num)

	lbl_hp_flags = Label.new()
	lbl_hp_flags.text = ""
	lbl_hp_flags.add_theme_font_size_override("font_size", 11)
	lbl_hp_flags.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	r_hp.add_child(lbl_hp_flags)

	bar_hp = ProgressBar.new()
	bar_hp.max_value = 200.0
	bar_hp.value = 200.0
	bar_hp.show_percentage = false
	bar_hp.custom_minimum_size = Vector2(0, 11)
	bar_hp.add_theme_stylebox_override("background", _fill(Color(0.13, 0.14, 0.17), 1))
	bar_hp.add_theme_stylebox_override("fill", _fill(COL_EMERALD, 1))
	vbl.add_child(bar_hp)

	var r_st := HBoxContainer.new()
	vbl.add_child(r_st)

	lbl_stam_num = Label.new()
	lbl_stam_num.text = "FOLEGO  100 / 100"
	lbl_stam_num.add_theme_font_size_override("font_size", 11)
	lbl_stam_num.add_theme_color_override("font_color", COL_STAMINA)
	lbl_stam_num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_st.add_child(lbl_stam_num)

	lbl_combat_state = Label.new()
	lbl_combat_state.text = ""
	lbl_combat_state.add_theme_font_size_override("font_size", 11)
	lbl_combat_state.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	r_st.add_child(lbl_combat_state)

	bar_stamina = ProgressBar.new()
	bar_stamina.max_value = 100.0
	bar_stamina.value = 100.0
	bar_stamina.show_percentage = false
	bar_stamina.custom_minimum_size = Vector2(0, 8)
	bar_stamina.add_theme_stylebox_override("background", _fill(Color(0.11, 0.15, 0.17), 1))
	bar_stamina.add_theme_stylebox_override("fill", _fill(COL_STAMINA, 1))
	vbl.add_child(bar_stamina)

	var r_imp := HBoxContainer.new()
	vbl.add_child(r_imp)

	lbl_impetus_num = Label.new()
	lbl_impetus_num.text = "IMPETO  25 / 100"
	lbl_impetus_num.add_theme_font_size_override("font_size", 11)
	lbl_impetus_num.add_theme_color_override("font_color", COL_GOLD)
	lbl_impetus_num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_imp.add_child(lbl_impetus_num)

	var l_thr := Label.new()
	l_thr.text = "SKILLS: 35 / 45 / 65"
	l_thr.add_theme_font_size_override("font_size", 10)
	l_thr.add_theme_color_override("font_color", COL_TEXT_DIM)
	r_imp.add_child(l_thr)

	bar_impetus = ImpetusBarCustom.new()
	bar_impetus.custom_minimum_size = Vector2(0, 9)
	vbl.add_child(bar_impetus)

	# --- BASE DIREITA: 3 Botoes de Skill [1][2][3] + [R] Reagrupar + Dica curta ---
	var br := VBoxContainer.new()
	br.anchor_left = 1.0
	br.anchor_right = 1.0
	br.anchor_top = 1.0
	br.anchor_bottom = 1.0
	br.offset_left = -458
	br.offset_right = -14
	br.offset_top = -86
	br.offset_bottom = -12
	br.add_theme_constant_override("separation", 3)
	br.alignment = BoxContainer.ALIGNMENT_END
	screen_battle.add_child(br)

	lbl_weapon_hud = Label.new()
	lbl_weapon_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_weapon_hud.add_theme_font_size_override("font_size", 11)
	lbl_weapon_hud.add_theme_color_override("font_color", COL_GOLD)
	lbl_weapon_hud.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	lbl_weapon_hud.add_theme_constant_override("shadow_offset_x", 1)
	lbl_weapon_hud.add_theme_constant_override("shadow_offset_y", 1)
	br.add_child(lbl_weapon_hud)

	var act_row := HBoxContainer.new()
	act_row.alignment = BoxContainer.ALIGNMENT_END
	act_row.add_theme_constant_override("separation", 4)
	br.add_child(act_row)

	skill_btns.clear()
	for i in range(3):
		var sb := Button.new()
		sb.text = "[%d] Skill %d" % [i + 1, i + 1]
		sb.focus_mode = Control.FOCUS_NONE
		sb.custom_minimum_size = Vector2(106, 35)
		_style_action_btn(sb, Color(0.14, 0.11, 0.05, 0.72), COL_GOLD, COL_TEXT, 10)
		var slot_idx := i
		sb.pressed.connect(func() -> void: skill_slot_pressed.emit(slot_idx))
		act_row.add_child(sb)
		skill_btns.append(sb)

	btn_rally = Button.new()
	btn_rally.text = "[R] Firme"
	btn_rally.focus_mode = Control.FOCUS_NONE
	btn_rally.custom_minimum_size = Vector2(98, 35)
	_style_action_btn(btn_rally, Color(0.07, 0.11, 0.18, 0.72), COL_IRON, COL_TEXT_DIM, 10)
	btn_rally.pressed.connect(func() -> void: rally_button_pressed.emit())
	act_row.add_child(btn_rally)

	lbl_key_hints = Label.new()
	lbl_key_hints.text = "[Q] Duelo · [E] Forte/Parry · [Dir] Bloq/Finta · [F] Quebra · [G] Foco · [Espaco] Esquiva"
	lbl_key_hints.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_key_hints.add_theme_font_size_override("font_size", 10)
	lbl_key_hints.add_theme_color_override("font_color", Color(0.74, 0.72, 0.68, 0.72))
	lbl_key_hints.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	lbl_key_hints.add_theme_constant_override("shadow_offset_x", 1)
	lbl_key_hints.add_theme_constant_override("shadow_offset_y", 1)
	br.add_child(lbl_key_hints)

	# --- BARRA DE COMANDO DE PATENTE (BASE CENTRAL COMPACTA — LIVRA O HEROI NA ESQUERDA!) ---
	cabo_cmd_panel = PanelContainer.new()
	cabo_cmd_panel.anchor_left = 0.5
	cabo_cmd_panel.anchor_right = 0.5
	cabo_cmd_panel.anchor_top = 1.0
	cabo_cmd_panel.anchor_bottom = 1.0
	cabo_cmd_panel.offset_left = -248
	cabo_cmd_panel.offset_right = 122
	cabo_cmd_panel.offset_top = -62
	cabo_cmd_panel.offset_bottom = -12
	cabo_cmd_panel.visible = false
	cabo_cmd_panel.add_theme_stylebox_override("panel", _accent_box(Color(0.05, 0.065, 0.10, 0.62), COL_GOLD_DIM, COL_GOLD_BRIGHT, 2, 2, 8, 4))
	screen_battle.add_child(cabo_cmd_panel)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	cabo_cmd_panel.add_child(cv)

	lbl_cabo_squad_hdr = Label.new()
	lbl_cabo_squad_hdr.text = "COMANDO DE CABO · ESQUADRAO (4/4 VIVOS)"
	lbl_cabo_squad_hdr.add_theme_font_size_override("font_size", 10)
	lbl_cabo_squad_hdr.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	cv.add_child(lbl_cabo_squad_hdr)

	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 5)
	cv.add_child(crow)

	btn_form_wedge = Button.new()
	btn_form_wedge.text = "[Z] Cunha"
	btn_form_wedge.focus_mode = Control.FOCUS_NONE
	btn_form_wedge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_form_wedge.pressed.connect(func() -> void: formation_requested.emit("wedge"))
	crow.add_child(btn_form_wedge)

	btn_form_wall = Button.new()
	btn_form_wall.text = "[X] Muralha"
	btn_form_wall.focus_mode = Control.FOCUS_NONE
	btn_form_wall.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_form_wall.pressed.connect(func() -> void: formation_requested.emit("shieldwall"))
	crow.add_child(btn_form_wall)

	btn_form_pincer = Button.new()
	btn_form_pincer.text = "[C] Pinca"
	btn_form_pincer.focus_mode = Control.FOCUS_NONE
	btn_form_pincer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_form_pincer.pressed.connect(func() -> void: formation_requested.emit("pincer"))
	crow.add_child(btn_form_pincer)

	btn_tactical_eye = Button.new()
	btn_tactical_eye.text = "[V] Olhar (3)"
	btn_tactical_eye.focus_mode = Control.FOCUS_NONE
	btn_tactical_eye.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_tactical_eye.pressed.connect(func() -> void: tactical_eye_requested.emit())
	crow.add_child(btn_tactical_eye)

	btn_horse_mount = Button.new()
	btn_horse_mount.text = "[H] Cavalo"
	btn_horse_mount.focus_mode = Control.FOCUS_NONE
	btn_horse_mount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_horse_mount.visible = false
	btn_horse_mount.pressed.connect(func() -> void: mount_button_pressed.emit())
	crow.add_child(btn_horse_mount)


# ============================================================================
# 4.5 TELA DE QUEDA / DECISAO DO MEDICO (ONDE VOLTAR + DEBUFFS EXPLICITOS)
# ============================================================================

func _build_downed_screen() -> void:
	var m := _make_modal(710, 455, "VOCE CAIU EM COMBATE", "ATENDIMENTO MEDICO · RECUO FERIDO")
	screen_downed = m["root"]
	var v: VBoxContainer = m["vbox"]

	var lbl_t := v.get_child(1) as Label
	lbl_t.add_theme_color_override("font_color", COL_CRIMSON)

	lbl_downed_badge = Label.new()
	lbl_downed_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_downed_badge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_downed_badge.add_theme_font_size_override("font_size", 13)
	lbl_downed_badge.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	v.add_child(lbl_downed_badge)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 14)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(cols)

	var deb_card := PanelContainer.new()
	deb_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deb_card.add_theme_stylebox_override("panel", _accent_box(Color(0.12, 0.05, 0.05, 0.92), COL_IRON, COL_CRIMSON, 3, 2, 14, 12))
	cols.add_child(deb_card)

	lbl_downed_debuffs = Label.new()
	lbl_downed_debuffs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_downed_debuffs.add_theme_font_size_override("font_size", 13)
	lbl_downed_debuffs.add_theme_color_override("font_color", Color(0.98, 0.84, 0.80))
	deb_card.add_child(lbl_downed_debuffs)

	var place_card := PanelContainer.new()
	place_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	place_card.add_theme_stylebox_override("panel", _accent_box(Color(0.06, 0.09, 0.13, 0.92), COL_IRON, COL_EMERALD, 3, 2, 14, 12))
	cols.add_child(place_card)

	lbl_downed_places = Label.new()
	lbl_downed_places.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_downed_places.add_theme_font_size_override("font_size", 12)
	lbl_downed_places.add_theme_color_override("font_color", COL_TEXT)
	place_card.add_child(lbl_downed_places)

	var row_spawn := HBoxContainer.new()
	row_spawn.add_theme_constant_override("separation", 10)
	v.add_child(row_spawn)

	btn_revive_medic = Button.new()
	btn_revive_medic.text = "VOLTAR NA TENDA DO MEDICO (SEGURO)"
	btn_revive_medic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_revive_medic.custom_minimum_size = Vector2(0, 46)
	_style_action_btn(btn_revive_medic, Color(0.10, 0.28, 0.18, 0.96), COL_EMERALD, Color(0.88, 1.0, 0.92), 13)
	btn_revive_medic.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		revive_chosen.emit("medic")
	)
	row_spawn.add_child(btn_revive_medic)

	btn_revive_squad = Button.new()
	btn_revive_squad.text = "VOLTAR COM O PELOTAO (PERTO DA LUTA)"
	btn_revive_squad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_revive_squad.custom_minimum_size = Vector2(0, 46)
	_style_action_btn(btn_revive_squad, Color(0.11, 0.22, 0.38, 0.96), COL_COBALT, COL_TEXT, 13)
	btn_revive_squad.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		revive_chosen.emit("squad")
	)
	row_spawn.add_child(btn_revive_squad)

	var row_alt := HBoxContainer.new()
	row_alt.alignment = BoxContainer.ALIGNMENT_CENTER
	row_alt.add_theme_constant_override("separation", 10)
	v.add_child(row_alt)

	var b_retreat := Button.new()
	b_retreat.text = "RECUAR (ENCERRAR BATALHA)"
	b_retreat.custom_minimum_size = Vector2(220, 36)
	_style_action_btn(b_retreat, Color(0.22, 0.08, 0.08, 0.92), COL_CRIMSON, Color(0.98, 0.78, 0.76), 12)
	b_retreat.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		retreat_chosen.emit()
	)
	row_alt.add_child(b_retreat)

	var b_restart := Button.new()
	b_restart.text = "REINICIAR BATALHA DO ZERO"
	b_restart.custom_minimum_size = Vector2(220, 36)
	_style_action_btn(b_restart, Color(0.11, 0.12, 0.15, 0.92), COL_IRON, COL_TEXT_DIM, 12)
	b_restart.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		retry_pressed.emit()
	)
	row_alt.add_child(b_restart)


func show_downed_choice(info: Dictionary) -> void:
	show_screen("downed")
	lbl_downed_badge.text = "Seus aliados tiraram voce da linha de frente · Cargas do Medico: %d -> %d (de %d)" % [
		int(info["charges_now"]),
		int(info["charges_after"]),
		int(info["medic_max"]),
	]
	lbl_downed_debuffs.text = "PENALIDADES DE FERIMENTO (NV.%d)\n\n• Vida Maxima: %d -> %d (-%d%%)\n• Dano de Ataque: -%d%%\n• Velocidade de Movimento: -%d%%\n• Moral do Pelotao: %d%% -> %d%% (-12%%)\n\nVoce retorna com Folego 100%% e 1.6s de protecao." % [
		int(info["next_wounded_level"]),
		int(info["old_max_hp"]),
		int(info["new_max_hp"]),
		int(info["hp_penalty_pct"]),
		int(info["dmg_penalty_pct"]),
		int(info["spd_penalty_pct"]),
		int(info["morale_now"]),
		int(info["morale_after"]),
	]
	var sq_ok := bool(info["squad_available"])
	var sq_note := "• %s:\n  Volta logo atras dos seus soldados para reagrupar na hora e retomar a pressao." % str(info["squad_label"]) if sq_ok else "• Retaguarda do Pelotao: indisponivel (nenhum aliado firme no front agora)."
	lbl_downed_places.text = "ONDE VOCE PODE VOLTAR\n\n• %s:\n  Longe do combate direto; seus aliados sob comando recuam para fechar linha com voce.\n\n%s" % [
		str(info["medic_label"]),
		sq_note,
	]
	btn_revive_squad.disabled = not sq_ok
	btn_revive_squad.modulate = Color(1.0, 1.0, 1.0) if sq_ok else Color(0.45, 0.45, 0.50)


# ============================================================================
# 5. TELA DE RESULTADO / RELATORIO DE BATALHA
# ============================================================================

func _build_end_screen() -> void:
	var m := _make_modal(710, 485, "RELATORIO DE BATALHA", "COROA DO PLANALTO · RELATORIO DE CAMPANHA")
	screen_ended = m["root"]
	var v: VBoxContainer = m["vbox"]

	lbl_end_sub = v.get_child(0) as Label
	lbl_end_title = v.get_child(1) as Label

	lbl_end_badge = Label.new()
	lbl_end_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_end_badge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_end_badge.add_theme_font_size_override("font_size", 13)
	v.add_child(lbl_end_badge)

	var stats_card := PanelContainer.new()
	stats_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_card.add_theme_stylebox_override("panel", _box(Color(0.05, 0.055, 0.07, 0.90), COL_IRON, 1, 2, 16, 12))
	v.add_child(stats_card)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	stats_card.add_child(cols)

	lbl_end_col_left = Label.new()
	lbl_end_col_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_end_col_left.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_end_col_left.add_theme_font_size_override("font_size", 12)
	lbl_end_col_left.add_theme_color_override("font_color", COL_TEXT)
	cols.add_child(lbl_end_col_left)

	lbl_end_col_right = Label.new()
	lbl_end_col_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_end_col_right.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_end_col_right.add_theme_font_size_override("font_size", 12)
	lbl_end_col_right.add_theme_color_override("font_color", COL_TEXT)
	cols.add_child(lbl_end_col_right)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)

	var b_camp := Button.new()
	b_camp.text = "VOLTAR AO ACAMPAMENTO"
	b_camp.custom_minimum_size = Vector2(215, 42)
	_style_action_btn(b_camp, Color(0.28, 0.18, 0.07), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 13)
	b_camp.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		return_camp_from_end_pressed.emit()
	)
	row.add_child(b_camp)

	var b_retry := Button.new()
	b_retry.text = "JOGAR NOVAMENTE"
	b_retry.custom_minimum_size = Vector2(165, 42)
	_style_action_btn(b_retry, Color(0.11, 0.16, 0.24), COL_COBALT, COL_TEXT, 13)
	b_retry.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		retry_pressed.emit()
	)
	row.add_child(b_retry)

	var b_menu := Button.new()
	b_menu.text = "MENU PRINCIPAL"
	b_menu.custom_minimum_size = Vector2(150, 42)
	_style_action_btn(b_menu, Color(0.10, 0.11, 0.14), COL_IRON, COL_TEXT_DIM, 13)
	b_menu.pressed.connect(func() -> void:
		ui_sound_requested.emit("ui_click")
		return_menu_pressed.emit()
	)
	row.add_child(b_menu)


# ============================================================================
# CONTROLE DE TELAS E ATUALIZACAO EM TEMPO REAL
# ============================================================================

func set_cutscene_hidden(hidden: bool) -> void:
	visible = not hidden


func show_screen(screen_id: String) -> void:
	if screen_id == "menu":
		screen_id = "main_menu"
	current_screen = screen_id
	screen_main_menu.visible = (screen_id == "main_menu")
	if screen_camp:
		screen_camp.visible = (screen_id == "camp")
	if screen_briefing:
		screen_briefing.visible = (screen_id == "briefing")
	screen_armory.visible = (screen_id == "armory")
	screen_controls.visible = (screen_id == "controls")
	screen_options.visible = (screen_id == "options")
	screen_pause.visible = (screen_id == "paused")
	screen_downed.visible = (screen_id == "downed")
	screen_battle.visible = (screen_id in ["battle", "paused", "downed"])
	screen_ended.visible = (screen_id == "ended")


func go_back() -> void:
	if current_screen in ["controls", "options"]:
		show_screen(parent_screen)
	elif current_screen == "briefing":
		show_screen("camp")
	elif current_screen in ["armory", "camp"]:
		show_screen("main_menu")


func set_cursor_free_indicator(is_free: bool) -> void:
	_cursor_free_state = is_free
	if btn_cursor_mode:
		if is_free:
			btn_cursor_mode.text = "[Tab] Livre"
			_style_action_btn(btn_cursor_mode, Color(0.28, 0.20, 0.07, 0.92), COL_GOLD_BRIGHT, COL_GOLD_BRIGHT, 10)
		else:
			btn_cursor_mode.text = "[Tab] Mouse"
			_style_action_btn(btn_cursor_mode, Color(0.05, 0.055, 0.07, 0.56), Color(0.30, 0.32, 0.38, 0.45), COL_TEXT_DIM, 10)
	_refresh_key_hints()


func _refresh_key_hints() -> void:
	if not lbl_key_hints:
		return
	if _cursor_free_state:
		lbl_key_hints.text = "MOUSE LIVRE (Camera travada) · Aperte [Tab] ou [Alt] para voltar a camera"
		lbl_key_hints.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	else:
		var horse_txt := " · [H] Cavalo" if _has_horse_hint else ""
		lbl_key_hints.text = "[Q] Duelo · [E] Forte/Parry · [Dir] Bloq/Finta · [F] Quebra · [G] Foco · [Espaco] Esquiva%s" % horse_txt
		lbl_key_hints.add_theme_color_override("font_color", COL_TEXT_DIM)


func set_for_honor_screen_pos(screen_pos: Vector2, is_visible: bool) -> void:
	if not fh_guard_widget:
		return
	if not is_visible or not fh_guard_widget.duel_active:
		fh_guard_widget.visible = false
		return
	var vp := get_viewport().get_visible_rect().size
	var cx := clampf(screen_pos.x, 185.0, maxf(195.0, vp.x - 160.0))
	var cy := clampf(screen_pos.y, 130.0, maxf(140.0, vp.y - 145.0))
	fh_guard_widget.position = Vector2(cx - fh_guard_widget.size.x * 0.5, cy - fh_guard_widget.size.y * 0.45)
	fh_guard_widget.visible = true


func set_objectives(basic_txt: String, feat_txt: String) -> void:
	lbl_basic_obj.text = basic_txt
	lbl_feat_obj.text = feat_txt


func show_alert(msg: String, col: Color) -> void:
	lbl_alert.text = msg
	lbl_alert.add_theme_color_override("font_color", col)
	lbl_alert.visible = true
	alert_timer = 2.6


func set_boss(boss_name: String, hp: float, max_hp: float, posture: float, max_posture: float, staggered: bool, duel_on: bool, visible_flag: bool) -> void:
	boss_box.visible = visible_flag
	# Quando o General Final esta em campo, oculta faixas extras de objetivo para deixar a tela limpa!
	if basic_obj_panel:
		basic_obj_panel.visible = not visible_flag
	if feat_obj_panel:
		feat_obj_panel.visible = not visible_flag
	if conquest_panel:
		conquest_panel.visible = not visible_flag
	if visible_flag:
		var prefix := "DUELO · " if duel_on else ""
		var tag := "  [POSTURA QUEBRADA!]" if staggered else ""
		lbl_boss_name.text = "%s%s%s" % [prefix, boss_name.to_upper(), tag]
		bar_boss.max_value = maxf(1.0, max_hp)
		bar_boss.value = hp
		bar_boss_posture.max_value = maxf(1.0, max_posture)
		bar_boss_posture.value = max_posture if staggered else posture


func update_stats(d: Dictionary) -> void:
	var bid_now := str(d.get("battle_id", "1.1"))
	var b_meta := StoryData.get_battle(bid_now)
	if lbl_pause_sub:
		lbl_pause_sub.text = str(b_meta.get("title", "BATALHA " + bid_now)).to_upper()
	var is_vet: bool = (str(d.get("difficulty", "padrao")) == "veterano")
	var rank_s: String = str(d.get("rank_short", "SOLDADO RASO"))
	var fame_v: int = int(d.get("fame", 0))
	var mode_s := "VET" if is_vet else "PAD"
	lbl_rank.text = "%s · FAMA %d (%s)" % [rank_s, fame_v, mode_s] if fame_v > 0 else "%s (%s)" % [rank_s, mode_s]
	lbl_rank.add_theme_color_override("font_color", Color(1.0, 0.44, 0.30) if is_vet else COL_GOLD_BRIGHT)

	var pan: int = int(d["panicked_count"])
	lbl_squad_counts.text = "%d vs %d%s" % [
		int(d["allies_alive"]),
		int(d["enemies_alive"]),
		" · PANICO!" if pan > 0 else "",
	]

	var m_val := int(round(float(d["morale"])))
	lbl_morale_val.text = "MORAL %d%%" % m_val
	bar_morale.value = float(d["morale"])
	var mor_col := COL_CRIMSON if pan > 0 or m_val < 28 else (COL_GOLD if m_val < 75 else COL_EMERALD)
	if mor_col != _last_mor_col:
		_last_mor_col = mor_col
		bar_morale.add_theme_stylebox_override("fill", _fill(mor_col, 1))

	medic_tokens.set_charges(int(d["medic_charges"]), int(d["medic_max"]))

	var weather_short := "VENTO ->"
	if bid_now in ["1.2", "2.2"]:
		weather_short = "CHUVA"
	elif bid_now == "2.1":
		weather_short = "NEBLINA"
	elif bid_now == "2.3":
		weather_short = "BRISA DO RIO"
	elif bid_now == "3.1":
		weather_short = "TEMPESTADE"
	elif bid_now == "1.3":
		weather_short = "CUME VENTOSO"

	if bool(d["in_mud"]):
		lbl_terrain_pill.text = ("VARZEA/LAMA (-42%%) · %s" if bid_now == "2.3" else "NA LAMA (-38%%) · %s") % weather_short
		lbl_terrain_pill.add_theme_color_override("font_color", Color(1.0, 0.52, 0.24))
	elif bool(d.get("in_woods", false)):
		lbl_terrain_pill.text = "MATA FECHADA (-12%%) · %s" % weather_short
		lbl_terrain_pill.add_theme_color_override("font_color", Color(0.56, 0.90, 0.54))
	else:
		var ground_short := "TRILHA MOLHADA" if bid_now in ["1.2", "2.2"] else ("DESFILADEIRO" if bid_now == "2.1" else ("VAU DE PEDRA" if bid_now == "2.3" else ("LADEIRA" if bid_now == "1.3" else ("PLANICIE" if bid_now == "3.1" else "SOLO FIRME"))))
		lbl_terrain_pill.text = "%s · %s" % [ground_short, weather_short]
		lbl_terrain_pill.add_theme_color_override("font_color", Color(0.84, 0.82, 0.72))

	# Barra de Comando (Cabo -> General: Formacoes [Z/X/C] + Olhar [V] + Cavalo [H])
	var rank_order := int(d.get("rank_order", 1 if bool(d.get("is_cabo", false)) else 0))
	var has_cmd_bar := rank_order >= 1
	var has_horse_now := bool(d.get("has_horse", false))
	var is_mounted_now := bool(d.get("is_mounted", false))
	if _has_horse_hint != has_horse_now:
		_has_horse_hint = has_horse_now
		_refresh_key_hints()

	if cabo_cmd_panel:
		cabo_cmd_panel.visible = has_cmd_bar
		if has_cmd_bar:
			var sq_alive := int(d.get("cabo_squad_alive", 0))
			var f_mode := str(d.get("formation_mode", "wedge"))
			var ord_tag := " · AVANCANDO" if bool(d.get("squad_order_active", false)) else ""
			var spec_val := str(d.get("specialization", ""))
			var spec_tag := " · ESTRATEGISTA" if spec_val == "strategist" else (" · INSTINTIVO" if spec_val == "instinctive" else "")
			var cmd_title := "COMANDO DE CABO"
			if rank_order >= 4:
				cmd_title = "GRANDE GENERAL"
			elif rank_order == 3:
				cmd_title = "MESTRE DE CAMPO (1.000)"
			elif rank_order == 2:
				cmd_title = "COMPANHIA DE 100"
			lbl_cabo_squad_hdr.text = "%s · ALA (%d VIVOS)%s%s" % [cmd_title, sq_alive, spec_tag, ord_tag]

			if f_mode != _last_form_styled:
				_last_form_styled = f_mode
				_style_action_btn(btn_form_wedge, Color(0.32, 0.18, 0.06, 0.96) if f_mode == "wedge" else Color(0.08, 0.09, 0.12, 0.84), COL_GOLD_BRIGHT if f_mode == "wedge" else COL_IRON, COL_GOLD_BRIGHT if f_mode == "wedge" else COL_TEXT_DIM, 11)
				_style_action_btn(btn_form_wall, Color(0.08, 0.24, 0.34, 0.96) if f_mode == "shieldwall" else Color(0.08, 0.09, 0.12, 0.84), Color(0.45, 0.90, 1.0) if f_mode == "shieldwall" else COL_IRON, Color(0.75, 0.96, 1.0) if f_mode == "shieldwall" else COL_TEXT_DIM, 11)
				_style_action_btn(btn_form_pincer, Color(0.10, 0.28, 0.14, 0.96) if f_mode == "pincer" else Color(0.08, 0.09, 0.12, 0.84), COL_EMERALD if f_mode == "pincer" else COL_IRON, Color(0.78, 1.0, 0.82) if f_mode == "pincer" else COL_TEXT_DIM, 11)

			var eye_on := bool(d.get("tactical_eye_active", false))
			var eye_chg := int(d.get("tactical_eye_charges", 0))
			btn_tactical_eye.text = "[V] SAIR (%.1fs)" % float(d.get("tactical_eye_timer", 0.0)) if eye_on else "[V] Olhar (%d)" % eye_chg
			var eye_key := "on" if eye_on else ("ready" if eye_chg > 0 else "empty")
			if eye_key != _last_eye_styled:
				_last_eye_styled = eye_key
				_style_action_btn(
					btn_tactical_eye,
					Color(0.34, 0.26, 0.08, 0.98) if eye_on else (Color(0.14, 0.18, 0.28, 0.92) if eye_chg > 0 else Color(0.08, 0.08, 0.10, 0.72)),
					COL_GOLD_BRIGHT if (eye_on or eye_chg > 0) else COL_IRON,
					COL_GOLD_BRIGHT if (eye_on or eye_chg > 0) else COL_TEXT_DIM,
					11
				)

			if btn_horse_mount:
				btn_horse_mount.visible = has_horse_now
				if has_horse_now:
					btn_horse_mount.text = "[H] Montado" if is_mounted_now else "[H] Cavalo"
					var horse_key := "mounted" if is_mounted_now else "foot"
					if horse_key != _last_horse_styled:
						_last_horse_styled = horse_key
						_style_action_btn(
							btn_horse_mount,
							Color(0.38, 0.26, 0.06, 0.98) if is_mounted_now else Color(0.12, 0.11, 0.09, 0.90),
							COL_GOLD_BRIGHT if is_mounted_now else COL_GOLD_DIM,
							COL_GOLD_BRIGHT if is_mounted_now else COL_TEXT,
							11
						)

	if tactical_eye_overlay:
		var eye_active := bool(d.get("tactical_eye_active", false))
		tactical_eye_overlay.visible = eye_active
		if eye_active:
			var eye_title := "LEITURA DE BRECHA (+28% CRITICO)" if str(d.get("specialization", "")) == "strategist" else "OLHAR DE GENERAL"
			lbl_tactical_eye_banner.text = "%s (%.1fs · CAMERA LENTA)  ·  [Clique no Chao] Enviar Ala  ·  [Z/X/C] Formacao  ·  [V] Voltar" % [eye_title, float(d.get("tactical_eye_timer", 0.0))]

	# Vida
	var hp_cur := float(d["hero_hp"])
	var hp_max := float(d["hero_max_hp"])
	var w_lvl := int(d["wounded_level"])
	lbl_hp_num.text = "VIDA  %d / %d" % [int(ceil(hp_cur)), int(hp_max)]
	bar_hp.max_value = hp_max
	bar_hp.value = hp_cur
	var hp_ratio := hp_cur / maxf(1.0, hp_max)
	low_hp_pulse = hp_ratio < 0.30 and hp_cur > 0.0
	var hp_col := COL_EMERALD if hp_ratio > 0.55 else (COL_GOLD if hp_ratio > 0.28 else COL_CRIMSON)
	if hp_col != _last_hp_col:
		_last_hp_col = hp_col
		bar_hp.add_theme_stylebox_override("fill", _fill(hp_col, 1))

	var flags: Array[String] = []
	if w_lvl > 0:
		flags.append("FERIDO -%d%%" % (w_lvl * 20))
	if is_mounted_now:
		flags.append("MONTADO")
	if bool(d.get("warcry_active", false)):
		flags.append("AURA DE VIRADA!")
	if bool(d.get("maneuver_active", false)):
		flags.append("MANOBRA!")
	if bool(d["is_blocking"]):
		flags.append("GUARDA")
	if bool(d["bastion_active"]):
		flags.append("BASTILHA")
	if bool(d["brace_active"]):
		flags.append("LANCA FINCADA")
	if bool(d["hyper_armor"]):
		flags.append("HIPER-ARMADURA")
	lbl_hp_flags.text = " · ".join(flags)

	# Folego (Stamina) + Estado de Combate (Riposte / Carregando Forte / Guarda Quebrada)
	var st_cur := float(d["hero_stamina"])
	var st_max := float(d["hero_max_stamina"])
	lbl_stam_num.text = "FOLEGO  %d / %d" % [int(round(st_cur)), int(st_max)]
	bar_stamina.max_value = st_max
	bar_stamina.value = st_cur
	var st_col := COL_CRIMSON if bool(d["guard_broken"]) else (COL_GOLD if st_cur < 28.0 else COL_STAMINA)
	if st_col != _last_stam_col:
		_last_stam_col = st_col
		bar_stamina.add_theme_stylebox_override("fill", _fill(st_col, 1))

	var h_charge := float(d["heavy_charge"])
	if bool(d["riposte_ready"]):
		lbl_combat_state.text = "CONTRA-ATAQUE! [CLIQUE]"
		lbl_combat_state.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	elif bool(d["guard_broken"]):
		lbl_combat_state.text = "GUARDA QUEBRADA!"
		lbl_combat_state.add_theme_color_override("font_color", COL_CRIMSON)
	elif h_charge > 0.05:
		lbl_combat_state.text = "FORTE CARREGADO %d%%" % int(round(h_charge * 100.0))
		lbl_combat_state.add_theme_color_override("font_color", Color(1.0, 0.64, 0.22))
	else:
		lbl_combat_state.text = ""

	# Impeto + Marcadores das 3 Skills
	var imp := float(d["impetus"])
	lbl_impetus_num.text = "IMPETO  %d / 100" % int(floor(imp))
	var skills_info: Array = d["skills_info"]
	var t0 := float(skills_info[0]["cost"]) if skills_info.size() >= 1 else 35.0
	var t1 := float(skills_info[1]["cost"]) if skills_info.size() >= 2 else 45.0
	var t2 := float(skills_info[2]["cost"]) if skills_info.size() >= 3 else 65.0
	bar_impetus.set_values(imp, 100.0, t0, t1, t2)

	# Trava de Mira + Triangulo For Honor (3 Direcoes: Esquerda / Cima / Direita)
	if bool(d["lock_active"]):
		lock_pill.visible = true
		var l_pos_pct := int(round((float(d["lock_posture"]) / maxf(1.0, float(d["lock_max_posture"]))) * 100.0))
		var st_lbl := "CIMA" if str(d.get("fh_hero_stance", "top")) == "top" else ("ESQ" if str(d.get("fh_hero_stance", "top")) == "left" else "DIR")
		lbl_lock_pill.text = "DUELO [Q] · GUARDA: %s · %s (Vida %d/%d · Postura %d%%)" % [
			st_lbl,
			str(d["lock_name"]),
			int(ceil(float(d["lock_hp"]))),
			int(float(d["lock_max_hp"])),
			l_pos_pct,
		]
	else:
		lock_pill.visible = false

	if fh_guard_widget:
		fh_guard_widget.update_state(d)
	if squad_side_panel:
		squad_side_panel.update_squad(d)

	# Atualiza Barra de Conquista Territorial (Setores, Capitaes, Fase) + Contador K.O./Combo
	var b_cap := int(d.get("bases_captured", 0))
	var b_tot := int(d.get("bases_total", 0))
	var c_def := int(d.get("captains_defeated", 0))
	var c_tot := int(d.get("captains_total", 0))
	var c_phase := int(d.get("conquest_phase", 1))
	var e_res := int(d.get("enemy_reserves", int(d.get("enemies_alive", 0))))
	var gen_open := bool(d.get("final_general_unlocked", false))
	var gen_lbl := str(d.get("final_general_label", "GENERAL"))
	if conquest_panel and b_tot > 0:
		var phase_txt := ("FASE FINAL · %s EM CAMPO!" % gen_lbl.to_upper()) if gen_open else ("FASE %d · SETORES %d/%d · CAPITAES %d/%d · TROPAS ~%d" % [c_phase, b_cap, b_tot, c_def, c_tot, e_res])
		lbl_conquest_status.text = phase_txt
		lbl_conquest_status.add_theme_color_override("font_color", Color(1.0, 0.56, 0.24) if gen_open else COL_GOLD_BRIGHT)
		var dom_pct := clampf((float(b_cap + 1) / float(b_tot + 2)) * 100.0, 8.0, 96.0)
		bar_conquest.value = 100.0 if gen_open else dom_pct

	var ko_now := int(d.get("kills", 0))
	var cmb_now := int(d.get("combo_hits", 0))
	if lbl_ko_count:
		lbl_ko_count.text = "K.O.  %d" % ko_now
	if lbl_combo_count:
		lbl_combo_count.visible = cmb_now >= 2
		if cmb_now >= 2:
			lbl_combo_count.text = "COMBO  x%d!" % cmb_now
			var cmb_col := Color(1.0, 0.34, 0.16) if cmb_now >= 25 else (Color(1.0, 0.72, 0.22) if cmb_now >= 10 else Color(0.96, 0.88, 0.44))
			lbl_combo_count.add_theme_color_override("font_color", cmb_col)

	# Arma + 3 Botoes de Skills
	lbl_weapon_hud.text = "%s (NV.%d)  ·  PASSIVA: %s" % [
		str(d["weapon_name"]).to_upper(),
		int(d["mastery_lvl"]),
		str(d["passive_name"]).to_upper(),
	]

	for i in range(mini(3, skills_info.size())):
		var sk: Dictionary = skills_info[i]
		var btn := skill_btns[i]
		var cd := float(sk["cd"])
		var cost := int(sk["cost"])
		var sname := str(sk["short"])
		if cd > 0.05:
			btn.text = "[%d] %s\nRecarga %.1fs" % [i + 1, sname, cd]
			btn.modulate = Color(0.60, 0.60, 0.65)
		elif imp < float(cost):
			btn.text = "[%d] %s\n%d / %d Imp" % [i + 1, sname, int(floor(imp)), cost]
			btn.modulate = Color(0.75, 0.72, 0.66)
		else:
			btn.text = "[%d] %s\nPRONTA (%d Imp)" % [i + 1, sname, cost]
			btn.modulate = Color(1.0, 0.94, 0.54)

	if pan > 0:
		btn_rally.text = "[R] REAGRUPAR\n(%d em panico)" % pan
		btn_rally.modulate = Color(0.54, 0.98, 1.0)
	else:
		btn_rally.text = "[R] Chamar\nPelotao"
		btn_rally.modulate = Color(0.84, 0.90, 0.96)

	minimap.update_radar(d)


func show_end_summary(result_type: String, s: Dictionary) -> void:
	show_screen("ended")
	var bid := str(s.get("battle_id", "1.1"))
	var b_info := StoryData.get_battle(bid)
	var b_title := str(b_info.get("title", "Batalha " + bid))
	var b_short := str(b_info.get("short_title", bid)).to_upper()
	if lbl_end_sub:
		lbl_end_sub.text = "COROA DO PLANALTO · %s" % b_title.to_upper()

	var rank_title := str(s.get("rank_title", "SOLDADO RASO")).to_upper()
	var promoted_now := bool(s.get("promoted_now", false))
	var camp_completed := bool(s.get("campaign_completed", false))
	var cp_avail := int(s.get("command_points_available", 0))
	var as_cabo := bool(s.get("played_as_cabo", false))
	var fame_gain := int(s.get("fama_ganha", 0))

	if camp_completed and bid == "3.1" and result_type != "defeat":
		var ep := StoryData.get_act_chronicle("epilogue")
		lbl_end_title.text = "COROA DO PLANALTO UNIFICADA!"
		lbl_end_title.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
		lbl_end_badge.text = "EPILOGO DA CAMPANHA · %s (+%d Fama)\n%s" % [
			str(ep.get("subtitle", "A Coroa de Ferro caiu · Gaviao-Real vitorioso")),
			fame_gain,
			str(ep.get("body", "")),
		]
		lbl_end_badge.add_theme_color_override("font_color", Color(0.98, 0.90, 0.56))
	elif result_type == "promoted" and promoted_now:
		lbl_end_title.text = "PROMOVIDO A %s!" % rank_title
		lbl_end_title.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
		lbl_end_badge.text = "FEITO EXTRAORDINARIO EM %s · +%d Fama · Nova Patente conquistada (%s)!" % [
			b_short,
			fame_gain,
			rank_title,
		]
		lbl_end_badge.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	elif result_type in ["cabo_distinction", "distinction"] or (result_type == "promoted" and not promoted_now):
		lbl_end_title.text = "DISTINCAO DE COMANDO · %s!" % rank_title
		lbl_end_title.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
		lbl_end_badge.text = "VITORIA EXTRAORDINARIA EM %s · Chefe %s derrotado (+%d Fama)!" % [
			b_short,
			str(b_info.get("boss_name", "Rival")),
			fame_gain,
		]
		lbl_end_badge.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	elif result_type == "basic_victory":
		lbl_end_title.text = "VITORIA BASICA · %s" % b_short
		lbl_end_title.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
		lbl_end_badge.text = "Objetivo basico cumprido (+%d Fama), mas segue como %s — realize o Feito Extraordinario para subir de patente!" % [
			fame_gain,
			rank_title,
		]
		lbl_end_badge.add_theme_color_override("font_color", COL_GOLD)
	else:
		lbl_end_title.text = "DERROTA · %s" % b_short
		lbl_end_title.add_theme_color_override("font_color", COL_CRIMSON)
		lbl_end_badge.text = "As cargas do Medico acabaram e a linha nao resistiu em %s" % b_short
		lbl_end_badge.add_theme_color_override("font_color", Color(0.95, 0.62, 0.58))

	var bento_txt := "Vivo ao seu lado" if bool(s.get("bento_alive", true)) else "Ferido em combate"
	var sgt_txt := "Salvo em combate" if bool(s.get("sergeant_alive", false)) else "Caiu em combate"
	var diff_lbl := "VETERANO (+25% Fama)" if str(s.get("difficulty", "padrao")) == "veterano" else "PADRAO"

	var wagons_tot := int(s.get("wagons_total", 2 if bid in ["1.2", "2.3"] else (3 if bid == "2.2" else 0)))
	var extra_obj_line := ""
	if wagons_tot > 0:
		var obj_noun := "Postos destruidos" if bid == "2.2" else ("Barcacas incendiadas" if bid == "2.3" else "Carrocas incendiadas")
		extra_obj_line = "%s: %d / %d" % [obj_noun, int(s.get("wagons_burned", 0)), wagons_tot]
	elif bid == "1.3":
		extra_obj_line = "Estandarte do Topo: %s" % ("CONQUISTADO" if bool(s.get("hill_flag_captured", false)) else "Em disputa")
	elif bid == "1.1":
		extra_obj_line = "Sargento Teodoro: %s" % sgt_txt
	else:
		extra_obj_line = "Chefe Rival: %s" % str(b_info.get("boss_name", "Comandante"))

	var sq_line := "Ala sob comando viva: %d" % int(s.get("cabo_squad_alive", 0)) if as_cabo else "Sobreviventes: %d · Reagrupou [R]: %s" % [int(s.get("survivors", 0)), "Sim" if bool(s.get("rallied", false)) else "Nao"]
	var cp_line := "\nPONTOS DE COMANDO LIVRES: %d (gaste na aba COMANDO!)" % cp_avail if cp_avail > 0 else ""

	var dur_s := int(s.get("time", 0))
	var dur_fmt := "%02d:%02d" % [int(dur_s / 60), dur_s % 60]
	lbl_end_col_left.text = "ARMA & MAESTRIA\n%s\nMaestria Nv.%d (%d XP)\n\nCOMBATE MUSOU & TECNICO\nK.O.s Totais: %d · Maior Combo: x%d · Execucoes: %d\nSetores: %d/%d · Capitaes Abatidos: %d/%d\nParries: %d · Contra-ataques: %d · Skills: %d" % [
		str(s.get("weapon_name", "Espada e Escudo")),
		int(s.get("weapon_mastery_lvl", 1)),
		int(s.get("weapon_mastery_xp", 0)),
		int(s.get("kills", 0)),
		int(s.get("max_combo", 0)),
		int(s.get("executions", 0)),
		int(s.get("bases_captured", 0)),
		int(s.get("bases_total", 0)),
		int(s.get("captains_defeated", 0)),
		int(s.get("captains_total", 0)),
		int(s.get("parries", 0)),
		int(s.get("ripostes", 0)),
		int(s.get("skills", 0)),
	]
	lbl_end_col_right.text = "PELOTAO & OBJETIVOS (BATALHA %s)\n%s\nOficial Bento: %s\n%s\n\nPROGRESSO SALVO (%s)\nRecuos Feridos: %d / %d · Duracao: %s\nFama ganha: +%d (Total: %d · %s)%s" % [
		bid,
		extra_obj_line,
		bento_txt,
		sq_line,
		diff_lbl,
		int(s.get("medic_used", 0)),
		int(s.get("medic_max", 3)),
		dur_fmt,
		fame_gain,
		int(s.get("fama_total", fame_gain)),
		rank_title,
		cp_line,
	]


# ============================================================================
# COMPONENTES VETORIAIS CUSTOMIZADOS
# ============================================================================

class GaviaoCrest extends Control:
	func _draw() -> void:
		var w := size.x
		var h := size.y
		var pts := PackedVector2Array([
			Vector2(w * 0.08, h * 0.14),
			Vector2(w * 0.92, h * 0.14),
			Vector2(w * 0.90, h * 0.58),
			Vector2(w * 0.50, h * 0.96),
			Vector2(w * 0.10, h * 0.58),
		])
		draw_colored_polygon(pts, Color(0.11, 0.30, 0.64, 0.96))
		var outline := pts.duplicate()
		outline.append(pts[0])
		draw_polyline(outline, Color(0.92, 0.76, 0.34, 1.0), 2.5, true)

		var crown := PackedVector2Array([
			Vector2(w * 0.24, h * 0.13),
			Vector2(w * 0.28, h * 0.02),
			Vector2(w * 0.40, h * 0.09),
			Vector2(w * 0.50, h * 0.01),
			Vector2(w * 0.60, h * 0.09),
			Vector2(w * 0.72, h * 0.02),
			Vector2(w * 0.76, h * 0.13),
		])
		draw_colored_polygon(crown, Color(0.96, 0.80, 0.34, 1.0))

		var wing_l := PackedVector2Array([
			Vector2(w * 0.48, h * 0.46),
			Vector2(w * 0.18, h * 0.30),
			Vector2(w * 0.22, h * 0.48),
			Vector2(w * 0.46, h * 0.58),
		])
		var wing_r := PackedVector2Array([
			Vector2(w * 0.52, h * 0.46),
			Vector2(w * 0.82, h * 0.30),
			Vector2(w * 0.78, h * 0.48),
			Vector2(w * 0.54, h * 0.58),
		])
		var body := PackedVector2Array([
			Vector2(w * 0.50, h * 0.28),
			Vector2(w * 0.57, h * 0.48),
			Vector2(w * 0.50, h * 0.78),
			Vector2(w * 0.43, h * 0.48),
		])
		var gold := Color(0.96, 0.82, 0.38, 1.0)
		draw_colored_polygon(wing_l, gold)
		draw_colored_polygon(wing_r, gold)
		draw_colored_polygon(body, gold)


class MedicTokensBar extends Control:
	var cur := 2
	var mx := 2

	func set_charges(c: int, m: int) -> void:
		if cur != c or mx != m:
			cur = c
			mx = m
			queue_redraw()

	func _draw() -> void:
		for i in range(mx):
			var cx := 10.0 + float(i) * 24.0
			var cy := size.y * 0.5
			var active := i < cur
			var bg := Color(0.12, 0.34, 0.22, 0.95) if active else Color(0.14, 0.14, 0.17, 0.85)
			var brd := Color(0.38, 0.92, 0.58, 1.0) if active else Color(0.36, 0.36, 0.40, 0.75)
			draw_circle(Vector2(cx, cy), 8.0, bg)
			draw_arc(Vector2(cx, cy), 8.0, 0.0, TAU, 18, brd, 1.6, true)
			var cross := Color(0.88, 1.0, 0.92, 1.0) if active else Color(0.42, 0.42, 0.46, 0.75)
			draw_rect(Rect2(Vector2(cx - 4.5, cy - 1.5), Vector2(9.0, 3.0)), cross)
			draw_rect(Rect2(Vector2(cx - 1.5, cy - 4.5), Vector2(3.0, 9.0)), cross)


class ImpetusBarCustom extends Control:
	var val := 25.0
	var max_v := 100.0
	var t0 := 35.0
	var t1 := 45.0
	var t2 := 65.0

	func set_values(v: float, m: float, p_t0: float, p_t1: float, p_t2: float) -> void:
		val = v
		max_v = maxf(1.0, m)
		t0 = p_t0
		t1 = p_t1
		t2 = p_t2
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.14, 0.12, 0.10, 0.95))
		var ratio := clampf(val / max_v, 0.0, 1.0)
		var fill_col := Color(1.0, 0.82, 0.28, 1.0) if val >= t0 else Color(0.86, 0.52, 0.16, 0.95)
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * ratio, size.y)), fill_col)
		for thr in [t0, t1, t2]:
			var tx := size.x * clampf(thr / max_v, 0.0, 1.0)
			draw_line(Vector2(tx, 0.0), Vector2(tx, size.y), Color(1.0, 0.98, 0.92, 0.90), 1.6)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.42, 0.36, 0.24, 0.75), false, 1.0)


class CompassMinimap extends Control:
	var data: Dictionary = {}

	func update_radar(d: Dictionary) -> void:
		data = d
		queue_redraw()

	func _to_map(pos: Vector3) -> Vector2:
		var nx := (pos.x / VauTerrain.MAP_HALF_SIZE) * 0.46 + 0.5
		var nz := (pos.z / VauTerrain.MAP_HALF_SIZE) * 0.46 + 0.5
		return Vector2(clampf(nx, 0.08, 0.92) * size.x, clampf(nz, 0.08, 0.92) * size.y)

	func _draw() -> void:
		var bid := str(data.get("battle_id", "1.1"))
		match bid:
			"1.2":
				# Mapa 1.2: Mata fechada escura dos lados + trilha de barro sinuosa no centro
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.12, 0.07, 0.94))
				draw_rect(Rect2(Vector2(size.x * 0.38, 4.0), Vector2(size.x * 0.24, size.y - 8.0)), Color(0.28, 0.20, 0.14, 0.88))
			"1.3":
				# Mapa 1.3: Colina Vermelha com curvas de nivel subindo ao norte
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.16, 0.09, 0.07, 0.94))
				draw_arc(Vector2(size.x * 0.5, size.y * 0.16), size.x * 0.56, 0.25, PI - 0.25, 24, Color(0.42, 0.20, 0.14, 0.80), 2.0, true)
				draw_arc(Vector2(size.x * 0.5, size.y * 0.16), size.x * 0.38, 0.20, PI - 0.20, 22, Color(0.56, 0.24, 0.15, 0.85), 2.0, true)
				draw_arc(Vector2(size.x * 0.5, size.y * 0.16), size.x * 0.20, 0.0, TAU, 20, Color(0.74, 0.32, 0.18, 0.90), 2.0, true)
			"2.1":
				# Mapa 2.1: Desfiladeiro estreito de pedra cinza + portao norte
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.14, 0.15, 0.17, 0.95))
				draw_rect(Rect2(Vector2(3.0, 3.0), Vector2(size.x * 0.27, size.y - 6.0)), Color(0.26, 0.28, 0.31, 0.95))
				draw_rect(Rect2(Vector2(size.x * 0.73, 3.0), Vector2(size.x * 0.24, size.y - 6.0)), Color(0.26, 0.28, 0.31, 0.95))
				draw_rect(Rect2(Vector2(size.x * 0.27, size.y * 0.15), Vector2(size.x * 0.46, 7.0)), Color(0.54, 0.56, 0.60, 0.95))
			"2.2":
				# Mapa 2.2: Selva escura + 3 aneis de clareiras de emboscada
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.11, 0.06, 0.95))
				draw_rect(Rect2(Vector2(size.x * 0.44, 6.0), Vector2(size.x * 0.12, size.y - 12.0)), Color(0.18, 0.15, 0.11, 0.72))
				for cpos in [Vector2(size.x * 0.24, size.y * 0.42), Vector2(size.x * 0.76, size.y * 0.38), Vector2(size.x * 0.50, size.y * 0.22)]:
					draw_circle(cpos, 13.0, Color(0.11, 0.20, 0.12, 0.80))
					draw_arc(cpos, 13.0, 0.0, TAU, 18, Color(0.32, 0.66, 0.38, 0.78), 1.4, true)
			"2.3":
				# Mapa 2.3: Rio Dourado largo turquesa + 2 vaus de pedra clara (Oeste e Leste)
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.12, 0.10, 0.94))
				draw_rect(Rect2(Vector2(3.0, size.y * 0.40), Vector2(size.x - 6.0, size.y * 0.20)), Color(0.12, 0.48, 0.54, 0.86))
				draw_rect(Rect2(Vector2(size.x * 0.28, size.y * 0.38), Vector2(size.x * 0.11, size.y * 0.24)), Color(0.74, 0.68, 0.52, 0.92))
				draw_rect(Rect2(Vector2(size.x * 0.61, size.y * 0.38), Vector2(size.x * 0.11, size.y * 0.24)), Color(0.74, 0.68, 0.52, 0.92))
			"3.1":
				# Mapa 3.1: Planicie costeira + muralha de pedra norte e torres roxo-imperiais
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.13, 0.12, 0.94))
				draw_rect(Rect2(Vector2(8.0, size.y * 0.14), Vector2(size.x - 16.0, 10.0)), Color(0.50, 0.50, 0.54, 0.95))
				for tx in [size.x * 0.16, size.x * 0.38, size.x * 0.62, size.x * 0.84]:
					draw_rect(Rect2(Vector2(tx - 6.0, size.y * 0.10), Vector2(12.0, 16.0)), Color(0.54, 0.24, 0.72, 0.96))
					draw_rect(Rect2(Vector2(tx - 6.0, size.y * 0.10), Vector2(12.0, 16.0)), Color(0.92, 0.84, 0.98, 0.80), false, 1.0)
			_:
				# Mapa 1.1: Vau Seco (rio raso + 2 vaus de pedra)
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.075, 0.07, 0.92))
				draw_rect(Rect2(Vector2(4.0, size.y * 0.43), Vector2(size.x - 8.0, size.y * 0.14)), Color(0.17, 0.24, 0.27, 0.82))
				draw_rect(Rect2(Vector2(size.x * 0.44, size.y * 0.42), Vector2(size.x * 0.12, size.y * 0.16)), Color(0.62, 0.56, 0.44, 0.88))
				draw_rect(Rect2(Vector2(size.x * 0.26, size.y * 0.42), Vector2(size.x * 0.09, size.y * 0.16)), Color(0.62, 0.56, 0.44, 0.76))

		var wy := 11.0
		draw_line(Vector2(size.x - 36.0, wy), Vector2(size.x - 14.0, wy), Color(0.92, 0.78, 0.42, 0.75), 1.5)
		draw_line(Vector2(size.x - 19.0, wy - 3.5), Vector2(size.x - 14.0, wy), Color(0.92, 0.78, 0.42, 0.75), 1.5)
		draw_line(Vector2(size.x - 19.0, wy + 3.5), Vector2(size.x - 14.0, wy), Color(0.92, 0.78, 0.42, 0.75), 1.5)

		var f := ThemeDB.fallback_font
		if f:
			draw_string(f, Vector2(size.x * 0.5 - 4.0, 12.0), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color(0.90, 0.76, 0.40, 0.85))
			draw_string(f, Vector2(size.x * 0.5 - 3.0, size.y - 4.0), "S", HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color(0.65, 0.62, 0.56, 0.70))

		if not data.is_empty():
			var pulse_on := int(Time.get_ticks_msec() / 260) % 2 == 0

			# Bases / Setores Conquistaveis estilo Dynasty Warriors (quadrados fortificados!)
			for cb in data.get("conquest_bases", []):
				var bp2 := _to_map(cb.get("pos", Vector3.ZERO))
				var is_ally_b := str(cb.get("owner", "enemy")) == "ally"
				var under_atk := float(cb.get("under_attack_timer", 0.0)) > 0.0
				var cap_alive := bool(cb.get("captain_spawned", false)) and not bool(cb.get("captain_defeated", false))
				var bcol := Color(0.22, 0.58, 0.96, 0.92) if is_ally_b else Color(0.86, 0.22, 0.18, 0.92)
				var b_brd := Color(0.75, 0.92, 1.0, 0.95) if is_ally_b else Color(1.0, 0.72, 0.34, 0.95)
				if under_atk and pulse_on:
					b_brd = Color(1.0, 0.88, 0.20, 1.0)
				elif cap_alive and pulse_on:
					b_brd = Color(1.0, 0.94, 0.38, 1.0)
				draw_rect(Rect2(bp2 - Vector2(5.5, 5.5), Vector2(11.0, 11.0)), bcol)
				draw_rect(Rect2(bp2 - Vector2(5.5, 5.5), Vector2(11.0, 11.0)), b_brd, false, 1.6)

			# QG do General no Norte (roxo selado -> dourado/carmesim quando liberado!)
			var hq_d: Dictionary = data.get("hq_base", {})
			if not hq_d.is_empty():
				var hqp := _to_map(hq_d.get("pos", Vector3.ZERO))
				var hq_open := bool(hq_d.get("unlocked", false))
				var hq_fill := Color(0.94, 0.20, 0.16, 0.96) if hq_open else Color(0.42, 0.20, 0.54, 0.90)
				var hq_brd := Color(1.0, 0.90, 0.32, 1.0) if (hq_open and pulse_on) else Color(0.88, 0.72, 0.98, 0.90)
				draw_rect(Rect2(hqp - Vector2(6.5, 6.5), Vector2(13.0, 13.0)), hq_fill)
				draw_rect(Rect2(hqp - Vector2(6.5, 6.5), Vector2(13.0, 13.0)), hq_brd, false, 2.0)

			var mp := _to_map(data.get("medic_pos", Vector3(-11, 0, 22)))
			draw_circle(mp, 4.0, Color(0.28, 0.88, 0.52))

			# Estandarte do Topo da Colina (1.3): losango brilhante
			var hfp: Variant = data.get("hill_flag_pos", Vector3.INF)
			if hfp is Vector3 and (hfp as Vector3).is_finite():
				var fp := _to_map(hfp as Vector3)
				var captured := bool(data.get("hill_flag_captured", false))
				var fcol := Color(0.28, 0.72, 1.0) if captured else Color(1.0, 0.34, 0.20)
				var diamond := PackedVector2Array([
					fp + Vector2(0.0, -6.5),
					fp + Vector2(6.5, 0.0),
					fp + Vector2(0.0, 6.5),
					fp + Vector2(-6.5, 0.0),
				])
				draw_colored_polygon(diamond, fcol)
				var d_out := diamond.duplicate()
				d_out.append(diamond[0])
				draw_polyline(d_out, Color(1.0, 0.90, 0.42, 1.0), 1.6, true)

			# Carrocas de Flechas / Postos de Emboscada no radar
			for w in data.get("wagons_list", []):
				if not bool(w.get("burned", false)):
					var wp := _to_map(w.get("pos", Vector3.ZERO))
					draw_rect(Rect2(wp - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color(1.0, 0.72, 0.16))

			for a in data.get("allies_list", []):
				if is_instance_valid(a) and a.alive:
					var a_pan: bool = bool(a.panicked)
					var a_role: String = str(a.role)
					var is_sq: bool = bool(a.in_cabo_squad)
					var c: Color = Color(1.0, 0.42, 0.18) if a_pan else (Color(0.98, 0.86, 0.34) if is_sq else Color(0.30, 0.70, 1.0))
					draw_circle(_to_map(a.global_position), 3.3 if (a_role in ["sergeant", "bento"] or is_sq) else 2.3, c)

			var eye_on := bool(data.get("tactical_eye_active", false))
			for e in data.get("enemies_list", []):
				if is_instance_valid(e) and e.alive:
					if bool(e.hidden_in_woods) and not eye_on:
						continue
					var erole := str(e.role)
					var is_boss: bool = erole in ["alferes", "captain_strategist", "captain_duarte", "marechal_severino", "dona_catarina", "baltazar_aguas", "dom_henrique"]
					var is_cap: bool = (erole == "sector_captain") or bool(e.is_sector_captain)
					var ep := _to_map(e.global_position)
					if is_cap:
						var dm := PackedVector2Array([
							ep + Vector2(0.0, -4.6),
							ep + Vector2(4.6, 0.0),
							ep + Vector2(0.0, 4.6),
							ep + Vector2(-4.6, 0.0),
						])
						draw_colored_polygon(dm, Color(1.0, 0.72, 0.18, 1.0))
					else:
						var ec: Color = Color(1.0, 0.74, 0.20) if is_boss else (Color(1.0, 0.58, 0.12) if bool(e.hidden_in_woods) else Color(0.94, 0.24, 0.18))
						draw_circle(ep, 4.8 if is_boss else 2.2, ec)

			# Marcador destacado de Chefe Ativo (anel dourado + centro carmesim)
			var abp: Variant = data.get("active_boss_pos", Vector3.INF)
			if abp is Vector3 and (abp as Vector3).is_finite():
				var bp := _to_map(abp as Vector3)
				draw_circle(bp, 5.8, Color(1.0, 0.84, 0.26, 0.96))
				draw_circle(bp, 3.6, Color(0.92, 0.14, 0.14, 1.0))

			var hp: Vector3 = data.get("hero_pos", Vector3.ZERO)
			draw_circle(_to_map(hp), 4.2, Color(1.0, 0.94, 0.40))

		draw_rect(Rect2(Vector2.ZERO, size), Color(0.76, 0.62, 0.30, 0.92), false, 2.0)
		draw_rect(Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)), Color(0.38, 0.32, 0.20, 0.65), false, 1.0)


class ForHonorGuardWidget extends Control:
	var duel_active := false
	var hero_stance := "top"
	var enemy_guard := "top"
	var enemy_attacking := false
	var enemy_attack_dir := "top"
	var enemy_progress := 0.0
	var enemy_parry_flash := false
	var enemy_unblockable := false
	var enemy_gb := false
	var can_feint := false
	var feedback_txt := ""

	func update_state(d: Dictionary) -> void:
		duel_active = bool(d.get("fh_active", false))
		hero_stance = str(d.get("fh_hero_stance", "top"))
		enemy_guard = str(d.get("fh_enemy_guard", "top"))
		enemy_attacking = bool(d.get("fh_enemy_attacking", false))
		enemy_attack_dir = str(d.get("fh_enemy_attack_dir", "top"))
		enemy_progress = float(d.get("fh_enemy_progress", 0.0))
		enemy_parry_flash = bool(d.get("fh_enemy_parry_flash", false))
		enemy_unblockable = bool(d.get("fh_enemy_unblockable", false))
		enemy_gb = bool(d.get("fh_enemy_gb", false))
		can_feint = bool(d.get("fh_can_feint", false))
		feedback_txt = str(d.get("fh_feedback", ""))
		if not duel_active:
			visible = false
		queue_redraw()

	func _draw() -> void:
		if not duel_active:
			return
		# Indicador compacto e translucido (estilo For Honor), sem poluir a silhueta do inimigo
		var c := Vector2(size.x * 0.5, size.y * 0.44)
		var r_in := 8.5
		var r_mid := 22.0
		var r_out := 29.0

		var wedges := {
			"top": {"a0": -PI * 0.80, "a1": -PI * 0.20},
			"left": {"a0": PI * 0.60, "a1": PI * 1.12},
			"right": {"a0": -PI * 0.12, "a1": PI * 0.40},
		}

		for dir_key in ["top", "left", "right"]:
			var w: Dictionary = wedges[dir_key]
			var a0: float = float(w["a0"])
			var a1: float = float(w["a1"])
			var is_hero: bool = (hero_stance == dir_key)
			var is_e_guard: bool = (enemy_guard == dir_key)
			var is_e_atk: bool = enemy_attacking and (not enemy_gb) and (enemy_attack_dir == dir_key)

			# Base bem discreta; lado ativo do jogador acende em branco nitido
			var base_col := Color(0.05, 0.06, 0.08, 0.40)
			if is_hero:
				base_col = Color(0.95, 0.96, 0.98, 0.86)
			_draw_sector(c, r_in, r_mid, a0, a1, base_col)

			# Borda externa fina indicando lado da guarda passiva inimiga
			if is_e_guard and not is_e_atk:
				_draw_sector(c, r_mid + 2.0, r_mid + 5.5, a0 + 0.10, a1 - 0.10, Color(0.70, 0.74, 0.82, 0.62))

			# Setor fino de ataque inimigo vindo desta direcao (vermelho / laranja / clarao branco de Parry)
			if is_e_atk:
				var atk_r := lerpf(r_mid, r_in + 1.5, clampf(enemy_progress, 0.0, 1.0))
				var atk_col := Color(1.0, 0.48, 0.08, 0.94) if enemy_unblockable else Color(0.96, 0.15, 0.12, 0.92)
				if enemy_parry_flash:
					atk_col = Color(1.0, 0.99, 0.88, 1.0)
				_draw_sector(c, atk_r, r_out, a0, a1, atk_col)
				if enemy_parry_flash:
					_draw_sector(c, r_out + 1.5, r_out + 5.0, a0 - 0.05, a1 + 0.05, Color(1.0, 0.90, 0.34, 0.96))

			var brd_col := Color(1.0, 0.96, 0.78, 0.96) if is_hero else Color(0.42, 0.45, 0.52, 0.52)
			if is_e_atk:
				brd_col = Color(1.0, 1.0, 0.95, 1.0) if enemy_parry_flash else (Color(1.0, 0.62, 0.14, 1.0) if enemy_unblockable else Color(1.0, 0.28, 0.22, 1.0))
			_draw_sector_outline(c, r_in, r_mid, a0, a1, brd_col, 1.8 if (is_hero or is_e_atk) else 1.0)

		# Nucleo pequeno (acende vermelho so quando o inimigo tenta Quebra de Guarda!)
		var d_rad := 8.5 if enemy_gb else 5.5
		var center_poly := PackedVector2Array([
			c + Vector2(0.0, -d_rad),
			c + Vector2(d_rad, 0.0),
			c + Vector2(0.0, d_rad),
			c + Vector2(-d_rad, 0.0),
		])
		var center_col := Color(0.98, 0.16, 0.14, 0.96) if enemy_gb else Color(0.06, 0.07, 0.09, 0.78)
		draw_colored_polygon(center_poly, center_col)
		var c_out := center_poly.duplicate()
		c_out.append(center_poly[0])
		draw_polyline(c_out, Color(1.0, 0.92, 0.42, 0.96) if (enemy_gb or enemy_parry_flash) else Color(0.72, 0.62, 0.36, 0.65), 1.4, true)

		# Etiqueta curta SO aparece em eventos importantes (Parry, Quebra, Nao Bloqueavel, Finta)
		var f := ThemeDB.fallback_font
		if f:
			var status_txt := ""
			var status_col := Color(1.0, 0.92, 0.40)
			if enemy_gb:
				status_txt = "[F] QUEBRA!"
				status_col = Color(1.0, 0.36, 0.24)
			elif enemy_parry_flash and enemy_attack_dir == hero_stance:
				status_txt = "PARRY! [E]"
				status_col = Color(1.0, 0.98, 0.74)
			elif enemy_attacking and enemy_unblockable:
				status_txt = "ESQUIVE!"
				status_col = Color(1.0, 0.58, 0.16)
			elif can_feint:
				status_txt = "[DIR] FINTA"
				status_col = Color(0.84, 0.94, 1.0)
			elif not feedback_txt.is_empty():
				status_txt = feedback_txt
				status_col = Color(1.0, 0.88, 0.34)

			if not status_txt.is_empty():
				var tw := f.get_string_size(status_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 10).x
				draw_rect(Rect2(Vector2(c.x - tw * 0.5 - 5.0, c.y + r_out + 5.0), Vector2(tw + 10.0, 16.0)), Color(0.04, 0.045, 0.06, 0.82))
				draw_string(f, Vector2(c.x - tw * 0.5, c.y + r_out + 16.0), status_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, status_col)

	func _draw_sector(center: Vector2, r0: float, r1: float, a0: float, a1: float, col: Color) -> void:
		var steps := 8
		var pts := PackedVector2Array()
		for i in range(steps + 1):
			var a := lerpf(a0, a1, float(i) / float(steps))
			pts.append(center + Vector2(cos(a) * r1, sin(a) * r1))
		for i in range(steps, -1, -1):
			var a := lerpf(a0, a1, float(i) / float(steps))
			pts.append(center + Vector2(cos(a) * r0, sin(a) * r0))
		draw_colored_polygon(pts, col)

	func _draw_sector_outline(center: Vector2, r0: float, r1: float, a0: float, a1: float, col: Color, width: float) -> void:
		var steps := 8
		var pts := PackedVector2Array()
		for i in range(steps + 1):
			var a := lerpf(a0, a1, float(i) / float(steps))
			pts.append(center + Vector2(cos(a) * r1, sin(a) * r1))
		for i in range(steps, -1, -1):
			var a := lerpf(a0, a1, float(i) / float(steps))
			pts.append(center + Vector2(cos(a) * r0, sin(a) * r0))
		pts.append(pts[0])
		draw_polyline(pts, col, width, true)


class SquadSidePanel extends Control:
	var squad_entries: Array[Dictionary] = []
	var extra_count := 0
	var formation_mode := "none"
	var rank_order := 0
	var panicked_total := 0
	var focus_name := ""

	func update_squad(d: Dictionary) -> void:
		formation_mode = str(d.get("formation_mode", "none"))
		rank_order = int(d.get("rank_order", 1 if bool(d.get("is_cabo", false)) else 0))
		panicked_total = int(d.get("panicked_count", 0))
		focus_name = str(d.get("squad_focus_name", ""))
		squad_entries.clear()
		extra_count = 0

		var raw_allies: Array = d.get("allies_list", [])
		var priority_list: Array[Dictionary] = []
		for u in raw_allies:
			if not is_instance_valid(u):
				continue
			var role_s := str(u.role)
			var prio := 4
			if role_s == "sergeant":
				prio = 0
			elif role_s == "bento":
				prio = 1
			elif bool(u.in_cabo_squad):
				prio = 2
			elif role_s in ["ally_shield", "squad_veteran"]:
				prio = 3
			if not bool(u.alive):
				prio += 10
			var short_name := str(u.unit_name)
			if role_s == "sergeant":
				short_name = "Sgt. Teodoro"
			elif role_s == "bento":
				short_name = "Bento"
			elif role_s == "squad_veteran":
				short_name = "Veterano"
			elif role_s == "ally_shield":
				short_name = "Escudeiro"
			elif short_name.length() > 11:
				short_name = short_name.substr(0, 11)
			priority_list.append({
				"prio": prio,
				"name": short_name,
				"role": role_s,
				"hp": float(u.hp),
				"max_hp": maxf(1.0, float(u.max_hp)),
				"alive": bool(u.alive),
				"panicked": bool(u.panicked),
				"in_squad": bool(u.in_cabo_squad),
			})

		priority_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["prio"]) < int(b["prio"])
		)

		var max_shown := 5
		for i in range(mini(max_shown, priority_list.size())):
			squad_entries.append(priority_list[i])
		if priority_list.size() > max_shown:
			var alive_extra := 0
			for j in range(max_shown, priority_list.size()):
				if bool(priority_list[j]["alive"]):
					alive_extra += 1
			extra_count = alive_extra
		queue_redraw()

	func _draw() -> void:
		var f := ThemeDB.fallback_font
		var y := 0.0

		if f:
			draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(74.0, 14.0)), Color(0.05, 0.06, 0.08, 0.72))
			draw_string(f, Vector2(5.0, 10.5), "ESQUADRAO", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.96, 0.84, 0.44, 0.96))
		y = 17.0

		for entry in squad_entries:
			var alive: bool = bool(entry["alive"])
			var pan: bool = bool(entry["panicked"])
			var hp_r: float = clampf(float(entry["hp"]) / float(entry["max_hp"]), 0.0, 1.0) if alive else 0.0
			var role_s: String = str(entry["role"])
			var in_sq: bool = bool(entry["in_squad"])

			var card_h := 34.0
			var card_w := 142.0
			# Cartao angular compacto estilo Smash + Grab
			var poly := PackedVector2Array([
				Vector2(0.0, y),
				Vector2(card_w, y),
				Vector2(card_w - 8.0, y + card_h),
				Vector2(0.0, y + card_h),
			])
			var bg_col := Color(0.06, 0.075, 0.105, 0.78) if alive else Color(0.06, 0.05, 0.055, 0.48)
			if pan and alive:
				bg_col = Color(0.24, 0.09, 0.05, 0.86)
			draw_colored_polygon(poly, bg_col)

			var accent := Color(0.32, 0.74, 1.0, 0.92)
			if not alive:
				accent = Color(0.34, 0.34, 0.38, 0.55)
			elif pan:
				accent = Color(1.0, 0.44, 0.16, 0.96)
			elif role_s == "sergeant":
				accent = Color(0.98, 0.82, 0.30, 0.96)
			elif in_sq:
				accent = Color(0.38, 0.92, 0.86, 0.96)

			# Filete lateral + contorno sutil
			draw_line(Vector2(1.5, y + 1.0), Vector2(1.5, y + card_h - 1.0), accent, 3.0)
			var out_p := poly.duplicate()
			out_p.append(poly[0])
			draw_polyline(out_p, Color(accent.r, accent.g, accent.b, 0.42), 1.0, true)

			# Icone hexagonal pequeno do soldado/oficial
			var hc := Vector2(18.0, y + card_h * 0.5)
			_draw_hex(hc, 11.5, Color(0.10, 0.13, 0.18, 0.92) if alive else Color(0.09, 0.09, 0.10, 0.65), accent, 1.4)
			_draw_role_emblem(hc, role_s, alive, pan, accent)

			# Nome curto + barra de vida fina
			if f:
				var nm_col := Color(0.94, 0.93, 0.89, 0.96) if alive else Color(0.54, 0.52, 0.52, 0.70)
				if pan and alive:
					nm_col = Color(1.0, 0.76, 0.44, 1.0)
				var nm_txt := str(entry["name"]) + (" !" if (pan and alive) else (" (KO)" if not alive else ""))
				draw_string(f, Vector2(34.0, y + 14.0), nm_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, nm_col)

			var bar_pos := Vector2(34.0, y + 21.0)
			var bar_sz := Vector2(92.0, 5.5)
			draw_rect(Rect2(bar_pos, bar_sz), Color(0.12, 0.13, 0.16, 0.90))
			if hp_r > 0.0:
				var hp_c := Color(0.28, 0.84, 0.52, 0.96) if hp_r > 0.5 else (Color(0.96, 0.76, 0.24, 0.96) if hp_r > 0.25 else Color(0.94, 0.24, 0.18, 0.96))
				draw_rect(Rect2(bar_pos, Vector2(bar_sz.x * hp_r, bar_sz.y)), hp_c)

			y += card_h + 4.0

		if extra_count > 0 and f:
			draw_rect(Rect2(Vector2(0.0, y), Vector2(88.0, 15.0)), Color(0.06, 0.08, 0.12, 0.74))
			draw_string(f, Vector2(6.0, y + 11.0), "+%d aliados vivos" % extra_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.72, 0.86, 1.0, 0.90))
			y += 19.0

		# Selo hexagonal compacto de Formacao / Ordem logo abaixo da lista (estilo Smash + Grab!)
		var bc := Vector2(18.0, y + 16.0)
		var f_col := Color(0.32, 0.86, 1.0, 0.95)
		var f_lbl := "[R] PELOTAO"
		if panicked_total > 0:
			f_col = Color(1.0, 0.42, 0.18, 0.98)
			f_lbl = "[R] REAGRUPAR!"
		elif rank_order >= 1:
			match formation_mode:
				"wedge":
					f_col = Color(0.98, 0.78, 0.28, 0.96)
					f_lbl = "[Z] CUNHA"
				"shieldwall":
					f_col = Color(0.38, 0.88, 1.0, 0.96)
					f_lbl = "[X] MURALHA"
				"pincer":
					f_col = Color(0.34, 0.90, 0.52, 0.96)
					f_lbl = "[C] PINCA"
				_:
					f_lbl = "[Z/X/C] ORDEM"

		_draw_hex(bc, 14.0, Color(0.07, 0.12, 0.18, 0.92), f_col, 2.0)
		# Icone de bandeira/formacao dentro do hexagono
		draw_line(bc + Vector2(-4.0, 6.0), bc + Vector2(-4.0, -6.0), f_col, 1.8)
		var flag_tri := PackedVector2Array([
			bc + Vector2(-3.0, -6.0),
			bc + Vector2(6.5, -2.5),
			bc + Vector2(-3.0, 1.0),
		])
		draw_colored_polygon(flag_tri, f_col)
		if f:
			draw_rect(Rect2(Vector2(35.0, y + 7.0), Vector2(96.0, 18.0)), Color(0.05, 0.07, 0.10, 0.78))
			draw_string(f, Vector2(40.0, y + 19.0), f_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, f_col)

			# Badge tatico compacto de Foco [G] (Smash & Grab)
			var fy := y + 32.0
			var focus_on := not focus_name.is_empty()
			var foc_col := Color(0.26, 0.96, 0.90, 0.98) if focus_on else Color(0.66, 0.74, 0.82, 0.76)
			var foc_bg := Color(0.06, 0.22, 0.24, 0.88) if focus_on else Color(0.05, 0.06, 0.08, 0.68)
			var short_foc := focus_name.substr(0, 12) if focus_name.length() > 12 else focus_name
			var foc_txt := ("[G] FOCO: " + short_foc) if focus_on else "[G] FOCAR ALVO"
			draw_rect(Rect2(Vector2(0.0, fy), Vector2(138.0, 17.0)), foc_bg)
			draw_rect(Rect2(Vector2(0.0, fy), Vector2(138.0, 17.0)), Color(foc_col.r, foc_col.g, foc_col.b, 0.55), false, 1.0)
			draw_string(f, Vector2(6.0, fy + 12.0), foc_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, foc_col)

	func _draw_hex(center: Vector2, rad: float, fill_col: Color, border_col: Color, bw: float) -> void:
		var pts := PackedVector2Array()
		for i in range(6):
			var a := -PI * 0.5 + float(i) * (TAU / 6.0)
			pts.append(center + Vector2(cos(a) * rad, sin(a) * rad))
		draw_colored_polygon(pts, fill_col)
		var out := pts.duplicate()
		out.append(pts[0])
		draw_polyline(out, border_col, bw, true)

	func _draw_role_emblem(c: Vector2, role_s: String, alive: bool, pan: bool, col: Color) -> void:
		if not alive:
			draw_line(c + Vector2(-4.5, -4.5), c + Vector2(4.5, 4.5), col, 1.8)
			draw_line(c + Vector2(4.5, -4.5), c + Vector2(-4.5, 4.5), col, 1.8)
			return
		if pan:
			draw_line(c + Vector2(0.0, -5.0), c + Vector2(0.0, 1.5), col, 2.2)
			draw_circle(c + Vector2(0.0, 4.5), 1.4, col)
			return
		match role_s:
			"sergeant":
				# Coroa / estrela de Sargento
				var star := PackedVector2Array([
					c + Vector2(0.0, -6.0),
					c + Vector2(2.2, -1.8),
					c + Vector2(6.0, -1.2),
					c + Vector2(3.0, 1.8),
					c + Vector2(4.0, 5.8),
					c + Vector2(0.0, 3.4),
					c + Vector2(-4.0, 5.8),
					c + Vector2(-3.0, 1.8),
					c + Vector2(-6.0, -1.2),
					c + Vector2(-2.2, -1.8),
				])
				draw_colored_polygon(star, col)
			"bento":
				# Divisa dupla de Oficial Bento
				draw_polyline(PackedVector2Array([c + Vector2(-5.0, 1.0), c + Vector2(0.0, -4.5), c + Vector2(5.0, 1.0)]), col, 2.0, true)
				draw_polyline(PackedVector2Array([c + Vector2(-5.0, 5.0), c + Vector2(0.0, -0.5), c + Vector2(5.0, 5.0)]), col, 2.0, true)
			"ally_shield", "squad_veteran":
				# Escudo pequeno
				var sh := PackedVector2Array([
					c + Vector2(-4.5, -5.0),
					c + Vector2(4.5, -5.0),
					c + Vector2(4.5, 0.5),
					c + Vector2(0.0, 5.5),
					c + Vector2(-4.5, 0.5),
				])
				draw_colored_polygon(sh, col)
			_:
				# Ponta de lanca / elmo de recruta
				var sp := PackedVector2Array([
					c + Vector2(0.0, -6.0),
					c + Vector2(4.5, 4.5),
					c + Vector2(0.0, 2.0),
					c + Vector2(-4.5, 4.5),
				])
				draw_colored_polygon(sp, col)

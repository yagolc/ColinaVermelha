class_name CutsceneDirector
extends CanvasLayer

## Diretor Cinematografico 3D de COROA DO PLANALTO.
## Gerencia barras letterbox, coreografia de camera 3D, cartoes dramaticos de entrada
## de chefes (Boss Title Card), legendas de historia e transicoes suaves de volta ao combate.
## Seguro contra travamentos: nunca altera Engine.time_scale e sempre permite avancar ou pular.

signal cutscene_started(cutscene_id: String)
signal cutscene_finished(cutscene_id: String)
signal burst_requested(pos: Vector3, col: Color, radius: float)
signal shake_requested(amount: float)

const LETTERBOX_H := 78.0

var audio: WarAudioSynth = null

var active := false
var cutscene_id := ""
var beats: Array = []
var beat_index := 0
var beat_elapsed := 0.0
var total_elapsed := 0.0
var _boss_meta: Dictionary = {}
var _ctx_cache: Dictionary = {}
var _cam_shake := 0.0
var _cut_snap := true
var _card_anim := 0.0
var _skip_guard := 0.0

# Nos de UI cinematografica
var root_ui: Control
var bar_top: ColorRect
var bar_bottom: ColorRect
var boss_card_panel: PanelContainer
var boss_card_accent: ColorRect
var lbl_boss_kicker: Label
var lbl_boss_name: Label
var lbl_boss_title: Label
var lbl_boss_arch: Label

var story_card_panel: PanelContainer
var lbl_story_kicker: Label
var lbl_story_title: Label
var lbl_story_sub: Label

var dlg_panel: PanelContainer
var dlg_speaker_bar: ColorRect
var lbl_dlg_speaker: Label
var lbl_dlg_role: Label
var lbl_dlg_text: Label
var lbl_dlg_hint: Label
var btn_skip: Button


func _ready() -> void:
	layer = 20
	_build_cinema_ui()
	root_ui.visible = false


func setup(p_audio: WarAudioSynth) -> void:
	audio = p_audio


func is_active() -> bool:
	return active


func _box(bg: Color, border: Color, bw := 1, rad := 3, px := 16, py := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = py
	s.content_margin_bottom = py
	return s


func _build_cinema_ui() -> void:
	root_ui = Control.new()
	root_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_ui)

	# Barras letterbox cinematograficas (topo e base)
	bar_top = ColorRect.new()
	bar_top.color = Color(0.02, 0.02, 0.03, 0.96)
	bar_top.anchor_left = 0.0
	bar_top.anchor_right = 1.0
	bar_top.anchor_top = 0.0
	bar_top.offset_top = 0
	bar_top.offset_bottom = LETTERBOX_H
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ui.add_child(bar_top)

	var top_gold := ColorRect.new()
	top_gold.color = Color(0.86, 0.70, 0.34, 0.55)
	top_gold.anchor_left = 0.0
	top_gold.anchor_right = 1.0
	top_gold.anchor_top = 1.0
	top_gold.anchor_bottom = 1.0
	top_gold.offset_top = -2
	top_gold.offset_bottom = 0
	bar_top.add_child(top_gold)

	bar_bottom = ColorRect.new()
	bar_bottom.color = Color(0.02, 0.02, 0.03, 0.96)
	bar_bottom.anchor_left = 0.0
	bar_bottom.anchor_right = 1.0
	bar_bottom.anchor_top = 1.0
	bar_bottom.anchor_bottom = 1.0
	bar_bottom.offset_top = -LETTERBOX_H
	bar_bottom.offset_bottom = 0
	bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ui.add_child(bar_bottom)

	var bot_gold := ColorRect.new()
	bot_gold.color = Color(0.86, 0.70, 0.34, 0.55)
	bot_gold.anchor_left = 0.0
	bot_gold.anchor_right = 1.0
	bot_gold.anchor_top = 0.0
	bot_gold.anchor_bottom = 0.0
	bot_gold.offset_top = 0
	bot_gold.offset_bottom = 2
	bar_bottom.add_child(bot_gold)

	# Botao PULAR discreto no canto superior direito da barra letterbox
	btn_skip = Button.new()
	btn_skip.text = "PULAR CENA [ESC]"
	btn_skip.anchor_left = 1.0
	btn_skip.anchor_right = 1.0
	btn_skip.anchor_top = 0.0
	btn_skip.offset_left = -188
	btn_skip.offset_right = -22
	btn_skip.offset_top = 20
	btn_skip.offset_bottom = 54
	btn_skip.add_theme_font_size_override("font_size", 12)
	btn_skip.add_theme_color_override("font_color", Color(0.92, 0.86, 0.72))
	btn_skip.add_theme_color_override("font_hover_color", Color(1.0, 0.90, 0.48))
	var sn := _box(Color(0.10, 0.10, 0.13, 0.88), Color(0.68, 0.54, 0.26, 0.78), 1, 3, 10, 5)
	var sh := _box(Color(0.20, 0.16, 0.09, 0.96), Color(0.98, 0.85, 0.48, 1.0), 1, 3, 10, 5)
	btn_skip.add_theme_stylebox_override("normal", sn)
	btn_skip.add_theme_stylebox_override("hover", sh)
	btn_skip.add_theme_stylebox_override("pressed", sn)
	btn_skip.pressed.connect(skip_all)
	root_ui.add_child(btn_skip)

	# CARTAO DRAMATICO DE ENTRADA DE CHEFE (Boss Title Card — lado esquerdo em regra dos tercos)
	boss_card_panel = PanelContainer.new()
	boss_card_panel.anchor_left = 0.0
	boss_card_panel.anchor_top = 0.17
	boss_card_panel.offset_left = 36
	boss_card_panel.offset_right = 516
	boss_card_panel.offset_top = 0
	boss_card_panel.offset_bottom = 160
	boss_card_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_card_panel.visible = false
	boss_card_panel.add_theme_stylebox_override("panel", _box(Color(0.05, 0.045, 0.06, 0.90), Color(0.88, 0.68, 0.28, 0.88), 2, 3, 0, 0))
	root_ui.add_child(boss_card_panel)

	var bc_row := HBoxContainer.new()
	bc_row.add_theme_constant_override("separation", 0)
	boss_card_panel.add_child(bc_row)

	boss_card_accent = ColorRect.new()
	boss_card_accent.color = Color(0.86, 0.24, 0.18, 1.0)
	boss_card_accent.custom_minimum_size = Vector2(10, 0)
	bc_row.add_child(boss_card_accent)

	var bc_pad := MarginContainer.new()
	bc_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bc_pad.add_theme_constant_override("margin_left", 20)
	bc_pad.add_theme_constant_override("margin_right", 20)
	bc_pad.add_theme_constant_override("margin_top", 14)
	bc_pad.add_theme_constant_override("margin_bottom", 14)
	bc_row.add_child(bc_pad)

	var bc_v := VBoxContainer.new()
	bc_v.add_theme_constant_override("separation", 4)
	bc_pad.add_child(bc_v)

	lbl_boss_kicker = Label.new()
	lbl_boss_kicker.text = "COMANDANTE RIVAL EM CAMPO"
	lbl_boss_kicker.add_theme_font_size_override("font_size", 11)
	lbl_boss_kicker.add_theme_color_override("font_color", Color(0.98, 0.84, 0.42))
	bc_v.add_child(lbl_boss_kicker)

	lbl_boss_name = Label.new()
	lbl_boss_name.text = "ALFERES GASPAR"
	lbl_boss_name.add_theme_font_size_override("font_size", 32)
	lbl_boss_name.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	lbl_boss_name.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	lbl_boss_name.add_theme_constant_override("shadow_offset_x", 3)
	lbl_boss_name.add_theme_constant_override("shadow_offset_y", 3)
	bc_v.add_child(lbl_boss_name)

	lbl_boss_title = Label.new()
	lbl_boss_title.text = "PORTA-ESTANDARTE DA LIGA DO SERTAO VERMELHO"
	lbl_boss_title.add_theme_font_size_override("font_size", 13)
	lbl_boss_title.add_theme_color_override("font_color", Color(0.86, 0.84, 0.78))
	bc_v.add_child(lbl_boss_title)

	var bc_div := ColorRect.new()
	bc_div.color = Color(0.88, 0.70, 0.30, 0.55)
	bc_div.custom_minimum_size = Vector2(0, 1)
	bc_v.add_child(bc_div)

	lbl_boss_arch = Label.new()
	lbl_boss_arch.text = "MARCIAL ORGULHOSO · CIRCULO DE DUELO"
	lbl_boss_arch.add_theme_font_size_override("font_size", 12)
	lbl_boss_arch.add_theme_color_override("font_color", Color(1.0, 0.78, 0.30))
	bc_v.add_child(lbl_boss_arch)

	# CARTAO DE TITULO DE HISTORIA / ABERTURA DE BATALHA (Centralizado no terco superior)
	story_card_panel = PanelContainer.new()
	story_card_panel.anchor_left = 0.5
	story_card_panel.anchor_right = 0.5
	story_card_panel.anchor_top = 0.16
	story_card_panel.offset_left = -360
	story_card_panel.offset_right = 360
	story_card_panel.offset_top = 0
	story_card_panel.offset_bottom = 128
	story_card_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_card_panel.visible = false
	story_card_panel.add_theme_stylebox_override("panel", _box(Color(0.04, 0.045, 0.06, 0.86), Color(0.88, 0.72, 0.34, 0.82), 1, 3, 24, 14))
	root_ui.add_child(story_card_panel)

	var sc_v := VBoxContainer.new()
	sc_v.alignment = BoxContainer.ALIGNMENT_CENTER
	sc_v.add_theme_constant_override("separation", 4)
	story_card_panel.add_child(sc_v)

	lbl_story_kicker = Label.new()
	lbl_story_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_story_kicker.add_theme_font_size_override("font_size", 11)
	lbl_story_kicker.add_theme_color_override("font_color", Color(0.96, 0.82, 0.40))
	sc_v.add_child(lbl_story_kicker)

	lbl_story_title = Label.new()
	lbl_story_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_story_title.add_theme_font_size_override("font_size", 28)
	lbl_story_title.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	lbl_story_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	lbl_story_title.add_theme_constant_override("shadow_offset_x", 2)
	lbl_story_title.add_theme_constant_override("shadow_offset_y", 2)
	sc_v.add_child(lbl_story_title)

	lbl_story_sub = Label.new()
	lbl_story_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_story_sub.add_theme_font_size_override("font_size", 13)
	lbl_story_sub.add_theme_color_override("font_color", Color(0.82, 0.80, 0.75))
	sc_v.add_child(lbl_story_sub)

	# CAIXA DE LEGENDA / DIALOGO CINEMATOGRAFICO (Ancorada na parte inferior acima do letterbox)
	dlg_panel = PanelContainer.new()
	dlg_panel.anchor_left = 0.5
	dlg_panel.anchor_right = 0.5
	dlg_panel.anchor_top = 1.0
	dlg_panel.anchor_bottom = 1.0
	dlg_panel.offset_left = -460
	dlg_panel.offset_right = 460
	dlg_panel.offset_top = -176
	dlg_panel.offset_bottom = -86
	dlg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_panel.add_theme_stylebox_override("panel", _box(Color(0.045, 0.048, 0.062, 0.90), Color(0.62, 0.52, 0.30, 0.72), 1, 3, 0, 0))
	root_ui.add_child(dlg_panel)

	var d_row := HBoxContainer.new()
	d_row.add_theme_constant_override("separation", 0)
	dlg_panel.add_child(d_row)

	dlg_speaker_bar = ColorRect.new()
	dlg_speaker_bar.color = Color(0.96, 0.82, 0.38)
	dlg_speaker_bar.custom_minimum_size = Vector2(6, 0)
	d_row.add_child(dlg_speaker_bar)

	var d_pad := MarginContainer.new()
	d_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_pad.add_theme_constant_override("margin_left", 16)
	d_pad.add_theme_constant_override("margin_right", 16)
	d_pad.add_theme_constant_override("margin_top", 10)
	d_pad.add_theme_constant_override("margin_bottom", 8)
	d_row.add_child(d_pad)

	var d_v := VBoxContainer.new()
	d_v.add_theme_constant_override("separation", 4)
	d_pad.add_child(d_v)

	var d_hdr := HBoxContainer.new()
	d_hdr.add_theme_constant_override("separation", 10)
	d_v.add_child(d_hdr)

	lbl_dlg_speaker = Label.new()
	lbl_dlg_speaker.add_theme_font_size_override("font_size", 14)
	lbl_dlg_speaker.add_theme_color_override("font_color", Color(0.98, 0.86, 0.44))
	d_hdr.add_child(lbl_dlg_speaker)

	lbl_dlg_role = Label.new()
	lbl_dlg_role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_dlg_role.add_theme_font_size_override("font_size", 11)
	lbl_dlg_role.add_theme_color_override("font_color", Color(0.72, 0.70, 0.66))
	d_hdr.add_child(lbl_dlg_role)

	lbl_dlg_hint = Label.new()
	lbl_dlg_hint.text = "[Espaco / Clique] Continuar"
	lbl_dlg_hint.add_theme_font_size_override("font_size", 11)
	lbl_dlg_hint.add_theme_color_override("font_color", Color(0.78, 0.74, 0.62))
	d_hdr.add_child(lbl_dlg_hint)

	lbl_dlg_text = Label.new()
	lbl_dlg_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_dlg_text.add_theme_font_size_override("font_size", 15)
	lbl_dlg_text.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90))
	d_v.add_child(lbl_dlg_text)


func start_cutscene(p_id: String, script_data: Dictionary, ctx: Dictionary = {}) -> void:
	var raw_beats: Variant = script_data.get("beats", [])
	if not (raw_beats is Array) or (raw_beats as Array).is_empty():
		cutscene_finished.emit(p_id)
		return

	cutscene_id = p_id
	beats = (raw_beats as Array).duplicate(true)
	_boss_meta = script_data.duplicate(true)
	_ctx_cache = ctx.duplicate()
	beat_index = 0
	beat_elapsed = 0.0
	total_elapsed = 0.0
	_cam_shake = 0.0
	_skip_guard = 0.25
	active = true
	root_ui.visible = true

	cutscene_started.emit(cutscene_id)
	_enter_beat(0)


func start_boss_intro(boss_role: String, ctx: Dictionary) -> bool:
	var data := StoryData.get_boss_intro_cutscene(boss_role)
	if data.is_empty():
		return false
	start_cutscene("boss_" + boss_role, data, ctx)
	return true


func start_boss_killcam(boss_name: String, ctx: Dictionary) -> void:
	var data := {
		"beats": [
			{
				"duration": 2.2,
				"skip_guard": 1.65,
				"cam_mode": "boss_fall",
				"speaker": "COMANDANTE DERROTADO",
				"speaker_role": "Queda no Campo de Batalha",
				"speaker_color": Color(1.0, 0.56, 0.24, 1.0),
				"text": "%s tomba diante da sua lamina! As fileiras inimigas vacilam ao ver seu lider cair!" % boss_name,
				"sfx": "boss_sting",
				"burst": true,
			},
			{
				"duration": 2.0,
				"skip_guard": 0.45,
				"cam_mode": "boss_killcam",
				"speaker": "VITORIA NO FRONT",
				"speaker_role": "Estandarte do Gaviao-Real",
				"speaker_color": Color(0.98, 0.86, 0.36, 1.0),
				"text": "A linha rival quebrou! O estandarte do Gaviao-Real ergue-se vitorioso sobre o campo!",
				"hero_anim": "cheer",
				"sfx": "victory_fanfare",
			}
		],
	}
	start_cutscene("boss_killcam", data, ctx)


func advance_beat() -> void:
	if not active or _skip_guard > 0.0:
		return
	beat_index += 1
	if beat_index >= beats.size():
		_finish()
	else:
		_enter_beat(beat_index)


func skip_all() -> void:
	if not active:
		return
	if cutscene_id == "boss_killcam" and beat_index == 0 and total_elapsed < 0.55:
		return
	if audio:
		audio.play_sfx("ui_click", -8.0, 0.9)
	_finish()


func _finish() -> void:
	var finished_id := cutscene_id
	active = false
	root_ui.visible = false
	boss_card_panel.visible = false
	story_card_panel.visible = false
	beats.clear()
	_ctx_cache.clear()
	cutscene_finished.emit(finished_id)


func _enter_beat(idx: int) -> void:
	beat_elapsed = 0.0
	_cut_snap = true
	_card_anim = 0.0
	var b: Dictionary = beats[idx]
	_skip_guard = float(b.get("skip_guard", 0.28))

	# Legenda e falante
	var spk := str(b.get("speaker", ""))
	var role := str(b.get("speaker_role", ""))
	var txt := str(b.get("text", ""))
	var col: Color = b.get("speaker_color", Color(0.96, 0.82, 0.38))

	dlg_panel.visible = not txt.is_empty()
	dlg_speaker_bar.color = col
	lbl_dlg_speaker.text = spk
	lbl_dlg_speaker.add_theme_color_override("font_color", col)
	lbl_dlg_role.text = "·  " + role if not role.is_empty() else ""
	lbl_dlg_text.text = txt
	lbl_dlg_hint.text = "Cena %d/%d  ·  [Espaco / Clique] Avancar" % [idx + 1, beats.size()]

	# Boss Title Card
	var show_bcard := bool(b.get("show_boss_card", false))
	boss_card_panel.visible = show_bcard
	if show_bcard:
		var fcol: Color = _boss_meta.get("faction_color", Color(0.86, 0.24, 0.18))
		var acol: Color = _boss_meta.get("accent_color", Color(0.98, 0.80, 0.30))
		boss_card_accent.color = fcol
		boss_card_panel.add_theme_stylebox_override("panel", _box(Color(0.045, 0.04, 0.055, 0.92), acol, 2, 3, 0, 0))
		lbl_boss_kicker.text = "ENTRADA DO COMANDANTE RIVAL"
		lbl_boss_kicker.add_theme_color_override("font_color", acol)
		lbl_boss_name.text = str(_boss_meta.get("boss_name", "COMANDANTE"))
		lbl_boss_title.text = str(_boss_meta.get("boss_title", ""))
		lbl_boss_arch.text = str(_boss_meta.get("archetype", ""))
		lbl_boss_arch.add_theme_color_override("font_color", acol)

	# Story / Battle Title Card
	var tcard: Variant = b.get("title_card", null)
	if tcard is Dictionary:
		var tc := tcard as Dictionary
		var tc_acc: Color = tc.get("accent", Color(0.96, 0.82, 0.36))
		story_card_panel.visible = true
		story_card_panel.add_theme_stylebox_override("panel", _box(Color(0.04, 0.045, 0.06, 0.88), tc_acc, 2, 3, 24, 14))
		lbl_story_kicker.text = str(tc.get("kicker", ""))
		lbl_story_kicker.add_theme_color_override("font_color", tc_acc)
		lbl_story_title.text = str(tc.get("name", ""))
		lbl_story_sub.text = str(tc.get("subtitle", ""))
	else:
		story_card_panel.visible = false

	# Audio stinger
	var sfx := str(b.get("sfx", ""))
	if not sfx.is_empty() and audio:
		audio.play_sfx(sfx, -3.5)

	# Animacao do chefe + onda de impacto dramatica
	var boss_ref: Variant = _ctx_cache.get("boss", null)
	var hero_ref: Variant = _ctx_cache.get("hero", null)

	if is_instance_valid(boss_ref) and boss_ref is VauUnit:
		var bu := boss_ref as VauUnit
		if bu.alive and is_instance_valid(hero_ref) and hero_ref is HeroRecruit:
			var to_h := (hero_ref as HeroRecruit).global_position - bu.global_position
			to_h.y = 0.0
			if to_h.length() > 0.2:
				bu.rotation.y = atan2(-to_h.x, -to_h.z)
		var banim := str(b.get("boss_anim", ""))
		if not banim.is_empty() and bu.alive:
			bu.play_cutscene_anim(banim, 0.10, 0.78)
		if bool(b.get("burst", false)):
			var bcol: Color = _boss_meta.get("burst_color", Color(1.0, 0.62, 0.20))
			burst_requested.emit(bu.global_position + Vector3(0.0, 1.5, 0.0), bcol, 5.2)
			var shk := float(_boss_meta.get("shake", 0.75))
			_cam_shake = maxf(_cam_shake, shk)
			shake_requested.emit(shk)

	if is_instance_valid(hero_ref) and hero_ref is HeroRecruit:
		var hr := hero_ref as HeroRecruit
		if is_instance_valid(boss_ref) and boss_ref is VauUnit:
			var to_b := (boss_ref as VauUnit).global_position - hr.global_position
			to_b.y = 0.0
			if to_b.length() > 0.2:
				hr.forward_dir = to_b.normalized()
				hr.rotation.y = atan2(-to_b.x, -to_b.z)
		var hanim := str(b.get("hero_anim", ""))
		if not hanim.is_empty():
			hr.play_cutscene_anim(hanim, 0.12, 0.88)


func step_cutscene(delta: float, camera: Camera3D) -> void:
	if not active or beat_index >= beats.size():
		return

	var dt := minf(delta, 0.05)
	beat_elapsed += dt
	total_elapsed += dt
	_skip_guard = maxf(0.0, _skip_guard - dt)
	_cam_shake = maxf(0.0, _cam_shake - dt * 1.8)
	_card_anim = minf(1.0, _card_anim + dt * 3.8)

	# Animacao suave de entrada do Boss Card (desliza da esquerda)
	if boss_card_panel.visible:
		var ease_t := 1.0 - pow(1.0 - _card_anim, 3.0)
		boss_card_panel.offset_left = lerpf(-120.0, 36.0, ease_t)
		boss_card_panel.offset_right = boss_card_panel.offset_left + 480.0
		boss_card_panel.modulate.a = ease_t

	if story_card_panel.visible:
		var ease_s := 1.0 - pow(1.0 - _card_anim, 3.0)
		story_card_panel.modulate.a = ease_s

	var b: Dictionary = beats[beat_index]
	var dur := float(b.get("duration", 3.5))
	var t_norm := clampf(beat_elapsed / maxf(0.1, dur), 0.0, 1.0)
	_update_cinema_camera(camera, str(b.get("cam_mode", "battle_vista")), t_norm, dt)

	if beat_elapsed >= dur:
		beat_index += 1
		if beat_index >= beats.size():
			_finish()
		else:
			_enter_beat(beat_index)


func _update_cinema_camera(camera: Camera3D, cam_mode: String, t: float, dt: float) -> void:
	var hero_ref: Variant = _ctx_cache.get("hero", null)
	var boss_ref: Variant = _ctx_cache.get("boss", null)
	var hero_pos: Vector3 = (hero_ref as Node3D).global_position if (is_instance_valid(hero_ref) and hero_ref is Node3D) else Vector3(0.0, 0.0, 16.0)
	var boss_pos: Vector3 = (boss_ref as Node3D).global_position if (is_instance_valid(boss_ref) and boss_ref is Node3D) else Vector3(0.0, 0.0, -20.0)
	var boss_y_off := 2.45 if (is_instance_valid(boss_ref) and boss_ref is VauUnit and (boss_ref as VauUnit).is_mounted_boss) else 1.75
	var boss_fwd := Vector3(0.0, 0.0, 1.0)
	if is_instance_valid(boss_ref) and boss_ref is Node3D:
		var ry := (boss_ref as Node3D).rotation.y
		boss_fwd = Vector3(-sin(ry), 0.0, -cos(ry)).normalized()
	var boss_right := Vector3(-boss_fwd.z, 0.0, boss_fwd.x)

	var desired_pos := camera.global_position
	var desired_look := hero_pos + Vector3(0.0, 1.6, 0.0)
	var desired_fov := 46.0

	match cam_mode:
		"camp_vista":
			var ang := lerpf(-0.42, 0.22, t)
			desired_pos = Vector3(14.0 + sin(ang) * 16.0, VauTerrain.get_height(14.0, 24.0) + lerpf(7.8, 4.6, t), 24.0 + cos(ang) * 14.5)
			desired_look = Vector3(13.5, VauTerrain.get_height(13.5, 24.0) + 1.4, 24.0)
			desired_fov = 48.0

		"camp_teodoro":
			var tp := Vector3(17.5, VauTerrain.get_height(17.5, 22.0), 22.0)
			desired_pos = tp + Vector3(lerpf(-2.6, -1.8, t), 1.85, lerpf(4.6, 3.8, t))
			desired_look = tp + Vector3(0.0, 1.65, 0.0)
			desired_fov = 40.0

		"camp_bento":
			var bp := Vector3(15.6, VauTerrain.get_height(15.6, 24.4), 24.4)
			desired_pos = bp + Vector3(lerpf(-3.8, -2.8, t), 1.70, lerpf(3.4, 4.2, t))
			desired_look = bp + Vector3(-0.3, 1.45, 0.2)
			desired_fov = 42.0

		"camp_hero_orbit":
			var hp := Vector3(12.0, VauTerrain.get_height(12.0, 26.0), 26.0)
			var oang := lerpf(-0.55, 0.45, t)
			desired_pos = hp + Vector3(sin(oang) * 4.4, 1.95, cos(oang) * 4.4)
			desired_look = hp + Vector3(0.0, 1.50, 0.0)
			desired_fov = 40.0

		"battle_vista":
			var start_p := Vector3(-16.0, VauTerrain.get_height(-16.0, 12.0) + 14.5, 12.0)
			var end_p := Vector3(10.0, VauTerrain.get_height(10.0, 24.0) + 8.5, 24.0)
			desired_pos = start_p.lerp(end_p, t)
			desired_look = Vector3(0.0, VauTerrain.get_height(0.0, -14.0) + 2.2, lerpf(-18.0, -6.0, t))
			desired_fov = 52.0

		"hero_front":
			var h_fwd := (hero_ref as HeroRecruit).forward_dir if (is_instance_valid(hero_ref) and hero_ref is HeroRecruit) else Vector3(0.0, 0.0, -1.0)
			var h_right := Vector3(-h_fwd.z, 0.0, h_fwd.x)
			desired_pos = hero_pos + h_fwd * lerpf(5.8, 4.5, t) + h_right * lerpf(2.8, -1.2, t) + Vector3(0.0, 2.25, 0.0)
			desired_look = hero_pos + Vector3(0.0, 1.65, 0.0)
			desired_fov = 42.0

		"boss_low_push":
			# Entrada dramatica de baixo para cima aproximando do chefe!
			var dist := lerpf(11.0, 7.2, t)
			var side := lerpf(2.4, 0.9, t)
			desired_pos = boss_pos + boss_fwd * dist + boss_right * side + Vector3(0.0, lerpf(1.45, 1.80, t), 0.0)
			desired_look = boss_pos + Vector3(0.0, boss_y_off, 0.0)
			desired_fov = lerpf(46.0, 40.0, t)

		"boss_orbit_card":
			# Regra dos tercos: Chefe inteiro em destaque a direita enquanto o Cartao brilha livre a esquerda!
			var ang := lerpf(0.18, -0.32, t)
			var is_m := (is_instance_valid(boss_ref) and boss_ref is VauUnit and (boss_ref as VauUnit).is_mounted_boss)
			var rad := 8.8 if is_m else 7.0
			var offset := (boss_fwd * cos(ang) + boss_right * sin(ang)) * rad
			desired_pos = boss_pos + offset + Vector3(0.0, boss_y_off + 0.45, 0.0)
			var cam_fwd_flat := (boss_pos - desired_pos)
			cam_fwd_flat.y = 0.0
			var cam_right := cam_fwd_flat.normalized().cross(Vector3.UP) if cam_fwd_flat.length() > 0.1 else Vector3.RIGHT
			desired_look = boss_pos - cam_right * (2.05 if is_m else 1.75) + Vector3(0.0, boss_y_off - 0.12, 0.0)
			desired_fov = 42.0

		"hero_faceoff":
			var to_b := boss_pos - hero_pos
			to_b.y = 0.0
			var hdir := to_b.normalized() if to_b.length() > 0.2 else Vector3(0.0, 0.0, -1.0)
			var hr := Vector3(-hdir.z, 0.0, hdir.x)
			desired_pos = hero_pos + hdir * lerpf(4.6, 3.8, t) + hr * 2.1 + Vector3(0.0, 1.55, 0.0)
			desired_look = hero_pos + Vector3(0.0, 1.55, 0.0)
			desired_fov = 42.0

		"boss_fall":
			# Foco dramatico direto no chefe caindo no chao (sem a tela de vitoria por cima!)
			var fang := lerpf(-0.35, 0.35, t)
			var fdist := lerpf(5.8, 7.6, t)
			desired_pos = boss_pos + (boss_fwd * cos(fang) + boss_right * sin(fang)) * fdist + Vector3(0.0, lerpf(2.35, 3.05, t), 0.0)
			desired_look = boss_pos + Vector3(0.0, lerpf(1.35, 0.65, t), 0.0)
			desired_fov = lerpf(40.0, 44.0, t)

		"boss_killcam":
			var focus_p := hero_pos.lerp(boss_pos, 0.35)
			var kang := lerpf(-0.45, 0.65, t)
			desired_pos = focus_p + Vector3(sin(kang) * 7.8, 3.2 + t * 1.4, cos(kang) * 7.8)
			desired_look = focus_p + Vector3(0.0, 1.4, 0.0)
			desired_fov = 44.0

		"epilogue_orbit":
			var eang := lerpf(-0.55, 0.55, t)
			desired_pos = hero_pos + Vector3(sin(eang) * 7.2, 2.2 + t * 2.0, -cos(eang) * 6.8)
			desired_look = hero_pos + Vector3(0.0, 1.65, 0.0)
			desired_fov = 45.0

	desired_pos.y = maxf(desired_pos.y, VauTerrain.get_height(desired_pos.x, desired_pos.z) + 1.0)
	var shake_v := Vector3(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6), randf_range(-1.0, 1.0)) * _cam_shake * 0.42

	if _cut_snap:
		camera.global_position = desired_pos + shake_v
		camera.fov = desired_fov
		_cut_snap = false
	else:
		var k := clampf(dt * 5.2, 0.0, 1.0)
		camera.global_position = camera.global_position.lerp(desired_pos, k) + shake_v
		camera.fov = lerpf(camera.fov, desired_fov, k)
	camera.look_at(desired_look, Vector3.UP)

extends Node3D

## Raiz principal de COROA DO PLANALTO — Batalha 1.1: O Choque do Vau Seco.
## Menu Principal com cena 3D viva, Arsenal 3D (3 Skills + Passiva), Pausa real no Esc,
## Combate completo (Leve, Forte/Carregado, Folego, Parry+Riposte, 3 Skills, Trava de Mira)
## e --autotest automatizado.

const SHOWCASE_POS := Vector3(12.0, 0.0, 26.0)

var terrain: VauTerrain
var backdrop: BattleBackdrop
var camp_scene: CampScene
var campaign: CampaignState
var audio: WarAudioSynth
var hero: HeroRecruit
var director: BattleDirector
var hud: VauHUD
var cutscene: CutsceneDirector
var camera: Camera3D
var env_res: Environment
var sky_mat: ProceduralSkyMaterial
var sun_light: DirectionalLight3D

var _pending_end_result := ""
var _pending_end_summary: Dictionary = {}
var _pending_epilogue_after_killcam := false

var cam_yaw := 0.0
var cam_pitch := 0.22
var mouse_sensitivity := 0.0038
var cam_rot_speed := 1.85
var cam_shake := 0.0
var cam_fov_punch := 0.0
var hit_stop_timer := 0.0
var menu_drift := 0.0
var showcase_yaw := PI - 0.72
var last_weapon_style := "sword_shield"
var difficulty_mode := "padrao"
var active_battle_id := "1.1"
var camp_camera_view := "overview"
var is_paused := false
var cursor_free := false
var lock_target: VauUnit = null

var autotest_mode := false
var autotest_timer := 0.0
var autotest_step := 0
var screenshot_dir := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		args = OS.get_cmdline_args()
	for arg in args:
		if arg == "--autotest":
			autotest_mode = true
		elif arg.begins_with("--shots="):
			screenshot_dir = arg.substr(8)

	_init_campaign_state()
	_setup_environment()
	_setup_world()
	_connect_signals()
	_enter_showcase_pose(true)
	if autotest_mode:
		_setup_autotest_start()


func _setup_autotest_start() -> void:
	campaign.rank_id = "capitao"
	campaign.fame = 180
	campaign.battle_statuses["1.1"] = "promovido"
	campaign.battle_statuses["1.2"] = "destaque_cabo"
	campaign.battle_statuses["1.3"] = "promovido"
	campaign.selected_battle = "2.1"
	campaign.unlock_perk("strat_officers")
	campaign.unlock_perk("strat_eye_plus")
	campaign.unlock_perk("strat_supreme")
	campaign.set_pre_battle_plan("flanco_bento")
	campaign.save_to_disk()
	_enter_camp("command")


func _init_campaign_state() -> void:
	if autotest_mode:
		campaign = CampaignState.new("user://coroa_autotest_save.json")
		campaign.delete_save()
		campaign.reset_new_campaign(false)
	else:
		campaign = CampaignState.new()
		if campaign.load_from_disk():
			last_weapon_style = campaign.weapon_style
			difficulty_mode = campaign.difficulty_mode
		else:
			campaign.reset_new_campaign(false)


func _exit_tree() -> void:
	VisualFactory._mat_cache.clear()
	AssetCatalog.clear_cache()


func _setup_environment() -> void:
	env_res = Environment.new()
	env_res.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky.sky_material = sky_mat
	env_res.sky = sky
	env_res.tonemap_mode = Environment.TONE_MAPPER_ACES
	env_res.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env_res.fog_enabled = true

	var we := WorldEnvironment.new()
	we.environment = env_res
	add_child(we)

	sun_light = DirectionalLight3D.new()
	sun_light.shadow_enabled = true
	sun_light.rotation_degrees = Vector3(-38.0, -34.0, 0.0)
	add_child(sun_light)

	_apply_map_atmosphere("1.1")

	camera = Camera3D.new()
	camera.fov = 52.0
	camera.far = 380.0
	add_child(camera)
	camera.make_current()


func _apply_map_atmosphere(map_id: String) -> void:
	if not env_res or not sky_mat or not sun_light:
		return
	var atm: Dictionary = VauTerrain.get_map_atmosphere(map_id)
	sky_mat.sky_top_color = atm.get("sky_top_color", Color(0.20, 0.38, 0.66))
	sky_mat.sky_horizon_color = atm.get("sky_horizon_color", Color(0.90, 0.64, 0.40))
	sky_mat.ground_bottom_color = atm.get("ground_bottom_color", Color(0.24, 0.17, 0.13))
	sky_mat.ground_horizon_color = atm.get("ground_horizon_color", Color(0.74, 0.52, 0.34))
	env_res.ambient_light_energy = float(atm.get("ambient_light_energy", 0.72))
	env_res.fog_light_color = atm.get("fog_light_color", Color(0.84, 0.64, 0.44))
	env_res.fog_density = float(atm.get("fog_density", 0.0040)) * 0.72
	sun_light.light_color = atm.get("sun_color", Color(1.0, 0.89, 0.72))
	sun_light.light_energy = float(atm.get("sun_energy", 1.35))
	sun_light.rotation_degrees = atm.get("sun_rotation_deg", Vector3(-38.0, -34.0, 0.0))
	if audio:
		audio.set_rain_active(bool(atm.get("rain", false)))


func _setup_world() -> void:
	AssetCatalog.preload_core_models()
	terrain = VauTerrain.new()
	add_child(terrain)

	backdrop = BattleBackdrop.new()
	add_child(backdrop)

	camp_scene = CampScene.new()
	add_child(camp_scene)

	audio = WarAudioSynth.new()
	add_child(audio)

	hero = HeroRecruit.new()
	add_child(hero)
	hero.load_mastery(campaign.weapon_mastery)
	hero.set_rank_id(campaign.rank_id)
	hero.set_weapon_style(last_weapon_style)

	director = BattleDirector.new()
	add_child(director)
	director.setup(hero, audio, backdrop)

	# Aplica preferencias salvas
	var st: Dictionary = campaign.settings
	audio.set_master_volume(float(st.get("volume", 0.85)))
	audio.set_muted(bool(st.get("muted", false)))
	var cam_spd := float(st.get("cam_speed", 1.0))
	mouse_sensitivity = clampf(0.0038 * cam_spd, 0.0014, 0.0095)
	cam_rot_speed = clampf(1.85 * cam_spd, 0.9, 3.6)
	terrain.set_greybox_mode(bool(st.get("greybox", false)))

	camp_scene.sync_state(campaign)
	camp_scene.set_camp_visible(true)

	hud = VauHUD.new()
	add_child(hud)
	hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
	hud.sync_difficulty(difficulty_mode)
	hud.sync_campaign(campaign)
	hud.sync_options(audio.master_volume, audio.muted, mouse_sensitivity / 0.0038, terrain.is_greybox)
	hud.set_cursor_free_indicator(false)

	cutscene = CutsceneDirector.new()
	add_child(cutscene)
	cutscene.setup(audio)


func _connect_signals() -> void:
	director.screen_changed.connect(func(screen_id: String) -> void:
		if screen_id == "menu":
			hud.show_screen("main_menu")
		else:
			hud.show_screen(screen_id)
	)
	director.objective_updated.connect(hud.set_objectives)
	director.alert_triggered.connect(hud.show_alert)
	director.boss_updated.connect(hud.set_boss)
	director.stats_updated.connect(hud.update_stats)
	director.battle_ended.connect(func(res: String, summary: Dictionary) -> void:
		is_paused = false
		cursor_free = false
		_clear_lock_target()
		_sync_mouse_capture()
		var delta_info := campaign.apply_battle_result(res, summary, hero.export_mastery())
		summary["fama_total"] = int(delta_info["fame_total"])
		summary["rank_title"] = str(delta_info["rank_title"])
		summary["promoted_now"] = bool(delta_info["promoted_now"])
		summary["command_points_available"] = int(delta_info["command_points_available"])
		summary["campaign_completed"] = bool(delta_info["campaign_completed"])
		summary["medic_max"] = director.medic_max_charges
		camp_scene.sync_state(campaign)
		hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
		hud.sync_campaign(campaign)
		var end_boss: VauUnit = null
		if is_instance_valid(director.last_defeated_boss):
			end_boss = director.last_defeated_boss
		elif is_instance_valid(director.active_boss):
			end_boss = director.active_boss
		var boss_just_fell := (end_boss != null and not end_boss.alive)
		_pending_epilogue_after_killcam = false
		if res != "defeat" and boss_just_fell:
			_pending_end_result = res
			_pending_end_summary = summary.duplicate(true)
			_pending_epilogue_after_killcam = (active_battle_id == "3.1")
			hud.set_cutscene_hidden(true)
			cutscene.start_boss_killcam(end_boss.unit_name, {"hero": hero, "boss": end_boss})
		elif res != "defeat" and active_battle_id == "3.1":
			_pending_end_result = res
			_pending_end_summary = summary.duplicate(true)
			hud.set_cutscene_hidden(true)
			cutscene.start_cutscene("epilogue", StoryData.get_epilogue_cutscene(), {"hero": hero, "boss": end_boss})
		else:
			if res != "defeat":
				audio.play_sfx("victory_fanfare", -3.0)
			hud.show_end_summary(res, summary)
	)
	director.boss_intro_requested.connect(_play_boss_intro_cutscene)
	director.duel_lock_requested.connect(func(boss: VauUnit) -> void:
		if not hero.is_mounted and _get_valid_lock_target() == null and is_instance_valid(boss) and boss.alive:
			lock_target = boss
			boss.set_locked_on(true)
			hero.lock_duel_active = true
			hud.show_alert("MODO DUELO FOR HONOR ATIVO! Mova o mouse (Esq/Cima/Dir) · [E/Dir] Parry no clarao · [F] Quebra · [Q] Soltar mira", Color(0.98, 0.88, 0.36))
	)
	cutscene.cutscene_started.connect(func(_cid: String) -> void:
		hit_stop_timer = 0.0
		hero.set_block_held(false)
		hud.set_cutscene_hidden(true)
		_sync_mouse_capture()
	)
	cutscene.cutscene_finished.connect(_on_cutscene_finished)
	cutscene.burst_requested.connect(func(pos: Vector3, col: Color, rad: float) -> void:
		director.spawn_cutscene_burst(pos, col, rad)
	)
	cutscene.shake_requested.connect(func(a: float) -> void: cam_shake = maxf(cam_shake, a))
	director.hit_stop_requested.connect(func(d: float) -> void: hit_stop_timer = minf(0.14, maxf(hit_stop_timer, d)))
	director.camera_shake_requested.connect(func(a: float) -> void:
		cam_shake = maxf(cam_shake, a)
		if a >= 0.42:
			cam_fov_punch = maxf(cam_fov_punch, minf(4.8, a * 5.2))
	)
	director.damage_flash_requested.connect(func(s: float) -> void: hud.trigger_damage_flash(s))
	director.hero_downed_decision.connect(func(info: Dictionary) -> void:
		hero.set_block_held(false)
		_clear_lock_target()
		hud.show_downed_choice(info)
		_sync_mouse_capture()
	)
	director.hero_revived_confirmed.connect(func() -> void:
		is_paused = false
		cursor_free = false
		hud.show_screen("battle")
		_sync_mouse_capture()
	)

	hud.ui_sound_requested.connect(func(sfx: String) -> void: audio.play_sfx(sfx, -8.0))
	hud.revive_chosen.connect(func(choice: String) -> void: director.confirm_revive(choice))
	hud.retreat_chosen.connect(func() -> void: director.confirm_retreat_defeat())
	hud.difficulty_changed.connect(func(mode: String) -> void:
		difficulty_mode = mode
		campaign.difficulty_mode = mode
		campaign.save_to_disk()
		hud.sync_difficulty(difficulty_mode)
		hud.sync_campaign(campaign)
	)
	hud.weapon_preview_selected.connect(func(style: String) -> void:
		last_weapon_style = style
		campaign.weapon_style = style
		campaign.save_to_disk()
		hero.set_weapon_style(style)
		hero.trigger_showcase_flourish()
		audio.play_sfx("ui_equip", -6.0)
		hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
		hud.sync_campaign(campaign)
	)
	hud.hero_rotate_requested.connect(func(step_rad: float) -> void:
		showcase_yaw += step_rad
		audio.play_sfx("ui_click", -10.0)
	)
	hud.weapon_battle_started.connect(func(style: String) -> void:
		last_weapon_style = style
		campaign.weapon_style = style
		campaign.save_to_disk()
		_launch_battle(campaign.selected_battle)
	)
	hud.camp_entered_requested.connect(func(initial_tab: String) -> void:
		_enter_camp(initial_tab)
	)
	hud.new_campaign_requested.connect(func() -> void:
		campaign.delete_save()
		campaign.reset_new_campaign(true)
		last_weapon_style = campaign.weapon_style
		difficulty_mode = campaign.difficulty_mode
		hero.load_mastery(campaign.weapon_mastery)
		if hero.is_mounted:
			hero.toggle_mount()
		hero.set_rank_id(campaign.rank_id)
		hero.set_weapon_style(last_weapon_style)
		camp_scene.sync_state(campaign)
		hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
		hud.sync_difficulty(difficulty_mode)
		hud.sync_campaign(campaign)
		_enter_camp("officers")
		hud.show_camp_feedback("Nova campanha iniciada como Soldado Raso! Escolha sua arma e prepare a marcha.", true)
	)
	hud.camp_tab_changed.connect(func(tab_id: String) -> void:
		camp_camera_view = tab_id
	)
	hud.camp_battle_selected.connect(func(bid: String) -> void:
		campaign.selected_battle = bid
		if campaign.has_saved_progress:
			campaign.save_to_disk()
		hud.sync_campaign(campaign)
	)
	hud.camp_prep_requested.connect(func(prep_id: String) -> void:
		var res := campaign.perform_prep_action(prep_id)
		if bool(res["ok"]):
			hero.load_mastery(campaign.weapon_mastery)
			camp_scene.sync_state(campaign)
			if prep_id == "weapon_spar":
				hero.trigger_showcase_flourish()
				camp_scene.trigger_dummy_hit()
				audio.play_sfx("heavy_hit", -5.0, 1.1)
			elif prep_id == "medic_kit":
				camp_scene.trigger_medic_glow()
				audio.play_sfx("medic", -5.0)
			else:
				audio.play_sfx("morale", -5.0)
			hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
			hud.sync_campaign(campaign)
			hud.show_camp_feedback(str(res["msg"]), true)
		else:
			hud.show_camp_feedback(str(res["msg"]), false)
	)
	hud.camp_delegate_requested.connect(func(task_id: String) -> void:
		var res := campaign.perform_bento_delegation(task_id)
		if bool(res["ok"]):
			var dres: Dictionary = res["result"]
			var ok_roll := bool(res["success"])
			audio.play_sfx("morale" if ok_roll else "ui_click", -5.0)
			camp_scene.sync_state(campaign)
			hud.sync_campaign(campaign)
			hud.show_camp_feedback(str(dres["summary"]), ok_roll)
		else:
			hud.show_camp_feedback(str(res["msg"]), false)
	)
	hud.camp_perk_unlock_requested.connect(func(perk_id: String) -> void:
		var res := campaign.unlock_perk(perk_id)
		if bool(res.get("ok", false)):
			var is_sup := str(res.get("specialization", "")) != ""
			audio.play_sfx("morale" if is_sup else "ui_equip", -5.0)
			camp_scene.sync_state(campaign)
			hud.sync_campaign(campaign)
			hud.show_camp_feedback(str(res.get("msg", "Talento desbloqueado!")), true)
		else:
			audio.play_sfx("ui_click", -8.0, 0.85)
			hud.show_camp_feedback(str(res.get("reason", "Nao foi possivel desbloquear este talento.")), false)
	)
	hud.camp_plan_selected.connect(func(plan_id: String) -> void:
		if campaign.set_pre_battle_plan(plan_id):
			audio.play_sfx("ui_click", -6.0)
			camp_scene.sync_state(campaign)
			hud.sync_campaign(campaign)
			hud.show_camp_feedback("Plano Pre-Batalha selecionado: %s" % campaign.get_pre_battle_plan_label(), true)
	)
	hud.camp_march_requested.connect(func(battle_id: String) -> void:
		hud.show_battle_briefing(battle_id, campaign)
	)
	hud.briefing_march_confirmed.connect(func(battle_id: String) -> void:
		_launch_battle(battle_id)
	)
	hud.mount_button_pressed.connect(func() -> void:
		if director.is_battle_active() and not is_paused and not director.awaiting_revive_choice and not cutscene.is_active():
			_try_toggle_mount()
	)
	hud.prologue_replay_requested.connect(_play_prologue_cutscene)
	hud.skill_slot_pressed.connect(func(slot: int) -> void:
		if not is_paused:
			_try_cast_skill(slot)
	)
	hud.rally_button_pressed.connect(func() -> void:
		if not is_paused:
			director.try_rally_cry()
	)
	hud.formation_requested.connect(func(mode: String) -> void:
		if not is_paused:
			director.set_formation(mode)
	)
	hud.tactical_eye_requested.connect(func() -> void:
		if not is_paused:
			director.toggle_tactical_eye()
			_sync_mouse_capture()
	)
	hud.cursor_toggle_pressed.connect(_toggle_cursor_free)
	hud.pause_requested.connect(_toggle_pause)
	hud.resume_requested.connect(func() -> void: _set_paused(false))
	hud.volume_changed.connect(func(v: float) -> void:
		audio.set_master_volume(v)
		campaign.settings["volume"] = v
		if campaign.has_saved_progress:
			campaign.save_to_disk()
	)
	hud.cam_speed_changed.connect(func(s: float) -> void:
		mouse_sensitivity = clampf(0.0038 * s, 0.0014, 0.0095)
		cam_rot_speed = clampf(1.85 * s, 0.9, 3.6)
		campaign.settings["cam_speed"] = s
		if campaign.has_saved_progress:
			campaign.save_to_disk()
	)
	hud.toggle_greybox_pressed.connect(func(on: bool) -> void:
		terrain.set_greybox_mode(on)
		campaign.settings["greybox"] = on
		if campaign.has_saved_progress:
			campaign.save_to_disk()
		hud.sync_options(audio.master_volume, audio.muted, mouse_sensitivity / 0.0038, terrain.is_greybox)
	)
	hud.toggle_mute_pressed.connect(func() -> void:
		audio.set_muted(not audio.muted)
		campaign.settings["muted"] = audio.muted
		if campaign.has_saved_progress:
			campaign.save_to_disk()
		hud.sync_options(audio.master_volume, audio.muted, mouse_sensitivity / 0.0038, terrain.is_greybox)
	)
	hud.return_menu_pressed.connect(func() -> void: _return_to_front("main_menu"))
	hud.open_armory_from_end_pressed.connect(func() -> void: _enter_camp("armory"))
	hud.return_camp_from_end_pressed.connect(func() -> void: _enter_camp("officers"))
	hud.retry_pressed.connect(func() -> void:
		_launch_battle(active_battle_id)
	)
	hud.quit_requested.connect(func() -> void: get_tree().quit(0))


func _launch_battle(battle_id := "1.1") -> void:
	active_battle_id = battle_id if battle_id in StoryData.BATTLE_ORDER else "1.1"
	_pending_end_result = ""
	_pending_end_summary.clear()
	_pending_epilogue_after_killcam = false
	is_paused = false
	cursor_free = false
	_clear_lock_target()
	camp_scene.set_camp_visible(false)
	terrain.set_active_map(active_battle_id)
	backdrop.set_map_mode(active_battle_id)
	_apply_map_atmosphere(active_battle_id)
	hero.load_mastery(campaign.weapon_mastery)
	hero.set_rank_id(campaign.rank_id)
	cam_yaw = 0.0
	cam_pitch = 0.22
	camera.fov = 50.0
	var bonuses := campaign.get_battle_bonuses()
	director.start_battle(last_weapon_style, difficulty_mode, bonuses, active_battle_id)
	if not autotest_mode:
		var open_script := StoryData.get_battle_opening_cutscene(active_battle_id)
		if not open_script.is_empty():
			var open_boss: VauUnit = director.active_boss if is_instance_valid(director.active_boss) else null
			cutscene.start_cutscene("open_" + active_battle_id, open_script, {"hero": hero, "boss": open_boss})
	_sync_mouse_capture()


func _play_prologue_cutscene() -> void:
	campaign.prologue_seen = true
	if campaign.has_saved_progress:
		campaign.save_to_disk()
	cutscene.start_cutscene("prologue", StoryData.get_prologue_cutscene(), {"hero": hero})


func _play_boss_intro_cutscene(boss: Variant) -> void:
	if not is_instance_valid(boss) or not (boss is VauUnit):
		return
	var bu := boss as VauUnit
	if director.tactical_eye_active:
		director.tactical_eye_active = false
		director.tactical_eye_timer = 0.0
	cutscene.start_boss_intro(bu.role, {"hero": hero, "boss": bu})


func _on_cutscene_finished(cid: String) -> void:
	if cid == "boss_killcam" and _pending_epilogue_after_killcam and not _pending_end_result.is_empty():
		_pending_epilogue_after_killcam = false
		var end_boss: VauUnit = director.last_defeated_boss if is_instance_valid(director.last_defeated_boss) else null
		cutscene.start_cutscene("epilogue", StoryData.get_epilogue_cutscene(), {"hero": hero, "boss": end_boss})
		return
	hud.set_cutscene_hidden(false)
	if not _pending_end_result.is_empty() and cid in ["epilogue", "boss_killcam"]:
		var r := _pending_end_result
		var s := _pending_end_summary.duplicate(true)
		_pending_end_result = ""
		_pending_end_summary.clear()
		_pending_epilogue_after_killcam = false
		hud.show_end_summary(r, s)
	elif director.is_battle_active():
		hud.show_screen("battle")
		camera.fov = 50.0
	_sync_mouse_capture()


func _enter_camp(initial_tab := "officers") -> void:
	is_paused = false
	cursor_free = false
	_clear_lock_target()
	audio.battle_active = false
	director.state = "menu"
	director.clear_entities()
	terrain.set_active_map("1.1")
	backdrop.set_map_mode("1.1")
	_apply_map_atmosphere("1.1")
	if hero.is_mounted:
		hero.toggle_mount()
	hero.set_rank_id(campaign.rank_id)
	camp_scene.sync_state(campaign)
	camp_scene.set_camp_visible(true)
	_enter_showcase_pose(false)
	camp_camera_view = initial_tab
	hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
	hud.sync_campaign(campaign)
	hud.show_camp_feedback("", true)
	hud.set_camp_tab(initial_tab, false)
	hud.show_screen("camp")
	if not campaign.prologue_seen and not autotest_mode:
		_play_prologue_cutscene()
	_sync_mouse_capture()


func _try_toggle_mount() -> void:
	if not hero.toggle_mount():
		if not hero.has_horse_unlocked:
			hud.show_alert("Cavalo de Guerra [H] libera na patente de Capitao (100)!", Color(1.0, 0.76, 0.30))
	else:
		audio.play_sfx("horse_mount" if hero.is_mounted else "ui_click", -5.0)


func _get_mastery_snapshot() -> Dictionary:
	return {
		"sword_shield": hero.get_mastery_level("sword_shield"),
		"halberd": hero.get_mastery_level("halberd"),
		"greatsword": hero.get_mastery_level("greatsword"),
	}


func _enter_showcase_pose(snap_camera := false) -> void:
	showcase_yaw = PI - 0.72
	hero.set_weapon_style(last_weapon_style)
	hero.prepare_showcase(SHOWCASE_POS, showcase_yaw)
	camera.fov = 48.0
	if snap_camera:
		var h := VauTerrain.get_height(SHOWCASE_POS.x, SHOWCASE_POS.z)
		camera.global_position = Vector3(9.6, h + 2.35, 32.8)
		camera.look_at(Vector3(10.95, h + 1.32, 25.5), Vector3.UP)


func _get_valid_lock_target() -> VauUnit:
	if not is_instance_valid(lock_target) or not lock_target.alive:
		lock_target = null
		return null
	return lock_target


func _get_attack_aim_target() -> VauUnit:
	var lt := _get_valid_lock_target()
	if lt != null:
		return lt
	# Assistencia suave de mira em combate livre: evita golpes frustrantes no vento!
	var cam_fwd := -camera.global_transform.basis.z
	cam_fwd.y = 0.0
	cam_fwd = cam_fwd.normalized() if cam_fwd.length() > 0.05 else hero.forward_dir
	var best: VauUnit = null
	var best_score := 999.0
	for e in director.enemies:
		if not is_instance_valid(e) or not e.alive or e.hidden_in_woods:
			continue
		var diff := e.global_position - hero.global_position
		diff.y = 0.0
		var d := diff.length()
		if d > 5.4:
			continue
		var dot := cam_fwd.dot(diff.normalized()) if d > 0.05 else 1.0
		if dot < -0.15 and d > 2.2:
			continue
		var score := d - dot * 2.2
		if score < best_score:
			best_score = score
			best = e
	return best


func _clear_lock_target() -> void:
	if is_instance_valid(lock_target):
		lock_target.set_locked_on(false)
	lock_target = null


func _toggle_lock_on() -> void:
	if not director.is_battle_active() or is_paused:
		return
	if _get_valid_lock_target() != null:
		_clear_lock_target()
		audio.play_sfx("ui_click", -10.0, 0.85)
		return
	var cam_fwd := -camera.global_transform.basis.z
	cam_fwd.y = 0.0
	cam_fwd = cam_fwd.normalized() if cam_fwd.length() > 0.05 else Vector3(0.0, 0.0, -1.0)
	var cand := director.find_lock_target(cam_fwd, null)
	if cand:
		lock_target = cand
		lock_target.set_locked_on(true)
		audio.play_sfx("ui_click", -8.0, 1.3)


func _try_cast_skill(slot: int) -> void:
	if not director.is_battle_active() or is_paused:
		return
	if not hero.try_skill(slot, _get_valid_lock_target()):
		var prof := hero.get_weapon_profile()
		var sk: Dictionary = prof["skills"][slot]
		var cd := hero.skill_cooldowns[slot]
		if cd > 0.05:
			hud.show_alert("Skill [%d] %s em recarga (%.1fs)" % [slot + 1, str(sk["name"]), cd], Color(1.0, 0.72, 0.30))
		else:
			hud.show_alert("Skill [%d] %s exige %d de Impeto!" % [slot + 1, str(sk["name"]), int(sk["cost"])], Color(1.0, 0.72, 0.30))


func _sync_mouse_capture() -> void:
	hud.set_cursor_free_indicator(cursor_free or director.tactical_eye_active)
	if autotest_mode or (cutscene != null and cutscene.is_active()):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if director.is_battle_active() and not is_paused and not cursor_free and not director.awaiting_revive_choice and not director.tactical_eye_active:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _toggle_cursor_free() -> void:
	if not director.is_battle_active() or is_paused or director.awaiting_revive_choice:
		return
	cursor_free = not cursor_free
	if cursor_free:
		hero.set_block_held(false)
	_sync_mouse_capture()


func _return_to_front(target_screen: String) -> void:
	is_paused = false
	cursor_free = false
	_clear_lock_target()
	audio.battle_active = false
	director.state = "menu"
	director.clear_entities()
	terrain.set_active_map("1.1")
	backdrop.set_map_mode("1.1")
	_apply_map_atmosphere("1.1")
	if hero.is_mounted:
		hero.toggle_mount()
	hero.set_rank_id(campaign.rank_id)
	camp_scene.sync_state(campaign)
	camp_scene.set_camp_visible(true)
	camp_camera_view = "overview"
	_enter_showcase_pose(false)
	hud.sync_armory_weapon(last_weapon_style, _get_mastery_snapshot())
	hud.sync_campaign(campaign)
	hud.show_screen(target_screen)
	_sync_mouse_capture()


func _toggle_pause() -> void:
	if director.is_battle_active():
		_set_paused(not is_paused)


func _set_paused(paused: bool) -> void:
	if not director.is_battle_active():
		return
	is_paused = paused
	audio.battle_active = not paused
	if paused:
		hero.set_block_held(false)
		hud.show_screen("paused")
	else:
		hud.show_screen("battle")
	_sync_mouse_capture()


func _input(event: InputEvent) -> void:
	if cutscene != null and cutscene.is_active():
		if event is InputEventKey and event.pressed and not event.echo:
			var ckc := (event as InputEventKey).keycode
			if ckc == KEY_ESCAPE:
				cutscene.skip_all()
				get_viewport().set_input_as_handled()
			elif ckc in [KEY_SPACE, KEY_ENTER, KEY_E]:
				cutscene.advance_beat()
				get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			# Deixa o botao PULAR receber o clique se estiver sobre ele
			if not cutscene.btn_skip.get_global_rect().has_point((event as InputEventMouseButton).position):
				cutscene.advance_beat()
				get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if director.is_battle_active() and not is_paused and not director.awaiting_revive_choice and (kc == KEY_TAB or kc == KEY_ALT):
			_toggle_cursor_free()
			get_viewport().set_input_as_handled()
			return

	# Controle da camera pelo mouse (livre) OU Guarda em 3 Direcoes estilo For Honor (quando mira travada [Q]!)
	if event is InputEventMouseMotion and director.is_battle_active() and not is_paused and not cursor_free and not director.awaiting_revive_choice and not director.tactical_eye_active and not autotest_mode:
		var mm := event as InputEventMouseMotion
		if _get_valid_lock_target() != null and not hero.is_mounted:
			var switched := hero.shift_stance_from_mouse(mm.relative)
			if not switched.is_empty():
				audio.play_sfx("ui_click", -14.0, 1.32 if switched == "top" else 1.12)
		else:
			cam_yaw -= mm.relative.x * mouse_sensitivity
			cam_pitch = clampf(cam_pitch + mm.relative.y * mouse_sensitivity * 0.65, 0.06, 0.56)


func _unhandled_input(event: InputEvent) -> void:
	if cutscene != null and cutscene.is_active():
		return
	if event is InputEventKey:
		var ek := event as InputEventKey
		var kc := ek.keycode

		# Soltar tecla E / K dispara o Ataque Forte (toque rapido ou carregado)
		if not ek.pressed and director.is_battle_active() and not is_paused:
			if kc == KEY_E or kc == KEY_K:
				if hero.charging_heavy:
					hero.release_heavy_attack(_get_attack_aim_target())
				return

		if ek.pressed and not ek.echo:
			if kc == KEY_ESCAPE:
				if director.is_battle_active() and not director.awaiting_revive_choice:
					if hud.current_screen in ["controls", "options"]:
						hud.go_back()
					else:
						_toggle_pause()
				elif hud.current_screen in ["armory", "camp", "briefing", "controls", "options"]:
					hud.go_back()
			elif kc == KEY_M:
				audio.set_muted(not audio.muted)
				hud.sync_options(audio.master_volume, audio.muted, mouse_sensitivity / 0.0038, terrain.is_greybox)
			elif kc == KEY_F9:
				terrain.set_greybox_mode(not terrain.is_greybox)
				hud.sync_options(audio.master_volume, audio.muted, mouse_sensitivity / 0.0038, terrain.is_greybox)
			elif director.is_battle_active() and not is_paused and not director.awaiting_revive_choice:
				if kc == KEY_J:
					hero.try_light_attack(_get_attack_aim_target())
				elif kc == KEY_E or kc == KEY_K:
					if not hero.try_directional_parry(_get_valid_lock_target()):
						hero.begin_heavy_charge()
				elif kc == KEY_F:
					hero.try_guard_break(_get_attack_aim_target())
				elif kc == KEY_G:
					director.toggle_squad_focus_order(_get_valid_lock_target())
				elif kc == KEY_Q:
					_toggle_lock_on()
				elif kc == KEY_1:
					_try_cast_skill(0)
				elif kc == KEY_2:
					_try_cast_skill(1)
				elif kc == KEY_3:
					_try_cast_skill(2)
				elif kc == KEY_R:
					director.try_rally_cry()
				elif kc == KEY_Z:
					director.set_formation("wedge")
				elif kc == KEY_X:
					director.set_formation("shieldwall")
				elif kc == KEY_C:
					director.set_formation("pincer")
				elif kc == KEY_V:
					director.toggle_tactical_eye()
					_sync_mouse_capture()
				elif kc == KEY_H:
					_try_toggle_mount()
				elif kc == KEY_SPACE:
					if hero.try_dash(_read_move_input(), cam_yaw, _get_valid_lock_target()):
						audio.play_sfx("dash", -6.0)

	if event is InputEventMouseButton and director.is_battle_active() and not is_paused and not director.awaiting_revive_choice:
		var mb := event as InputEventMouseButton
		if director.tactical_eye_active:
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				_handle_tactical_ground_click(mb.position)
			return
		if not cursor_free:
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				hero.try_light_attack(_get_attack_aim_target())
			elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
				if hero.can_feint():
					hero.try_feint()
				else:
					hero.try_directional_parry(_get_valid_lock_target())
			elif mb.button_index == MOUSE_BUTTON_MIDDLE and mb.pressed:
				if _get_valid_lock_target() != null and not hero.is_mounted:
					hero.try_guard_break(_get_valid_lock_target())
				else:
					_toggle_lock_on()
			elif mb.button_index == MOUSE_BUTTON_XBUTTON1:
				if mb.pressed:
					if not hero.try_directional_parry(_get_valid_lock_target()):
						hero.begin_heavy_charge()
				elif hero.charging_heavy:
					hero.release_heavy_attack(_get_attack_aim_target())


func _handle_tactical_ground_click(screen_pos: Vector2) -> void:
	var ray_orig := camera.project_ray_origin(screen_pos)
	var ray_dir := camera.project_ray_normal(screen_pos)
	if absf(ray_dir.y) < 0.05:
		return
	var plane_y := VauTerrain.get_height(hero.global_position.x, hero.global_position.z)
	var t := (plane_y - ray_orig.y) / ray_dir.y
	if t > 0.0 and t < 160.0:
		var hit := ray_orig + ray_dir * t
		director.issue_squad_order(hit)


func _read_move_input() -> Vector2:
	var ix := 0.0
	var iy := 0.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		ix += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		ix -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		iy += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		iy -= 1.0
	var v := Vector2(ix, iy)
	return v.normalized() if v.length() > 1.0 else v


func _process(delta: float) -> void:
	var safe_dt := minf(delta, 0.05)
	if autotest_mode:
		_step_autotest(safe_dt)

	if cutscene != null and cutscene.is_active():
		cutscene.step_cutscene(safe_dt, camera)
		if director.is_battle_active() or director.state == "ended":
			director.step_fx_only(safe_dt, director.state == "ended")
		elif director.state == "menu":
			camp_scene.step_camp(safe_dt)
		return

	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - safe_dt)
		return

	if director.is_battle_active():
		if is_paused or director.awaiting_revive_choice:
			return
		# Limpa Trava de Mira se o alvo morreu, foi liberado ou ficou longe demais
		if not is_instance_valid(lock_target):
			lock_target = null
		elif not lock_target.alive or hero.global_position.distance_to(lock_target.global_position) > 26.0:
			_clear_lock_target()

		var valid_lock := _get_valid_lock_target()
		var was_eye := director.tactical_eye_active
		var sim_dt := safe_dt * 0.24 if was_eye else safe_dt

		if not autotest_mode:
			var want_block := (not cursor_free and not was_eye and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)) or Input.is_key_pressed(KEY_SHIFT)
			hero.set_block_held(want_block)
			hero.step_control(sim_dt, Vector2.ZERO if was_eye else _read_move_input(), cam_yaw, valid_lock)
		else:
			hero.step_control(sim_dt, Vector2.ZERO, cam_yaw, valid_lock)

		director.step_battle(sim_dt, valid_lock, safe_dt)
		if was_eye and not director.tactical_eye_active:
			_sync_mouse_capture()
		_update_battle_camera(safe_dt)
		if valid_lock != null and hero.lock_duel_active and not director.tactical_eye_active:
			# Ancora discreta sobre a cintura/costas do heroi (estilo For Honor), deixando o inimigo 100% livre!
			var cam_right := camera.global_transform.basis.x
			cam_right.y = 0.0
			cam_right = cam_right.normalized() if cam_right.length() > 0.01 else Vector3.RIGHT
			var world_anchor := hero.global_position + Vector3(0.0, 1.12, 0.0) + cam_right * 0.22
			if not camera.is_position_behind(world_anchor):
				var vp_pos := camera.unproject_position(world_anchor)
				hud.set_for_honor_screen_pos(vp_pos, true)
			else:
				hud.set_for_honor_screen_pos(Vector2.ZERO, false)
		else:
			hud.set_for_honor_screen_pos(Vector2.ZERO, false)
	elif director.state == "menu":
		menu_drift += safe_dt
		var can_rotate := (hud.current_screen == "armory") or (hud.current_screen == "camp" and camp_camera_view == "armory")
		if can_rotate and not autotest_mode:
			if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_LEFT):
				showcase_yaw += safe_dt * 2.1
			if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_RIGHT):
				showcase_yaw -= safe_dt * 2.1
		hero.step_showcase(safe_dt, showcase_yaw)
		camp_scene.step_camp(safe_dt)
		_update_menu_camera(safe_dt)


func _update_menu_camera(delta: float) -> void:
	var view_id := "overview"
	if hud.current_screen == "armory":
		view_id = "armory"
	elif hud.current_screen == "camp":
		view_id = camp_camera_view

	var pose := camp_scene.get_camera_pose(view_id, menu_drift)
	var desired_pos: Vector3 = pose["pos"]
	var desired_look: Vector3 = pose["look"]
	var desired_fov: float = float(pose["fov"])

	var k := clampf(delta * 4.8, 0.0, 1.0)
	camera.global_position = camera.global_position.lerp(desired_pos, k)
	camera.fov = lerpf(camera.fov, desired_fov, k)
	camera.look_at(desired_look, Vector3.UP)


func _update_battle_camera(delta: float) -> void:
	if director.tactical_eye_active:
		# Olhar de General [V]: camera tatica elevada vendo o campo, emboscadas na mata e carrocas!
		var eye_target := hero.global_position + Vector3(0.0, 0.5, -6.0)
		var eye_pos := hero.global_position + Vector3(0.0, 27.0, 18.5)
		camera.global_position = camera.global_position.lerp(eye_pos, clampf(delta * 6.5, 0.0, 1.0))
		camera.fov = lerpf(camera.fov, 60.0, clampf(delta * 6.0, 0.0, 1.0))
		camera.look_at(eye_target, Vector3.UP)
		return

	var valid_lock := _get_valid_lock_target()
	var has_lock := valid_lock != null
	var duel_dist := 4.0
	if has_lock:
		var to_t := valid_lock.global_position - hero.global_position
		to_t.y = 0.0
		duel_dist = to_t.length()
		if duel_dist > 0.3:
			var desired_yaw := atan2(-to_t.x, -to_t.z)
			cam_yaw = lerp_angle(cam_yaw, desired_yaw, clampf(delta * 7.5, 0.0, 1.0))

	# Camera proxima sobre o ombro direito com FOV dinamico (corrida, carga, duelo e punch de impacto)
	cam_fov_punch = lerpf(cam_fov_punch, 0.0, clampf(delta * 9.5, 0.0, 1.0))
	var run_fov_add := clampf((hero.move_velocity.length() - 3.0) * 0.65, 0.0, 3.2) if not has_lock else 0.0
	var charge_fov_sub := hero.get_heavy_charge_ratio() * 4.8
	var desired_fov := (58.0 if hero.is_mounted else (50.0 if has_lock else 55.0)) + run_fov_add - charge_fov_sub + cam_fov_punch
	camera.fov = lerpf(camera.fov, clampf(desired_fov, 44.0, 64.0), clampf(delta * 8.5, 0.0, 1.0))

	var cam_fwd := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw)).normalized()
	var cam_right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw)).normalized()

	var target := hero.global_position + Vector3(0.0, 2.35 if hero.is_mounted else (1.80 if has_lock else 1.88), 0.0)
	var cam_dist := 7.8 if hero.is_mounted else (clampf(5.05 + duel_dist * 0.22, 5.15, 6.55) if has_lock else 6.55)
	var shoulder_shift := 1.05 if hero.is_mounted else (1.85 if has_lock else 1.05)
	var pitch_use := (0.21 if not hero.is_mounted else 0.25) if has_lock else clampf(cam_pitch, 0.08, 0.54)

	var horiz := cos(pitch_use) * cam_dist
	var vert := sin(pitch_use) * cam_dist
	var offset := (-cam_fwd * horiz) + Vector3(0.0, vert, 0.0) + (cam_right * shoulder_shift)
	var desired := target + offset
	desired.y = maxf(desired.y, VauTerrain.get_height(desired.x, desired.z) + 1.05)

	cam_shake = maxf(0.0, cam_shake - delta * 3.4)
	var shake_pow := cam_shake * cam_shake
	var shake := Vector3(randf_range(-1.0, 1.0), randf_range(-0.65, 0.65), randf_range(-0.8, 0.8)) * shake_pow * 0.48

	camera.global_position = camera.global_position.lerp(desired, clampf(delta * 14.0, 0.0, 1.0)) + shake
	var look_pt := target + (cam_right * (shoulder_shift * 0.52)) + (cam_fwd * 5.2)
	if has_lock:
		var enemy_chest := valid_lock.global_position + Vector3(0.0, 2.35 if valid_lock.is_mounted_boss else 1.62, 0.0)
		var hero_side := target + cam_right * 0.65
		look_pt = hero_side.lerp(enemy_chest, 0.76) + cam_right * 0.26
	camera.look_at(look_pt, Vector3.UP)


func _autotest_defeat_active_boss() -> void:
	# Derrota chefe ativo (Dom Henrique ou qualquer boss) para acionar vitoria da 3.1
	var killed_any := false
	for prop in ["dom_henrique", "active_boss", "alferes", "captain_valerio"]:
		var b_ref: Variant = director.get(prop)
		if b_ref is VauUnit and is_instance_valid(b_ref) and (b_ref as VauUnit).alive:
			(b_ref as VauUnit).take_damage(99999.0, hero.global_position, true)
			killed_any = true
	if not killed_any or director.is_battle_active():
		for e in director.enemies:
			if is_instance_valid(e) and e.alive:
				e.take_damage(99999.0, hero.global_position, true)


func _step_autotest(dt: float) -> void:
	autotest_timer += dt
	if autotest_step == 0 and autotest_timer > 0.35:
		# 1) Cutscene do Prologo 3D no Acampamento
		_play_prologue_cutscene()
		autotest_step = 1
	elif autotest_step == 1 and autotest_timer > 1.2:
		_save_shot("01_prologo_3d.png")
		cutscene.skip_all()
		campaign.rank_id = "cabo"
		_launch_battle("1.1")
		# Valida Conquista Dynasty Warriors: General comeca TRAVADO, Setor 1 gera Capitao e ondas Musou!
		var gen_locked_start := (not director.final_general_unlocked) and (director.active_boss == null) and (director.bases_total == 3)
		var b1: Dictionary = director.conquest_bases[1]
		hero.global_position = VauTerrain.clamp_to_map(Vector3(b1["pos"]) + Vector3(0.0, 0.0, 6.0))
		director.step_battle(0.1, null, 0.1)
		var cap_spawned := bool(b1["captain_spawned"]) and is_instance_valid(b1["captain_unit"])
		for _kc in range(18):
			_update_battle_camera(0.08)
		print("CONQUEST_CHECK locked=%s bases=%d reserves=%d cap_spawned=%s" % [str(gen_locked_start), director.bases_total, director.get_total_enemy_reserves(), str(cap_spawned)])
		autotest_step = 15
	elif autotest_step == 15 and autotest_timer > 1.55:
		_save_shot("02a_conquista_setor_capitao.png")
		# Derrota Capitao do Setor 1 e valida captura do setor + destrava General Final!
		var b1b: Dictionary = director.conquest_bases[1]
		if is_instance_valid(b1b["captain_unit"]):
			(b1b["captain_unit"] as VauUnit).take_damage(99999.0, hero.global_position, true)
		director.force_unlock_final_general()
		print("CONQUEST_UNLOCK_CHECK bases=%d/%d caps=%d/%d gen_open=%s boss=%s" % [
			director.bases_captured, director.bases_total, director.captains_defeated, director.captains_total, str(director.final_general_unlocked),
			director.active_boss.unit_name if is_instance_valid(director.active_boss) else "none"
		])
		autotest_step = 2
	elif autotest_step == 2 and autotest_timer > 2.05:
		# Avanca para o beat 2 (Boss Title Card do Alferes Gaspar!)
		cutscene._skip_guard = 0.0
		cutscene.advance_beat()
		autotest_step = 3
	elif autotest_step == 3 and autotest_timer > 2.65:
		_save_shot("02_entrada_gaspar.png")
		cutscene.skip_all()
		# Testa o sistema hibrido For Honor completo contra Alferes Gaspar!
		if is_instance_valid(director.active_boss) and director.active_boss.alive:
			var g := director.active_boss
			hero.global_position = VauTerrain.clamp_to_map(g.global_position + Vector3(0.0, 0.0, 3.6))
			lock_target = g
			g.set_locked_on(true)
			hero.lock_duel_active = true
			hero.step_control(0.02, Vector2.ZERO, cam_yaw, g)
			# 1) Troca de guarda 3 direcoes pelo mouse
			var sw_l := hero.shift_stance_from_mouse(Vector2(-32.0, 0.0))
			hero._stance_switch_cd = 0.0
			var sw_t := hero.shift_stance_from_mouse(Vector2(0.0, -32.0))
			hero._stance_switch_cd = 0.0
			var sw_r := hero.shift_stance_from_mouse(Vector2(32.0, 0.0))
			# 2) Finta atraindo guarda do chefe para "right"
			hero.begin_heavy_charge()
			var feint_ok := hero.try_feint()
			var baited_ok := (g.guard_dir == "right")
			# 3) Simula ataque inimigo vindo da esquerda no clarao branco para capturar a nova camera proxima For Honor!
			hero.set_stance_dir("left")
			g._start_windup(hero, 0.62, false, false, false, false, "left")
			g.windup_timer = 0.24
			director.step_battle(0.01, g, 0.01)
			for _k in range(25):
				_update_battle_camera(0.08)
			var cam_r := camera.global_transform.basis.x
			cam_r.y = 0.0
			cam_r = cam_r.normalized() if cam_r.length() > 0.01 else Vector3.RIGHT
			var w_anc := hero.global_position + Vector3(0.0, 1.22, 0.0) + cam_r * 0.24
			hud.set_for_honor_screen_pos(camera.unproject_position(w_anc), true)
			var cam_d_duel := camera.global_position.distance_to(hero.global_position)
			print("FOR_HONOR_STANCE_CHECK sw=%s/%s/%s feint=%s baited=%s parry_win=%s cam_duel_dist=%.2f" % [sw_l, sw_t, sw_r, str(feint_ok), str(baited_ok), str(g.is_in_parry_window()), cam_d_duel])
		autotest_step = 4
	elif autotest_step == 4 and autotest_timer > 3.10:
		_save_shot("03_for_honor_duelo_camera.png")
		if is_instance_valid(director.active_boss) and director.active_boss.alive:
			var g2 := director.active_boss
			hero.set_stance_dir("right")
			g2._start_windup(hero, 0.62, false, false, false, false, "right")
			g2.windup_timer = 0.22
			var parry_ok := hero.try_directional_parry(g2)
			g2.stagger_timer = 0.0
			hero.attack_cooldown = 0.0
			hero.gb_cooldown = 0.0
			var gb_ok := hero.try_guard_break(g2)
			print("FOR_HONOR_COMBAT_CHECK parry=%s gb=%s boss_staggered=%s" % [str(parry_ok), str(gb_ok), str(g2.stagger_timer > 0.0)])
		# Solta mira para renderizar a camera livre proxima no proximo frame
		_clear_lock_target()
		hero.lock_duel_active = false
		hud.set_for_honor_screen_pos(Vector2.ZERO, false)
		for _k2 in range(20):
			_update_battle_camera(0.08)
		autotest_step = 45
	elif autotest_step == 45 and autotest_timer > 3.35:
		print("CAMERA_FREE_CHECK dist=%.2f fov=%.1f" % [camera.global_position.distance_to(hero.global_position), camera.fov])
		_save_shot("04_camera_livre_esquadrao.png")
		campaign.rank_id = "cabo"
		_launch_battle("1.3")
		# Testa movimento natural livre (gira na direcao do movimento) e recuo tatico em guarda/duelo!
		cam_yaw = 0.0
		hero.set_block_held(true)
		var z_before := hero.global_position.z
		for _i in range(18):
			hero.step_control(0.03, Vector2(0.0, 1.0), cam_yaw, null)
		var back_ok := (hero.global_position.z > z_before + 0.8) and (absf(hero.rotation.y) < 0.08) and (hero._cur_anim_state == "walk_back")
		hero.set_block_held(false)
		print("BACKPEDAL_CHECK ok=%s dz=%.2f yaw=%.3f anim=%s" % [str(back_ok), hero.global_position.z - z_before, hero.rotation.y, hero._cur_anim_state])
		# Reproduz o bug exato da 1.3: libera Capitao Duarte, trava mira, mata ele e espera >2.2s
		director.force_unlock_final_general()
		if cutscene.is_active():
			cutscene.skip_all()
		if is_instance_valid(director.active_boss):
			lock_target = director.active_boss
			lock_target.set_locked_on(true)
			director.active_boss.take_damage(99999.0, hero.global_position, true)
		autotest_step = 5
	elif autotest_step == 5 and autotest_timer > 5.75:
		# Mais de 2.5s apos Duarte morrer e ser queue_free()d: garante 0 erros em _emit_boss_bar e lock_target!
		print("FREED_BOSS_CHECK active_boss_valid=%s lock_valid=%s" % [str(is_instance_valid(director.active_boss)), str(is_instance_valid(lock_target))])
		campaign.rank_id = "coronel"
		campaign.battle_statuses["2.1"] = "promovido"
		campaign.battle_statuses["2.2"] = "promovido"
		campaign.fame = 420
		campaign.save_to_disk()
		# Valida a Batalha 2.3 (Confederacao das Aguas · Baltazar), Conquista, Foco [G] e Execucao For Honor!
		_launch_battle("2.3")
		var mud_center := VauTerrain.is_in_mud(0.0, VauTerrain.get_river_2_3_center_z(0.0))
		var ford_west_dry := not VauTerrain.is_in_mud(-17.0 * VauTerrain.WORLD_SCALE, VauTerrain.get_river_2_3_center_z(-17.0 * VauTerrain.WORLD_SCALE))
		var ford_east_dry := not VauTerrain.is_in_mud(17.0 * VauTerrain.WORLD_SCALE, VauTerrain.get_river_2_3_center_z(17.0 * VauTerrain.WORLD_SCALE))
		director.force_unlock_final_general()
		if cutscene.is_active():
			cutscene.skip_all()
		var focus_ok := director.toggle_squad_focus_order(director.active_boss)
		var baltazar_ok := is_instance_valid(director.active_boss) and director.active_boss.role == "baltazar_aguas"
		# Testa Execucao For Honor em um inimigo comum com golpe forte
		var exec_before := director.executions_landed
		var victim: VauUnit = null
		for en in director.enemies:
			if is_instance_valid(en) and en.alive and not en.is_boss_role():
				victim = en
				break
		if victim != null:
			victim.hp = 10.0
			hero.global_position = victim.global_position + Vector3(0.0, 0.0, 1.8)
			hero.forward_dir = Vector3(0.0, 0.0, -1.0)
			director._on_hero_attack({
				"kind": "heavy",
				"origin": hero.global_position,
				"forward": hero.forward_dir,
				"radius": 3.5,
				"arc_dot": 0.0,
				"damage": 80.0,
				"posture": 30.0,
				"break_guard": true,
				"knockback_mult": 1.0,
				"weapon_style": hero.weapon_style,
				"combo_step": 1,
				"is_mixed_finisher": false,
				"charge_ratio": 0.8,
				"attack_dir": "top",
				"duel_mode": false,
			})
		var exec_ok := director.executions_landed > exec_before
		print("BATTLE_2_3_CHECK baltazar=%s mud_center=%s fords_dry=%s/%s focus_g=%s exec=%s wagons=%d" % [
			str(baltazar_ok), str(mud_center), str(ford_west_dry), str(ford_east_dry), str(focus_ok), str(exec_ok), director.arrow_wagons.size()
		])
		if is_instance_valid(director.active_boss):
			hero.global_position = director.active_boss.global_position + Vector3(0.0, 0.0, 5.2)
			for _k23 in range(18):
				_update_battle_camera(0.08)
		autotest_step = 55
	elif autotest_step == 55 and autotest_timer > 6.1:
		_save_shot("05a_rio_dourado_baltazar.png")
		campaign.battle_statuses["2.3"] = "promovido"
		campaign.save_to_disk()
		_launch_battle("3.1")
		var b31_bases := director.bases_total
		var b31_reserves := director.get_total_enemy_reserves()
		print("BATTLE_3_1_CONQUEST bases=%d reserves=%d gen_locked=%s" % [b31_bases, b31_reserves, str(not director.final_general_unlocked)])
		director.force_unlock_final_general()
		if cutscene.is_active():
			cutscene._skip_guard = 0.0
			cutscene.advance_beat()
		elif is_instance_valid(director.active_boss):
			_play_boss_intro_cutscene(director.active_boss)
			cutscene._skip_guard = 0.0
			cutscene.advance_beat()
		autotest_step = 6
	elif autotest_step == 6 and autotest_timer > 6.75:
		_save_shot("05_entrada_dom_henrique.png")
		cutscene.skip_all()
		_autotest_defeat_active_boss()
		autotest_step = 7
	elif autotest_step == 7 and autotest_timer > 7.35:
		# Verifica que a cutscene boss_fall roda ANTES da tela de vitoria (HUD oculta e nao esta em "ended")
		var killcam_ok := cutscene.is_active() and cutscene.cutscene_id == "boss_killcam" and (not hud.visible) and (hud.current_screen != "ended")
		print("KILLCAM_ORDER_CHECK ok=%s cid=%s hud_vis=%s hud_scr=%s" % [str(killcam_ok), cutscene.cutscene_id, str(hud.visible), hud.current_screen])
		_save_shot("06_chefe_caindo.png")
		cutscene._skip_guard = 0.0
		cutscene.total_elapsed = 2.0
		cutscene.skip_all()
		autotest_step = 8
	elif autotest_step == 8 and autotest_timer > 7.95:
		# Apos boss_killcam na 3.1, entra no Epilogo 3D ainda ocultando a tela de vitoria
		var epi_ok := cutscene.is_active() and cutscene.cutscene_id == "epilogue" and (not hud.visible)
		print("EPILOGUE_CHAIN_CHECK ok=%s cid=%s hud_vis=%s" % [str(epi_ok), cutscene.cutscene_id, str(hud.visible)])
		_save_shot("07_epilogo_3d.png")
		cutscene.skip_all()
		var ended_ok := (not cutscene.is_active()) and hud.visible and (hud.current_screen == "ended")
		print("VICTORY_AFTER_CUTSCENE_CHECK ok=%s hud_vis=%s hud_scr=%s" % [str(ended_ok), str(hud.visible), hud.current_screen])
		var verify := CampaignState.new("user://coroa_autotest_save.json")
		var loaded := verify.load_from_disk()
		print("AUTOTEST_CINEMA_OK loaded=%s rank=%s completed=%s prologue=%s hero_spd=%.1f" % [
			str(loaded),
			verify.rank_id,
			str(verify.campaign_completed),
			str(verify.prologue_seen),
			hero.move_speed,
		])
		verify.delete_save()
		get_tree().quit(0)


func _save_shot(filename: String) -> void:
	if screenshot_dir.is_empty():
		return
	var img := get_viewport().get_texture().get_image()
	if img:
		var path := screenshot_dir.path_join(filename)
		img.save_png(path)
		print("SHOT_SAVED: " + path)

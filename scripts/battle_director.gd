class_name BattleDirector
extends Node3D

## Controlador completo das 6 Batalhas Artesanais de COROA DO PLANALTO (Atos I, II e III):
## - 1.1 O Choque do Vau Seco (Alferes Gaspar · Sertao Vermelho)
## - 1.2 Emboscada na Trilha do Barro (Capitao Valerio · 2 Carrocas · Chuva)
## - 1.3 A Passagem da Colina Vermelha (Capitao Duarte · Estandarte do Topo)
## - 2.1 O Desfiladeiro da Neblina (Marechal Severino · 2 Muralhas · Serra Negra)
## - 2.2 O Cerco da Onca na Mata (Dona Catarina · 3 Postos · Falso Duelo · Chuva)
## - 3.1 A Batalha da Coroa de Ferro (Grao-General Dom Henrique a Cavalo · Costa Alta)
## Integra Cavalo de Guerra [H], Planos Pre-Batalha, Arvore de Comando (Estrategista & Instintivo)
## e audio dinamico de combate.

signal screen_changed(screen_id: String)
signal objective_updated(basic_txt: String, feat_txt: String)
signal alert_triggered(msg: String, col: Color)
signal boss_updated(boss_name: String, hp: float, max_hp: float, posture: float, max_posture: float, staggered: bool, duel_on: bool, visible_flag: bool)
signal stats_updated(data: Dictionary)
signal battle_ended(result_type: String, summary: Dictionary)
signal hero_downed_decision(info: Dictionary)
signal hero_revived_confirmed()
signal hit_stop_requested(duration: float)
signal camera_shake_requested(amount: float)
signal damage_flash_requested(strength: float)
signal boss_intro_requested(boss: VauUnit)
signal duel_lock_requested(boss: VauUnit)

const MEDIC_POS := Vector3(-11.0, 0.0, 22.0)
const MEDIC_POS_1_2 := Vector3(-8.5, 0.0, 27.0)
const MEDIC_POS_1_3 := Vector3(-10.0, 0.0, 27.0)
const MEDIC_POS_2_1 := Vector3(-8.0, 0.0, 27.0)
const MEDIC_POS_2_2 := Vector3(-10.0, 0.0, 27.0)
const MEDIC_POS_2_3 := Vector3(-12.0, 0.0, 26.0)
const MEDIC_POS_3_1 := Vector3(-12.0, 0.0, 28.0)
const WIND_DRIFT := Vector3(3.4, 0.0, 0.0)

var hero: HeroRecruit
var audio: WarAudioSynth
var backdrop: BattleBackdrop

var battle_id := "1.1" # 1.1, 1.2, 1.3, 2.1, 2.2, 3.1
var state := "menu" # menu, phase1_march, phase2_ambush, b12_ambush, b13_hill, b21_gorge, b22_woods, b31_crown, ended
var difficulty_mode := "padrao" # padrao, veterano
var campaign_bonuses: Dictionary = {}
var rank_order := 0
var is_cabo_player := false
var campaign_rank_short := "SOLDADO RASO"
var campaign_fame := 0
var enemy_faction_id := "sertao_vermelho"
var pre_battle_plan := "vanguarda"
var specialization := ""
var enemy_archers_sabotaged := false
var awaiting_revive_choice := false

var allies: Array[VauUnit] = []
var enemies: Array[VauUnit] = []
var sergeant: VauUnit = null
var bento: VauUnit = null
var alferes: VauUnit = null
var captain_valerio: VauUnit = null
var active_boss: VauUnit = null
var last_defeated_boss: VauUnit = null

# Comando de Cabo/Capitao+: Formacoes [Z/X/C] + Olhar de General [V]
var formation_mode := "none" # none, wedge, shieldwall, pincer
var tactical_eye_active := false
var tactical_eye_timer := 0.0
var tactical_eye_duration := 7.5
var tactical_eye_charges := 0
var tactical_eye_max := 0
var squad_order_active := false
var squad_order_pos := Vector3.ZERO
var squad_order_timer := 0.0
var squad_order_marker: MeshInstance3D = null
var squad_focus_target: VauUnit = null
var initial_squad_count := 4

# Entidades de objetivos taticos (Carrocas/Postos 1.2 & 2.2 + Estandarte da Colina 1.3)
var arrow_wagons: Array[Dictionary] = []
var wagons_burned := 0
var outposts_destroyed := 0
var outposts_total := 0
var hill_flag_node: Node3D = null
var hill_flag_pos := Vector3.INF
var hill_flag_hp := 0.0
var hill_flag_max_hp := 240.0
var hill_flag_hp_bg: MeshInstance3D = null
var hill_flag_hp_fill: MeshInstance3D = null
var hill_flag_beacon: MeshInstance3D = null
var hill_flag_captured := false

# Flags de progresso por batalha
var valerio_defeated := false
var b12_reinforce_sent := false
var b11_archers_cleared_bonus := false
var duarte_defeated := false
var b21_line1_broken := false
var b21_line2_broken := false
var severino_defeated := false
var catarina_defeated := false
var baltazar_defeated := false
var henrique_defeated := false
var b31_wave_timer := 26.0
var boss_intro_played := false

# Circulo de Duelo dinamico (GDD Secao 3.3)
var duel_active := false
var duel_center := Vector3.ZERO
var duel_radius := 10.4
var duel_interrupted := false
var duel_boss: VauUnit = null
var duel_invader: VauUnit = null
var duel_invader_extra: VauUnit = null
var duel_interceptor: VauUnit = null
var duel_ring_mesh: MeshInstance3D = null

var morale := 56.0
var medic_charges := 2
var medic_max_charges := 2
var reinforce_timer := 70.0
var phase1_timer := 0.0
var phase1_flank_sent := false
var phase2_wave_timer := 22.0
var battle_elapsed := 0.0
var arrow_timer := 3.8
var rally_order_cd := 0.0
var warcry_supreme_cd := 0.0
var horse_hoof_timer := 0.0
var _last_hero_pos := Vector3.ZERO

var rallied_squad := false
var sergeant_fell_in_combat := false
var gaspar_defeated := false
var kills := 0
var parries_landed := 0
var ripostes_landed := 0
var heavy_hits_landed := 0
var flank_hits_landed := 0
var executions_landed := 0
var skills_used := 0
var medic_used_count := 0

var volleys: Array[Dictionary] = []
var fx_bursts: Array[Dictionary] = []
var fx_sparks: Array[Dictionary] = []
var float_texts: Array[Dictionary] = []


func setup(p_hero: HeroRecruit, p_audio: WarAudioSynth, p_backdrop: BattleBackdrop) -> void:
	hero = p_hero
	audio = p_audio
	backdrop = p_backdrop

	hero.attack_performed.connect(_on_hero_attack)
	hero.skill_performed.connect(_on_hero_skill)
	hero.parry_succeeded.connect(_on_hero_parry)
	hero.block_succeeded.connect(_on_hero_block)
	hero.guard_broken.connect(_on_hero_guard_broken)
	hero.feint_performed.connect(_on_hero_feint)
	hero.guard_break_performed.connect(_on_hero_guard_break)
	hero.counter_gb_succeeded.connect(_on_hero_counter_gb)
	hero.brace_counter_triggered.connect(_on_hero_brace_counter)
	hero.charge_full_reached.connect(func() -> void: audio.play_sfx("charge_ready", -5.0))
	hero.hero_downed.connect(_on_hero_downed)
	hero.horse_trample_hit.connect(_on_hero_horse_trample)
	hero.mount_toggled.connect(_on_hero_mount_toggled)


func is_battle_active() -> bool:
	return state in [
		"phase1_march",
		"phase2_ambush",
		"b12_ambush",
		"b13_hill",
		"b21_gorge",
		"b22_woods",
		"b23_river",
		"b31_crown",
	]


func get_medic_pos() -> Vector3:
	match battle_id:
		"1.2":
			return MEDIC_POS_1_2
		"1.3":
			return MEDIC_POS_1_3
		"2.1":
			return MEDIC_POS_2_1
		"2.2":
			return MEDIC_POS_2_2
		"2.3":
			return MEDIC_POS_2_3
		"3.1":
			return MEDIC_POS_3_1
		_:
			return MEDIC_POS


func clear_entities() -> void:
	if audio:
		audio.set_rain_active(false)
		audio.set_combat_intensity(0.0)
	for a in allies:
		if is_instance_valid(a):
			a.queue_free()
	allies.clear()
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for w in arrow_wagons:
		if is_instance_valid(w["root"]):
			w["root"].queue_free()
	arrow_wagons.clear()
	if hill_flag_node and is_instance_valid(hill_flag_node):
		hill_flag_node.queue_free()
	hill_flag_node = null
	hill_flag_pos = Vector3.INF
	hill_flag_hp = 0.0
	hill_flag_hp_bg = null
	hill_flag_hp_fill = null
	hill_flag_beacon = null
	hill_flag_captured = false
	for v in volleys:
		if is_instance_valid(v["ring"]):
			v["ring"].queue_free()
		if is_instance_valid(v["shafts"]):
			v["shafts"].queue_free()
	volleys.clear()
	for fx in fx_bursts:
		if is_instance_valid(fx["node"]):
			fx["node"].queue_free()
	fx_bursts.clear()
	for sp in fx_sparks:
		if is_instance_valid(sp["node"]):
			sp["node"].queue_free()
	fx_sparks.clear()
	for ft in float_texts:
		if is_instance_valid(ft["node"]):
			ft["node"].queue_free()
	float_texts.clear()
	if duel_ring_mesh and is_instance_valid(duel_ring_mesh):
		duel_ring_mesh.queue_free()
	duel_ring_mesh = null
	if squad_order_marker and is_instance_valid(squad_order_marker):
		squad_order_marker.queue_free()
	squad_order_marker = null
	sergeant = null
	bento = null
	alferes = null
	captain_valerio = null
	active_boss = null
	last_defeated_boss = null
	duel_boss = null
	awaiting_revive_choice = false
	duel_active = false
	duel_interrupted = false
	duel_invader = null
	duel_invader_extra = null
	duel_interceptor = null
	tactical_eye_active = false
	tactical_eye_timer = 0.0
	squad_order_active = false
	squad_order_timer = 0.0
	squad_focus_target = null
	outposts_destroyed = 0
	outposts_total = 0
	boss_intro_played = false


func start_battle(weapon_style: String, p_difficulty := "padrao", camp_bonuses: Dictionary = {}, p_battle_id := "1.1") -> void:
	clear_entities()
	battle_id = p_battle_id if p_battle_id in ["1.1", "1.2", "1.3", "2.1", "2.2", "2.3", "3.1"] else "1.1"
	difficulty_mode = p_difficulty
	campaign_bonuses = camp_bonuses.duplicate(true)

	var bdata := StoryData.get_battle(battle_id)
	enemy_faction_id = str(bdata.get("enemy_faction", "sertao_vermelho"))

	var rank_id := str(camp_bonuses.get("rank_id", "recruta"))
	rank_order = int(camp_bonuses.get("rank_order", StoryData.get_rank_order(rank_id)))
	is_cabo_player = rank_order >= 1
	campaign_rank_short = str(camp_bonuses.get("rank_short", StoryData.get_rank(rank_id).get("short", "SOLDADO RASO")))
	campaign_fame = int(camp_bonuses.get("fame", 0))
	pre_battle_plan = str(camp_bonuses.get("pre_battle_plan", "vanguarda"))
	specialization = str(camp_bonuses.get("specialization", ""))
	enemy_archers_sabotaged = bool(camp_bonuses.get("enemy_archers_sabotaged", false))

	var extra_medic := int(camp_bonuses.get("extra_medic_charges", 0))
	var bonus_morale := float(camp_bonuses.get("bonus_morale", 0.0))
	var bonus_impetus := float(camp_bonuses.get("bonus_impetus", 0.0))
	var bonus_stamina := float(camp_bonuses.get("bonus_stamina", 0.0))
	var ally_hp_mult := float(camp_bonuses.get("ally_hp_mult", 1.0))
	var bento_wounded := bool(camp_bonuses.get("bento_wounded", false))
	var sgt_alive_camp := bool(camp_bonuses.get("sergeant_alive_camp", true))

	hero.set_rank_id(rank_id)
	hero.set_weapon_style(weapon_style)
	hero.apply_campaign_bonuses(camp_bonuses)

	var plan_start_form := str(camp_bonuses.get("start_formation", ""))
	if is_cabo_player:
		formation_mode = plan_start_form if plan_start_form in ["wedge", "shieldwall", "pincer"] else "wedge"
	else:
		formation_mode = "none"
	hero.active_formation = formation_mode

	var default_eye := 3 if is_cabo_player else 0
	tactical_eye_max = int(camp_bonuses.get("tactical_eye_charges", default_eye))
	tactical_eye_charges = tactical_eye_max
	tactical_eye_duration = float(camp_bonuses.get("tactical_eye_duration", 7.5))
	tactical_eye_active = false
	tactical_eye_timer = 0.0
	squad_order_active = false
	squad_order_timer = 0.0

	awaiting_revive_choice = false
	var base_morale := 54.0 if difficulty_mode == "veterano" else 58.0
	morale = clampf(base_morale + bonus_morale, 25.0, 100.0)
	medic_max_charges = 2 + maxi(0, extra_medic)
	medic_charges = medic_max_charges
	battle_elapsed = 0.0
	rally_order_cd = 0.0
	warcry_supreme_cd = 0.0
	horse_hoof_timer = 0.0
	rallied_squad = is_cabo_player
	sergeant_fell_in_combat = false
	gaspar_defeated = false
	wagons_burned = 0
	outposts_destroyed = 0
	outposts_total = 0
	boss_intro_played = false
	valerio_defeated = false
	b12_reinforce_sent = false
	b11_archers_cleared_bonus = false
	duarte_defeated = false
	b21_line1_broken = false
	b21_line2_broken = false
	severino_defeated = false
	catarina_defeated = false
	baltazar_defeated = false
	henrique_defeated = false
	boss_intro_played = false
	b31_wave_timer = 32.0
	kills = 0
	parries_landed = 0
	ripostes_landed = 0
	heavy_hits_landed = 0
	flank_hits_landed = 0
	executions_landed = 0
	skills_used = 0
	medic_used_count = 0

	audio.set_rain_active(battle_id in ["1.2", "2.2"])
	audio.set_combat_intensity(0.35)

	match battle_id:
		"1.2":
			_start_battle_1_2(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, sgt_alive_camp, camp_bonuses)
		"1.3":
			_start_battle_1_3(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, sgt_alive_camp, camp_bonuses)
		"2.1":
			_start_battle_2_1(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, sgt_alive_camp, camp_bonuses)
		"2.2":
			_start_battle_2_2(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, sgt_alive_camp, camp_bonuses)
		"2.3":
			_start_battle_2_3(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, sgt_alive_camp, camp_bonuses)
		"3.1":
			_start_battle_3_1(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, sgt_alive_camp, camp_bonuses)
		_:
			_start_battle_1_1(bonus_stamina, bonus_impetus, ally_hp_mult, bento_wounded, camp_bonuses)

	_last_hero_pos = hero.global_position
	initial_squad_count = maxi(1, get_cabo_squad_alive_count())


func _start_battle_1_1(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, camp_bonuses: Dictionary) -> void:
	var start_pos := Vector3(-1.5, 0.0, 15.5)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "phase1_march"
	reinforce_timer = 104.0 if difficulty_mode == "veterano" else 95.0
	phase1_timer = 0.0
	phase1_flank_sent = false
	phase2_wave_timer = 26.0 if difficulty_mode == "veterano" else 32.0
	arrow_timer = 4.4 if difficulty_mode == "veterano" else 5.2

	sergeant = _spawn_unit("sergeant", true, 0, Vector3(0.0, 0.0, 10.5))
	bento = _spawn_unit("bento", true, 1, Vector3(2.8, 0.0, 13.5))
	if is_cabo_player:
		bento.in_cabo_squad = true
		bento.squad_slot = 0
		var v1 := _spawn_unit("squad_veteran", true, 2, Vector3(-3.2, 0.0, 12.2))
		var v2 := _spawn_unit("squad_veteran", true, 3, Vector3(3.4, 0.0, 12.2))
		var v3 := _spawn_unit("squad_veteran", true, 4, Vector3(-4.5, 0.0, 14.5))
		v1.in_cabo_squad = true
		v1.squad_slot = 1
		v2.in_cabo_squad = true
		v2.squad_slot = 2
		v3.in_cabo_squad = true
		v3.squad_slot = 3
	else:
		_spawn_unit("ally_shield", true, 2, Vector3(-3.2, 0.0, 11.8))
		_spawn_unit("ally_shield", true, 3, Vector3(3.2, 0.0, 11.8))
		_spawn_unit("recruit", true, 4, Vector3(-6.2, 0.0, 14.5))
	_spawn_unit("recruit", true, 5, Vector3(6.2, 0.0, 14.8))
	_spawn_unit("recruit", true, 6, Vector3(-3.5, 0.0, 16.8))
	_spawn_unit("recruit", true, 7, Vector3(2.4, 0.0, 17.2))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	_spawn_unit("shield_enemy", false, 0, Vector3(-4.2, 0.0, -9.5))
	_spawn_unit("shield_enemy", false, 1, Vector3(0.0, 0.0, -9.2))
	_spawn_unit("shield_enemy", false, 2, Vector3(4.2, 0.0, -9.5))
	for i in range(5):
		var sx := -11.0 + float(i) * 5.5
		var sz := -11.5 - float(i % 2) * 3.0
		_spawn_unit("scout", false, 3 + i, Vector3(sx, 0.0, sz))

	_spawn_unit("archer", false, 8, Vector3(13.5, 0.0, -22.5))
	_spawn_unit("archer", false, 9, Vector3(18.5, 0.0, -24.0))
	_spawn_unit("archer", false, 10, Vector3(-12.0, 0.0, -22.0))

	audio.battle_active = true
	audio.play_sfx("horn", -5.0)
	screen_changed.emit("battle")
	boss_updated.emit("", 0.0, 1.0, 0.0, 1.0, false, false, false)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · +%d bonus ativos" % camp_notes.size() if not camp_notes.is_empty() else ""
	if is_cabo_player:
		objective_updated.emit(
			"COMANDO DE CABO%s: Use Formacoes [Z/X/C] e Olhar [V] para romper o Vau Seco!" % diff_tag,
			"BONUS DE CABO: Silencie os 3 arqueiros da chapada (+20 Fama) e derrote Gaspar%s" % prep_line
		)
		alert_triggered.emit("ESQUADRAO PRONTO! Use [Z] Cunha, [X] Muralha, [C] Pinca e [V] Olhar de General!", Color(0.98, 0.84, 0.34))
	else:
		objective_updated.emit(
			"BASICO%s: Rompa a parede de escudos no Vau Seco e proteja seus flancos!" % diff_tag,
			"TATICA: [E] quebra escudos · Flanco +35%% dano%s" % prep_line
		)
		var wound_warn := " (Bento entrou ferido — proteja-o!)" if bento_wounded else ""
		alert_triggered.emit("SARGENTO TEODORO: 'PAREDE DE ESCUDOS INIMIGA A FRENTE! NAO DEEM AS COSTAS!'%s" % wound_warn, Color(0.45, 0.85, 1.0))


func _start_battle_1_2(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, sgt_alive_camp: bool, camp_bonuses: Dictionary) -> void:
	var start_pos := Vector3(-4.2, 0.0, 13.5) if is_cabo_player else Vector3(0.5, 0.0, 21.0)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "b12_ambush"
	outposts_total = 2
	reinforce_timer = 106.0 if difficulty_mode == "veterano" else 98.0
	arrow_timer = 3.6 if difficulty_mode == "veterano" else 4.4

	if is_cabo_player:
		bento = _spawn_unit("bento", true, 0, start_pos + Vector3(2.2, 0.0, 1.5))
		bento.in_cabo_squad = true
		bento.squad_slot = 0
		for i in range(3):
			var v := _spawn_unit("squad_veteran", true, 1 + i, start_pos + Vector3(-2.4 + float(i) * 2.2, 0.0, 2.8))
			v.in_cabo_squad = true
			v.squad_slot = 1 + i
		sergeant = _spawn_unit("sergeant", true, 4, Vector3(1.5, 0.0, 18.0))
		sergeant.unit_name = "Sargento Teodoro" if sgt_alive_camp else "Sargento Braga"
		_spawn_unit("ally_shield", true, 5, Vector3(-1.5, 0.0, 19.5))
		_spawn_unit("ally_shield", true, 6, Vector3(4.2, 0.0, 19.5))
		_spawn_unit("recruit", true, 7, Vector3(1.2, 0.0, 22.0))
	else:
		sergeant = _spawn_unit("sergeant", true, 0, Vector3(0.5, 0.0, 16.5))
		sergeant.unit_name = "Sargento Teodoro" if sgt_alive_camp else "Sargento Braga"
		bento = _spawn_unit("bento", true, 1, Vector3(3.2, 0.0, 19.5))
		_spawn_unit("ally_shield", true, 2, Vector3(-2.6, 0.0, 18.0))
		_spawn_unit("ally_shield", true, 3, Vector3(3.4, 0.0, 18.0))
		_spawn_unit("recruit", true, 4, Vector3(-4.0, 0.0, 21.5))
		_spawn_unit("recruit", true, 5, Vector3(4.5, 0.0, 22.0))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	_spawn_arrow_wagon("Carroca Oeste", Vector3(-24.0, 0.0, -4.0))
	_spawn_arrow_wagon("Carroca Leste", Vector3(24.0, 0.0, -14.0))

	_spawn_unit("shield_enemy", false, 0, Vector3(-2.8, 0.0, 3.0))
	_spawn_unit("shield_enemy", false, 1, Vector3(2.8, 0.0, 2.5))
	_spawn_unit("scout", false, 2, Vector3(0.0, 0.0, -1.5))

	var amb_positions := [
		["scout", Vector3(-16.0, 0.0, 4.0)],
		["scout", Vector3(-20.5, 0.0, -2.5)],
		["archer", Vector3(-25.0, 0.0, -8.0)],
		["scout", Vector3(16.5, 0.0, -2.0)],
		["scout", Vector3(21.0, 0.0, -10.5)],
		["archer", Vector3(25.5, 0.0, -17.5)],
	]
	for idx in range(amb_positions.size()):
		var ap: Array = amb_positions[idx]
		var eu := _spawn_unit(str(ap[0]), false, 3 + idx, ap[1])
		eu.hidden_in_woods = true

	captain_valerio = _spawn_unit("captain_strategist", false, 20, Vector3(0.0, 0.0, -28.0))
	active_boss = captain_valerio
	_spawn_unit("shield_enemy", false, 21, Vector3(-3.8, 0.0, -24.5))
	_spawn_unit("shield_enemy", false, 22, Vector3(0.0, 0.0, -24.0))
	_spawn_unit("shield_enemy", false, 23, Vector3(3.8, 0.0, -24.5))
	_spawn_unit("archer", false, 24, Vector3(-7.0, 0.0, -30.5))
	_spawn_unit("archer", false, 25, Vector3(7.0, 0.0, -30.5))

	audio.battle_active = true
	audio.play_sfx("horn", -4.5, 0.85)
	screen_changed.emit("battle")
	boss_updated.emit(
		captain_valerio.unit_name,
		captain_valerio.hp,
		captain_valerio.max_hp,
		captain_valerio.posture,
		captain_valerio.max_posture,
		false,
		false,
		true
	)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · %s" % " | ".join(camp_notes) if not camp_notes.is_empty() else ""
	if is_cabo_player:
		objective_updated.emit(
			"OBRIGACAO DE CABO%s: Destrua as 2 Carrocas de Flechas na mata (0/2) usando [Z/X/C] e Olhar [V]!" % diff_tag,
			"FEITO DE CABO: Quebre a guarda do Capitao Valerio (recusa duelo) com 2+ homens vivos!%s" % prep_line
		)
		alert_triggered.emit("MISSAO DE CABO: Aperte [V] Olhar de General para revelar emboscadas e carrocas na mata! [X] Muralha freia flechas!", Color(0.98, 0.84, 0.34))
	else:
		objective_updated.emit(
			"BASICO (RECRUTA)%s: Sobreviva a emboscada na Trilha do Barro (%ds) sob %s" % [diff_tag, int(ceil(reinforce_timer)), sergeant.unit_name],
			"FEITO EXTRAORDINARIO -> CABO: Queime as 2 Carrocas (0/2) e cace o Capitao Valerio na mata!%s" % prep_line
		)
		alert_triggered.emit("%s: 'EMBOSCADA NA MATA! FLECHAS DOS DOIS LADOS! SEGUREM A TRILHA!'" % sergeant.unit_name.to_upper(), Color(0.45, 0.85, 1.0))


func _start_battle_1_3(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, sgt_alive_camp: bool, camp_bonuses: Dictionary) -> void:
	# BATALHA 1.3: A PASSAGEM DA COLINA VERMELHA (Climax do Ato I — Sertao Vermelho)
	var start_pos := Vector3(0.0, 0.0, 21.5)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "b13_hill"
	reinforce_timer = 128.0 if difficulty_mode == "veterano" else 118.0
	arrow_timer = 3.4 if difficulty_mode == "veterano" else 4.2

	# Forca aliada escala por Patente: Recruta (7), Cabo (10), Capitao+ (10 + Tenente Bento + Cavalo [H])
	sergeant = _spawn_unit("sergeant", true, 0, Vector3(-2.4, 0.0, 17.5))
	sergeant.unit_name = "Sargento Teodoro" if sgt_alive_camp else "Sargento Braga"
	bento = _spawn_unit("bento", true, 1, Vector3(2.8, 0.0, 18.5))
	bento.unit_name = "Tenente Bento" if rank_order >= 2 else "Bento"

	if rank_order == 0:
		_spawn_unit("ally_shield", true, 2, Vector3(-4.5, 0.0, 18.5))
		_spawn_unit("ally_shield", true, 3, Vector3(4.5, 0.0, 18.5))
		_spawn_unit("recruit", true, 4, Vector3(-6.2, 0.0, 21.0))
		_spawn_unit("recruit", true, 5, Vector3(6.2, 0.0, 21.0))
		_spawn_unit("recruit", true, 6, Vector3(0.0, 0.0, 23.0))
	elif rank_order == 1:
		bento.in_cabo_squad = true
		bento.squad_slot = 0
		for i in range(3):
			var sv := _spawn_unit("squad_veteran", true, 2 + i, Vector3(-3.2 + float(i) * 3.2, 0.0, 19.5))
			sv.in_cabo_squad = true
			sv.squad_slot = 1 + i
		_spawn_unit("ally_shield", true, 5, Vector3(-6.5, 0.0, 18.2))
		_spawn_unit("ally_shield", true, 6, Vector3(6.5, 0.0, 18.2))
		_spawn_unit("recruit", true, 7, Vector3(-4.2, 0.0, 22.5))
		_spawn_unit("recruit", true, 8, Vector3(4.2, 0.0, 22.5))
		_spawn_unit("recruit", true, 9, Vector3(0.0, 0.0, 23.8))
	else:
		bento.in_cabo_squad = true
		bento.squad_slot = 0
		for i in range(4):
			var sv := _spawn_unit("squad_veteran", true, 2 + i, Vector3(-4.5 + float(i) * 3.0, 0.0, 19.2))
			sv.in_cabo_squad = true
			sv.squad_slot = 1 + i
		_spawn_unit("ally_shield", true, 6, Vector3(-7.0, 0.0, 17.8))
		_spawn_unit("ally_shield", true, 7, Vector3(7.0, 0.0, 17.8))
		_spawn_unit("recruit", true, 8, Vector3(-4.0, 0.0, 22.8))
		_spawn_unit("recruit", true, 9, Vector3(4.0, 0.0, 22.8))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	# Encosta inferior: parede de escudos (z = 2..-4)
	_spawn_unit("shield_enemy", false, 0, Vector3(-4.5, 0.0, 1.5))
	_spawn_unit("shield_enemy", false, 1, Vector3(0.0, 0.0, 2.0))
	_spawn_unit("shield_enemy", false, 2, Vector3(4.5, 0.0, 1.5))
	_spawn_unit("scout", false, 3, Vector3(-9.0, 0.0, -3.0))
	_spawn_unit("scout", false, 4, Vector3(9.0, 0.0, -3.0))

	# Meio da ladeira: defensores + arqueiros da encosta (z = -12)
	_spawn_unit("shield_enemy", false, 5, Vector3(-3.5, 0.0, -11.5))
	_spawn_unit("shield_enemy", false, 6, Vector3(3.5, 0.0, -11.5))
	_spawn_unit("scout", false, 7, Vector3(-11.0, 0.0, -12.5))
	_spawn_unit("scout", false, 8, Vector3(11.0, 0.0, -12.5))
	_spawn_unit("archer", false, 9, Vector3(-13.5, 0.0, -15.5))
	_spawn_unit("archer", false, 10, Vector3(13.5, 0.0, -15.5))
	_spawn_unit("archer", false, 11, Vector3(0.0, 0.0, -17.0))

	# Cume da Colina Vermelha: Capitao Duarte + guarda do Estandarte (z = -24..-30)
	var duarte := _spawn_unit("captain_duarte", false, 20, Vector3(0.0, 0.0, -26.0))
	active_boss = duarte
	_spawn_unit("shield_enemy", false, 21, Vector3(-4.5, 0.0, -24.5))
	_spawn_unit("shield_enemy", false, 22, Vector3(4.5, 0.0, -24.5))
	_spawn_unit("archer", false, 23, Vector3(-9.5, 0.0, -29.0))
	_spawn_unit("archer", false, 24, Vector3(9.5, 0.0, -29.0))

	_spawn_hill_flag(Vector3(0.0, 0.0, -30.0), "sertao_vermelho")

	audio.battle_active = true
	audio.play_sfx("horn", -3.5, 0.90)
	screen_changed.emit("battle")
	boss_updated.emit(
		duarte.unit_name + " (COLINA VERMELHA)",
		duarte.hp,
		duarte.max_hp,
		duarte.posture,
		duarte.max_posture,
		false,
		false,
		true
	)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var horse_hint := " · [H] Cavalo de Guerra pronto!" if hero.has_horse_unlocked else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · %s" % " | ".join(camp_notes) if not camp_notes.is_empty() else ""
	objective_updated.emit(
		"BASICO%s: Suba a Colina Vermelha sob flechas ate o reforco (%ds) ou tome o Estandarte!%s" % [diff_tag, int(ceil(reinforce_timer)), horse_hint],
		"FEITO EXTRAORDINARIO -> CAPITAO (100): Derrote o Capitao Duarte no cume e tome o Estandarte!%s" % prep_line
	)
	alert_triggered.emit("COLINA VERMELHA! Escudos erguidos na subida — Capitao Duarte guarda o Estandarte do Carcara no cume!", Color(1.0, 0.56, 0.22))


func _start_battle_2_1(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, sgt_alive_camp: bool, camp_bonuses: Dictionary) -> void:
	# BATALHA 2.1: O DESFILADEIRO DA NEBLINA (Ato II — Bastiao da Serra Negra)
	var start_pos := Vector3(0.0, 0.0, 22.0)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "b21_gorge"
	reinforce_timer = 138.0 if difficulty_mode == "veterano" else 128.0
	arrow_timer = 4.4 if difficulty_mode == "veterano" else 5.2

	sergeant = _spawn_unit("sergeant", true, 0, Vector3(-3.0, 0.0, 18.0))
	sergeant.unit_name = "Sargento Teodoro" if sgt_alive_camp else "Sargento Braga"
	bento = _spawn_unit("bento", true, 1, Vector3(3.0, 0.0, 18.5))
	bento.unit_name = "Tenente Bento" if rank_order >= 2 else "Bento"
	if is_cabo_player:
		bento.in_cabo_squad = true
		bento.squad_slot = 0
		var vet_cnt := 4 if rank_order >= 2 else 3
		for i in range(vet_cnt):
			var sv := _spawn_unit("squad_veteran", true, 2 + i, Vector3(-4.2 + float(i) * 2.8, 0.0, 19.8))
			sv.in_cabo_squad = true
			sv.squad_slot = 1 + i
	else:
		_spawn_unit("ally_shield", true, 2, Vector3(-3.5, 0.0, 19.5))
		_spawn_unit("ally_shield", true, 3, Vector3(3.5, 0.0, 19.5))
		_spawn_unit("recruit", true, 4, Vector3(0.0, 0.0, 20.5))

	_spawn_unit("ally_shield", true, 6, Vector3(-6.2, 0.0, 20.2))
	_spawn_unit("ally_shield", true, 7, Vector3(6.2, 0.0, 20.2))
	if rank_order >= 3:
		_spawn_unit("squad_veteran", true, 8, Vector3(-2.0, 0.0, 22.5))
		_spawn_unit("squad_veteran", true, 9, Vector3(2.0, 0.0, 22.5))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	# Linha 1 de bloqueio pesado (z = 6)
	_spawn_unit("shield_enemy", false, 0, Vector3(-5.0, 0.0, 6.0))
	_spawn_unit("shield_enemy", false, 1, Vector3(0.0, 0.0, 6.5))
	_spawn_unit("shield_enemy", false, 2, Vector3(5.0, 0.0, 6.0))
	_spawn_unit("elite_knight", false, 3, Vector3(-2.5, 0.0, 4.0))
	_spawn_unit("heavy_brute", false, 4, Vector3(2.5, 0.0, 4.0))

	# Linha 2 de bloqueio pesado + arqueiros nas rochas (z = -10)
	_spawn_unit("shield_enemy", false, 5, Vector3(-4.8, 0.0, -9.5))
	_spawn_unit("shield_enemy", false, 6, Vector3(4.8, 0.0, -9.5))
	_spawn_unit("elite_knight", false, 7, Vector3(-1.8, 0.0, -10.5))
	_spawn_unit("elite_knight", false, 8, Vector3(1.8, 0.0, -10.5))
	_spawn_unit("heavy_brute", false, 9, Vector3(0.0, 0.0, -12.5))
	_spawn_unit("archer", false, 10, Vector3(-13.5, 0.0, -14.0))
	_spawn_unit("archer", false, 11, Vector3(13.5, 0.0, -14.0))

	# Portao de Pedra: Marechal Severino + guarda de escudos (z = -24)
	var severino := _spawn_unit("marechal_severino", false, 20, Vector3(0.0, 0.0, -24.0))
	active_boss = severino
	_spawn_unit("shield_enemy", false, 21, Vector3(-4.0, 0.0, -21.5))
	_spawn_unit("shield_enemy", false, 22, Vector3(4.0, 0.0, -21.5))
	_spawn_unit("archer", false, 23, Vector3(-8.5, 0.0, -26.5))
	_spawn_unit("archer", false, 24, Vector3(8.5, 0.0, -26.5))

	audio.battle_active = true
	audio.play_sfx("fort_horn", -4.0, 0.92)
	screen_changed.emit("battle")
	boss_updated.emit(
		severino.unit_name + " (ESTRATEGISTA FRIO)",
		severino.hp,
		severino.max_hp,
		severino.posture,
		severino.max_posture,
		false,
		false,
		true
	)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · %s" % " | ".join(camp_notes) if not camp_notes.is_empty() else ""
	objective_updated.emit(
		"BASICO%s: Quebre a primeira linha na neblina e sustente a garganta (%ds)" % [diff_tag, int(ceil(reinforce_timer))],
		"FEITO EXTRAORDINARIO -> MESTRE (1.000): Rompa as 2 muralhas e derrote Marechal Severino mantendo metade do esquadrao!%s" % prep_line
	)
	alert_triggered.emit("DESFILADEIRO DA NEBLINA! Duas muralhas de ferro da Serra Negra a frente — quebre os escudos com [E] e [C] Pinca!", Color(0.68, 0.84, 0.94))


func _start_battle_2_2(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, sgt_alive_camp: bool, camp_bonuses: Dictionary) -> void:
	# BATALHA 2.2: O CERCO DA ONCA NA MATA (Ato II — Irmandade da Mata Fechada)
	var start_pos := Vector3(0.0, 0.0, 21.0)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "b22_woods"
	outposts_total = 3
	reinforce_timer = 144.0 if difficulty_mode == "veterano" else 132.0
	arrow_timer = 3.6 if difficulty_mode == "veterano" else 4.4

	sergeant = _spawn_unit("sergeant", true, 0, Vector3(-2.6, 0.0, 17.5))
	sergeant.unit_name = "Sargento Teodoro" if sgt_alive_camp else "Sargento Braga"
	bento = _spawn_unit("bento", true, 1, Vector3(2.8, 0.0, 18.0))
	bento.unit_name = "Tenente Bento" if rank_order >= 2 else "Bento"
	if is_cabo_player:
		bento.in_cabo_squad = true
		bento.squad_slot = 0
		var vet_cnt := 4 if rank_order >= 2 else 3
		for i in range(vet_cnt):
			var sv := _spawn_unit("squad_veteran", true, 2 + i, Vector3(-4.2 + float(i) * 2.8, 0.0, 19.6))
			sv.in_cabo_squad = true
			sv.squad_slot = 1 + i
	else:
		_spawn_unit("ally_shield", true, 2, Vector3(-3.6, 0.0, 19.2))
		_spawn_unit("ally_shield", true, 3, Vector3(3.6, 0.0, 19.2))
		_spawn_unit("recruit", true, 4, Vector3(0.0, 0.0, 21.5))

	_spawn_unit("ally_shield", true, 6, Vector3(-6.2, 0.0, 20.5))
	_spawn_unit("ally_shield", true, 7, Vector3(6.2, 0.0, 20.5))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	# 3 Postos de Emboscada nas 3 clareiras da mata
	_spawn_arrow_wagon("Posto Oeste", Vector3(-22.0, 0.0, -6.0))
	_spawn_arrow_wagon("Posto Leste", Vector3(22.0, 0.0, -8.0))
	_spawn_arrow_wagon("Posto Norte", Vector3(0.0, 0.0, -25.0))

	# Guarda da trilha central
	_spawn_unit("scout", false, 0, Vector3(-3.0, 0.0, 4.0))
	_spawn_unit("scout", false, 1, Vector3(3.0, 0.0, 4.0))
	_spawn_unit("shield_enemy", false, 2, Vector3(0.0, 0.0, 0.5))

	# Emboscadores ocultos na floresta fechada (revelados ao aproximar ou via [V] Olhar de General!)
	var woods_amb := [
		["scout", Vector3(-16.5, 0.0, 1.5)],
		["heavy_brute", Vector3(-20.0, 0.0, -4.5)],
		["archer", Vector3(-24.5, 0.0, -10.5)],
		["scout", Vector3(16.5, 0.0, -1.0)],
		["heavy_brute", Vector3(20.0, 0.0, -6.5)],
		["archer", Vector3(24.5, 0.0, -12.5)],
		["scout", Vector3(-8.0, 0.0, -17.0)],
		["scout", Vector3(8.0, 0.0, -17.0)],
		["archer", Vector3(-7.0, 0.0, -28.0)],
		["archer", Vector3(7.0, 0.0, -28.0)],
	]
	for idx in range(woods_amb.size()):
		var wa: Array = woods_amb[idx]
		var eu := _spawn_unit(str(wa[0]), false, 3 + idx, wa[1])
		eu.hidden_in_woods = true

	# Dona Catarina da Mata na clareira norte (0, -25)
	var catarina := _spawn_unit("dona_catarina", false, 20, Vector3(0.0, 0.0, -25.0))
	active_boss = catarina

	audio.battle_active = true
	audio.play_sfx("horn", -4.0, 1.08)
	screen_changed.emit("battle")
	boss_updated.emit(
		catarina.unit_name + " (EMBOSCADORA)",
		catarina.hp,
		catarina.max_hp,
		catarina.posture,
		catarina.max_posture,
		false,
		false,
		true
	)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · %s" % " | ".join(camp_notes) if not camp_notes.is_empty() else ""
	objective_updated.emit(
		"BASICO%s: Sobreviva ao cerco na mata fechada (%ds) sob chuva pesada" % [diff_tag, int(ceil(reinforce_timer))],
		"FEITO EXTRAORDINARIO -> GRANDE GENERAL: Destrua os 3 Postos (0/3) e derrote Dona Catarina!%s" % prep_line
	)
	alert_triggered.emit("CERCO DA ONCA NA MATA! Use [V] Olhar de General para revelar emboscadores ocultos e os 3 Postos na floresta!", Color(0.42, 0.94, 0.56))


func _start_battle_2_3(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, sgt_alive_camp: bool, camp_bonuses: Dictionary) -> void:
	# BATALHA 2.3: A TRAVESSIA DO RIO DOURADO (Ato II Climax vs Confederacao das Aguas!)
	var start_pos := Vector3(0.0, 0.0, 21.5)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "b23_river"
	reinforce_timer = 158.0 if difficulty_mode == "veterano" else 148.0
	arrow_timer = 3.6 if difficulty_mode == "veterano" else 4.4

	# Esquadrao e Companhia na margem sul do Rio Dourado
	bento = _spawn_unit("bento", true, 0, Vector3(2.8, 0.0, 19.0))
	bento.unit_name = "Tenente Bento" if rank_order >= 2 else "Bento"
	bento.in_cabo_squad = true
	bento.squad_slot = 0

	if is_cabo_player:
		var vet_cnt := 4 if rank_order >= 3 else 3
		for i in range(vet_cnt):
			var sv := _spawn_unit("squad_veteran", true, 1 + i, Vector3(-4.2 + float(i) * 2.8, 0.0, 19.5))
			sv.in_cabo_squad = true
			sv.squad_slot = 1 + i
	else:
		_spawn_unit("ally_shield", true, 2, Vector3(-3.4, 0.0, 19.0))
		_spawn_unit("ally_shield", true, 3, Vector3(3.4, 0.0, 19.0))
		_spawn_unit("recruit", true, 4, Vector3(0.0, 0.0, 22.0))

	if sgt_alive_camp:
		sergeant = _spawn_unit("sergeant", true, 5, Vector3(-3.2, 0.0, 17.5))
		sergeant.unit_name = "Sargento Teodoro"
	_spawn_unit("ally_shield", true, 6, Vector3(-7.0, 0.0, 18.8))
	_spawn_unit("ally_shield", true, 7, Vector3(7.0, 0.0, 18.8))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	# 2 Barcacas de Suprimento da Confederacao nas cabecas dos 2 vaus de pedra (Oeste e Leste)
	_spawn_arrow_wagon("Barcaca Oeste", Vector3(-17.0, 0.0, -14.5))
	_spawn_arrow_wagon("Barcaca Leste", Vector3(17.0, 0.0, -14.5))

	# Defensores dos 2 vaus (Lanceiros/Escudeiros das Aguas) + Arqueiros atras da correnteza
	_spawn_unit("shield_enemy", false, 0, Vector3(-17.0, 0.0, -8.5))
	_spawn_unit("elite_knight", false, 1, Vector3(-14.5, 0.0, -11.5))
	_spawn_unit("shield_enemy", false, 2, Vector3(17.0, 0.0, -8.5))
	_spawn_unit("elite_knight", false, 3, Vector3(14.5, 0.0, -11.5))
	_spawn_unit("scout", false, 4, Vector3(-6.0, 0.0, -11.0))
	_spawn_unit("scout", false, 5, Vector3(6.0, 0.0, -11.0))
	_spawn_unit("heavy_brute", false, 6, Vector3(0.0, 0.0, -15.5))

	_spawn_unit("archer", false, 7, Vector3(-21.5, 0.0, -17.5))
	_spawn_unit("archer", false, 8, Vector3(-8.5, 0.0, -19.5))
	_spawn_unit("archer", false, 9, Vector3(8.5, 0.0, -19.5))
	_spawn_unit("archer", false, 10, Vector3(21.5, 0.0, -17.5))

	# Chefe: Almirante Baltazar das Aguas (Jacare de Ouro) no cais norte!
	var baltazar := _spawn_unit("baltazar_aguas", false, 20, Vector3(0.0, 0.0, -23.5))
	active_boss = baltazar

	audio.battle_active = true
	audio.play_sfx("horn", -3.5, 0.94)
	screen_changed.emit("battle")
	boss_updated.emit(
		baltazar.unit_name + " (CALCULISTA)",
		baltazar.hp,
		baltazar.max_hp,
		baltazar.posture,
		baltazar.max_posture,
		false,
		false,
		true
	)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · %s" % " | ".join(camp_notes) if not camp_notes.is_empty() else ""
	objective_updated.emit(
		"BASICO%s: Atravesse o Rio Dourado pelos vaus de pedra e segure a margem (%ds)" % [diff_tag, int(ceil(reinforce_timer))],
		"FEITO EXTRAORDINARIO -> GRANDE GENERAL: Incendeie as 2 Barcacas (0/2) e derrote Baltazar das Aguas!%s" % prep_line
	)
	alert_triggered.emit("TRAVESSIA DO RIO DOURADO! Evite a lama no centro: passe pelos vaus Oeste/Leste, queime as 2 Barcacas e use [G] Foco do Esquadrao!", Color(0.24, 0.90, 0.92))


func _start_battle_3_1(bonus_stamina: float, bonus_impetus: float, ally_hp_mult: float, bento_wounded: bool, sgt_alive_camp: bool, camp_bonuses: Dictionary) -> void:
	# BATALHA 3.1: A BATALHA DA COROA DE FERRO (Ato III — Climax Final vs Imperio da Costa Alta!)
	var start_pos := Vector3(0.0, 0.0, 22.5)
	hero.reset_for_battle(start_pos, difficulty_mode, bonus_stamina, bonus_impetus)
	hero.active_formation = formation_mode

	state = "b31_crown"
	reinforce_timer = 185.0
	arrow_timer = 3.8 if difficulty_mode == "veterano" else 4.6
	b31_wave_timer = 30.0 if difficulty_mode == "veterano" else 38.0

	# Exercito Aliado da Coroa (11 aliados!): Tenente Bento + 4 Veteranos + 6 Soldados da Companhia
	bento = _spawn_unit("bento", true, 0, Vector3(2.8, 0.0, 19.5))
	bento.unit_name = "Tenente Bento"
	bento.in_cabo_squad = true
	bento.squad_slot = 0

	for i in range(4):
		var sv := _spawn_unit("squad_veteran", true, 1 + i, Vector3(-4.8 + float(i) * 3.2, 0.0, 20.0))
		sv.in_cabo_squad = true
		sv.squad_slot = 1 + i

	sergeant = _spawn_unit("sergeant", true, 5, Vector3(-3.0, 0.0, 17.5))
	sergeant.unit_name = "Sargento Teodoro" if sgt_alive_camp else "Capitao Braga"
	_spawn_unit("ally_shield", true, 6, Vector3(-7.0, 0.0, 18.2))
	_spawn_unit("ally_shield", true, 7, Vector3(7.0, 0.0, 18.2))
	_spawn_unit("ally_shield", true, 8, Vector3(-10.0, 0.0, 20.5))
	_spawn_unit("recruit", true, 9, Vector3(10.0, 0.0, 20.5))
	_spawn_unit("recruit", true, 10, Vector3(0.0, 0.0, 24.0))

	_apply_ally_camp_modifiers(ally_hp_mult, bento_wounded)
	_apply_pre_battle_plan_positioning(start_pos)

	# Exercito Imperial da Costa Alta: Vanguarda Pesada + Besteiros do Portao + Dom Henrique a Cavalo!
	_spawn_unit("shield_enemy", false, 0, Vector3(-5.5, 0.0, 1.5))
	_spawn_unit("shield_enemy", false, 1, Vector3(0.0, 0.0, 2.0))
	_spawn_unit("shield_enemy", false, 2, Vector3(5.5, 0.0, 1.5))
	_spawn_unit("elite_knight", false, 3, Vector3(-3.5, 0.0, -4.5))
	_spawn_unit("elite_knight", false, 4, Vector3(3.5, 0.0, -4.5))
	_spawn_unit("heavy_brute", false, 5, Vector3(-9.5, 0.0, -5.0))
	_spawn_unit("heavy_brute", false, 6, Vector3(9.5, 0.0, -5.0))

	# Besteiros da muralha / portao da Cidadela
	_spawn_unit("archer", false, 7, Vector3(-14.0, 0.0, -21.0))
	_spawn_unit("archer", false, 8, Vector3(-7.0, 0.0, -24.5))
	_spawn_unit("archer", false, 9, Vector3(7.0, 0.0, -24.5))
	_spawn_unit("archer", false, 10, Vector3(14.0, 0.0, -21.0))

	# Guarda Imperial + Grao-General Dom Henrique (A CAVALO!)
	var henrique := _spawn_unit("dom_henrique", false, 20, Vector3(0.0, 0.0, -24.0))
	active_boss = henrique
	_spawn_unit("elite_knight", false, 21, Vector3(-4.5, 0.0, -20.5))
	_spawn_unit("elite_knight", false, 22, Vector3(4.5, 0.0, -20.5))

	audio.battle_active = true
	audio.play_sfx("fort_horn", -2.5, 0.96)
	camera_shake_requested.emit(0.55)
	screen_changed.emit("battle")
	boss_updated.emit(
		henrique.unit_name + " (COROA DE FERRO)",
		henrique.hp,
		henrique.max_hp,
		henrique.posture,
		henrique.max_posture,
		false,
		false,
		true
	)
	var diff_tag := " [VETERANO]" if difficulty_mode == "veterano" else ""
	var horse_hint := " · Aperte [H] para montar seu Cavalo de Guerra!" if hero.has_horse_unlocked else ""
	var camp_notes: Array = camp_bonuses.get("notes", [])
	var prep_line := " · %s" % " | ".join(camp_notes) if not camp_notes.is_empty() else ""
	objective_updated.emit(
		"BATALHA FINAL%s: Rompa a vanguarda da Costa Alta diante da Fortaleza de Pedra!%s" % [diff_tag, horse_hint],
		"GLORIA SUPREMA: Derrote o Grao-General Dom Henrique a cavalo e unifique o Planalto!%s" % prep_line
	)
	alert_triggered.emit("A BATALHA DA COROA DE FERRO! Grao-General Dom Henrique cavalga diante da Fortaleza — FORJA TEU DESTINO!", Color(0.86, 0.54, 1.0))


func _apply_ally_camp_modifiers(ally_hp_mult: float, bento_wounded: bool) -> void:
	if ally_hp_mult > 1.01:
		for a in allies:
			if is_instance_valid(a):
				a.max_hp = round(a.max_hp * ally_hp_mult)
				a.hp = a.max_hp
	if bento_wounded and bento and is_instance_valid(bento):
		bento.hp = round(bento.max_hp * 0.72)


func _apply_pre_battle_plan_positioning(hero_start: Vector3) -> void:
	if not bool(campaign_bonuses.get("pre_battle_plan_active", false)):
		return
	if pre_battle_plan != "flanco_bento":
		return
	var flank_idx := 0
	for a in allies:
		if is_instance_valid(a) and a.alive and (a == bento or a.in_cabo_squad):
			var fx := -12.5 - float(flank_idx % 2) * 2.4
			var fz := hero_start.z - 6.0 - float(int(flank_idx / 2)) * 2.2
			a.global_position = VauTerrain.clamp_to_map(Vector3(fx, 0.0, fz))
			flank_idx += 1


func _spawn_hill_flag(pos: Vector3, faction_id: String) -> void:
	var p := VauTerrain.clamp_to_map(pos)
	hill_flag_pos = p
	hill_flag_captured = false
	hill_flag_max_hp = 260.0 if difficulty_mode == "veterano" else 210.0
	hill_flag_hp = hill_flag_max_hp

	hill_flag_node = Node3D.new()
	hill_flag_node.position = p
	add_child(hill_flag_node)

	var model := VisualFactory.build_hill_banner_model(faction_id)
	if model:
		hill_flag_node.add_child(model)

	# Barra de integridade do estandarte
	hill_flag_hp_bg = MeshInstance3D.new()
	var hbg := BoxMesh.new()
	hbg.size = Vector3(2.8, 0.22, 0.08)
	hill_flag_hp_bg.mesh = hbg
	hill_flag_hp_bg.material_override = VisualFactory.get_mat("flag_hp_bg", Color(0.08, 0.08, 0.10), 0.9)
	hill_flag_hp_bg.position = Vector3(0.0, 5.4, 0.0)
	hill_flag_node.add_child(hill_flag_hp_bg)

	hill_flag_hp_fill = MeshInstance3D.new()
	var hf := BoxMesh.new()
	hf.size = Vector3(2.7, 0.16, 0.10)
	hill_flag_hp_fill.mesh = hf
	hill_flag_hp_fill.material_override = VisualFactory.get_mat("flag_hp_fill", Color(0.95, 0.26, 0.18), 0.3, 0.0, 0.9)
	hill_flag_hp_bg.add_child(hill_flag_hp_fill)

	# Farol tatico dourado no Olhar de General [V]
	hill_flag_beacon = MeshInstance3D.new()
	var bcyl := CylinderMesh.new()
	bcyl.top_radius = 0.14
	bcyl.bottom_radius = 1.2
	bcyl.height = 11.0
	bcyl.radial_segments = 6
	hill_flag_beacon.mesh = bcyl
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.78, 0.20, 0.80)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.emission_enabled = true
	bmat.emission = Color(1.0, 0.72, 0.16)
	bmat.emission_energy_multiplier = 3.2
	hill_flag_beacon.material_override = bmat
	hill_flag_beacon.position = Vector3(0.0, 6.2, 0.0)
	hill_flag_beacon.visible = false
	hill_flag_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hill_flag_node.add_child(hill_flag_beacon)


func _damage_hill_flag(dmg: float, show_fx := true) -> void:
	if hill_flag_captured or hill_flag_node == null or not is_instance_valid(hill_flag_node):
		return
	hill_flag_hp = maxf(0.0, hill_flag_hp - dmg)
	if hill_flag_hp_fill and is_instance_valid(hill_flag_hp_fill):
		hill_flag_hp_fill.scale.x = maxf(0.01, hill_flag_hp / maxf(1.0, hill_flag_max_hp))
	if show_fx:
		_spawn_burst(hill_flag_pos + Vector3(0.0, 2.2, 0.0), Color(1.0, 0.72, 0.20), 1.8)
		_spawn_float_text(hill_flag_pos + Vector3(0.0, 4.4, 0.0), "-%d" % int(round(dmg)), Color(1.0, 0.80, 0.28), 1.05)
	if hill_flag_hp <= 0.0:
		_capture_hill_flag()


func _capture_hill_flag() -> void:
	if hill_flag_captured:
		return
	hill_flag_captured = true
	hill_flag_hp = 0.0
	if hill_flag_hp_bg and is_instance_valid(hill_flag_hp_bg):
		hill_flag_hp_bg.visible = false
	if hill_flag_beacon and is_instance_valid(hill_flag_beacon):
		hill_flag_beacon.visible = false

	# Substitui o estandarte inimigo pelo estandarte da Coroa do Planalto no cume!
	if hill_flag_node and is_instance_valid(hill_flag_node):
		for ch in hill_flag_node.get_children():
			if ch != hill_flag_hp_bg and ch != hill_flag_beacon:
				ch.queue_free()
		var ally_flag := VisualFactory.build_hill_banner_model("coroa_planalto")
		if ally_flag:
			hill_flag_node.add_child(ally_flag)

	morale = clampf(morale + 28.0, 0.0, 100.0)
	hero.add_impetus(30.0)
	audio.play_sfx("morale", -2.0)
	camera_shake_requested.emit(0.75)
	_spawn_burst(hill_flag_pos + Vector3(0.0, 2.6, 0.0), Color(0.32, 0.78, 1.0), 5.6)
	_spawn_float_text(hill_flag_pos + Vector3(0.0, 5.2, 0.0), "ESTANDARTE DA COLINA TOMADO!", Color(1.0, 0.88, 0.28), 1.5)
	alert_triggered.emit("ESTANDARTE DA COLINA VERMELHA CONQUISTADO! O Gaviao-Real tremula no cume!", Color(0.98, 0.86, 0.32))

	if battle_id == "1.3" and duarte_defeated:
		_finish_battle("promoted" if rank_order < 2 else "cabo_distinction")


func _spawn_arrow_wagon(w_name: String, pos: Vector3) -> void:
	var p := VauTerrain.clamp_to_map(pos)
	var root := Node3D.new()
	root.position = p
	add_child(root)

	var wagon_model := VisualFactory.build_arrow_wagon_model()
	if wagon_model:
		root.add_child(wagon_model)

	# Barra de vida da carroca / posto
	var hp_bg := MeshInstance3D.new()
	var hbg := BoxMesh.new()
	hbg.size = Vector3(2.4, 0.20, 0.08)
	hp_bg.mesh = hbg
	hp_bg.material_override = VisualFactory.get_mat("wag_hp_bg", Color(0.08, 0.08, 0.10), 0.9)
	hp_bg.position = Vector3(0.0, 3.25, 0.0)
	root.add_child(hp_bg)

	var hp_fill := MeshInstance3D.new()
	var hf := BoxMesh.new()
	hf.size = Vector3(2.3, 0.14, 0.10)
	hp_fill.mesh = hf
	hp_fill.material_override = VisualFactory.get_mat("wag_hp_fill", Color(1.0, 0.64, 0.16), 0.3, 0.0, 0.8)
	hp_bg.add_child(hp_fill)

	# Chama (so aparece quando incendiada!)
	var fire_node := Node3D.new()
	fire_node.visible = false
	root.add_child(fire_node)
	for fi in range(3):
		var fl := MeshInstance3D.new()
		var fc := CylinderMesh.new()
		fc.top_radius = 0.08
		fc.bottom_radius = 0.85
		fc.height = 2.6 + float(fi) * 0.5
		fc.radial_segments = 6
		fl.mesh = fc
		fl.material_override = VisualFactory.get_mat("wag_fire_" + str(fi), Color(1.0, 0.50 + float(fi) * 0.16, 0.12), 0.2, 0.0, 3.5)
		fl.position = Vector3(float(fi - 1) * 0.75, 2.2, float((fi % 2) * 2 - 1) * 0.4)
		fire_node.add_child(fl)

	# Farol tatico gigante no Olhar de General [V]
	var beacon := MeshInstance3D.new()
	var bcyl := CylinderMesh.new()
	bcyl.top_radius = 0.12
	bcyl.bottom_radius = 1.05
	bcyl.height = 9.0
	bcyl.radial_segments = 6
	beacon.mesh = bcyl
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.74, 0.18, 0.82)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.emission_enabled = true
	bmat.emission = Color(1.0, 0.70, 0.12)
	bmat.emission_energy_multiplier = 3.0
	beacon.material_override = bmat
	beacon.position = Vector3(0.0, 5.5, 0.0)
	beacon.visible = false
	beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(beacon)

	var max_w_hp := 230.0 if difficulty_mode == "veterano" else 185.0
	arrow_wagons.append({
		"name": w_name,
		"pos": p,
		"root": root,
		"hp": max_w_hp,
		"max_hp": max_w_hp,
		"hp_fill": hp_fill,
		"hp_bg": hp_bg,
		"fire": fire_node,
		"beacon": beacon,
		"burned": false,
	})


func set_formation(mode: String) -> bool:
	if not is_battle_active() or awaiting_revive_choice or not is_cabo_player:
		return false
	if mode not in ["wedge", "shieldwall", "pincer"]:
		return false
	formation_mode = mode
	hero.active_formation = mode
	if mode == "shieldwall":
		audio.play_sfx("shield_wall", -4.5)
	else:
		audio.play_sfx("horn", -5.5, 1.32 if mode == "wedge" else 1.12)

	var label := "CUNHA DE CARGA! (+Dano/+Vel)" if mode == "wedge" else ("MURALHA DE ESCUDOS! (-70% Flechas)" if mode == "shieldwall" else "PINCA NOS FLANCOS! (Cercar Costas)")
	var col := Color(1.0, 0.64, 0.22) if mode == "wedge" else (Color(0.42, 0.88, 1.0) if mode == "shieldwall" else Color(0.54, 0.96, 0.56))

	# Talento Estrategista: Manobra Coordenada (3s -25% dano + 20 Folego ao trocar formacao!)
	if float(campaign_bonuses.get("formation_swap_dr", 0.0)) > 0.0:
		var m_dur := float(campaign_bonuses.get("formation_swap_dr_duration", 3.0))
		var m_stam := float(campaign_bonuses.get("formation_swap_stamina_refund", 20.0))
		hero.trigger_maneuver_buff(m_dur, m_stam)
		_spawn_float_text(hero.global_position + Vector3(0.0, 3.6, 0.0), "MANOBRA! (-25% DANO · +20 FOLEGO)", Color(0.42, 0.94, 1.0), 1.18)

	_spawn_burst(hero.global_position + Vector3(0.0, 1.3, 0.0), col, 3.2)
	_spawn_float_text(hero.global_position + Vector3(0.0, 3.0, 0.0), label, col, 1.25)
	alert_triggered.emit("FORMACAO DO ESQUADRAO: %s" % label, col)
	for a in allies:
		if is_instance_valid(a) and a.alive and a.in_cabo_squad:
			a.order_regroup(1.6)
	return true


func toggle_tactical_eye() -> bool:
	if not is_battle_active() or awaiting_revive_choice or not is_cabo_player:
		return false
	if tactical_eye_active:
		tactical_eye_active = false
		tactical_eye_timer = 0.0
		audio.play_sfx("ui_click", -8.0, 0.85)
		return true
	if tactical_eye_charges <= 0:
		alert_triggered.emit("Olhar de General [V] sem cargas restantes nesta batalha!", Color(1.0, 0.56, 0.24))
		return false
	tactical_eye_charges -= 1
	tactical_eye_active = true
	tactical_eye_timer = tactical_eye_duration
	audio.play_sfx("duel_horn", -5.0, 1.28)

	var reveals_all := bool(campaign_bonuses.get("tactical_eye_reveals_all", false))
	var mark_crit := float(campaign_bonuses.get("tactical_eye_mark_crit_mult", 0.0))
	var mark_dur := float(campaign_bonuses.get("tactical_eye_mark_duration", 10.0))
	var hidden_found := 0
	var marked_cnt := 0

	for e in enemies:
		if is_instance_valid(e) and e.alive:
			if e.hidden_in_woods:
				hidden_found += 1
				if reveals_all:
					e.hidden_in_woods = false
			if reveals_all and mark_crit > 0.0:
				e.apply_tactical_mark(mark_dur, 1.0 + mark_crit)
				marked_cnt += 1

	if reveals_all and marked_cnt > 0:
		_spawn_burst(hero.global_position + Vector3(0.0, 1.5, 0.0), Color(0.32, 0.96, 1.0), 4.6)
		_spawn_float_text(hero.global_position + Vector3(0.0, 3.4, 0.0), "LEITURA DE BRECHA! (+28%% CRIT %ds)" % int(mark_dur), Color(0.36, 0.96, 1.0), 1.35)
		alert_triggered.emit("SUPREMA ESTRATEGISTA: %d inimigos marcados (+28%% dano critico por %.0fs) e todas as emboscadas reveladas!" % [marked_cnt, mark_dur], Color(0.36, 0.96, 1.0))
	else:
		var extra := " · %d emboscadores revelados na mata!" % hidden_found if hidden_found > 0 else ""
		alert_triggered.emit("OLHAR DE GENERAL ATIVO (%.0fs · Restam %d): [Z/X/C] muda formacao · [Clique no chao] envia esquadrao!%s" % [tactical_eye_timer, tactical_eye_charges, extra], Color(0.98, 0.86, 0.36))
	return true


func issue_squad_order(world_pos: Vector3) -> void:
	if not is_battle_active() or not is_cabo_player:
		return
	var p := VauTerrain.clamp_to_map(world_pos)
	squad_order_active = true
	squad_order_pos = p
	squad_order_timer = 13.0
	if not squad_order_marker or not is_instance_valid(squad_order_marker):
		squad_order_marker = MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 1.6
		t.outer_radius = 1.95
		t.rings = 28
		t.ring_segments = 8
		squad_order_marker.mesh = t
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.98, 0.84, 0.28, 0.85)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.emission_enabled = true
		m.emission = Color(1.0, 0.82, 0.22)
		m.emission_energy_multiplier = 2.6
		squad_order_marker.material_override = m
		squad_order_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(squad_order_marker)
	squad_order_marker.visible = true
	squad_order_marker.position = p + Vector3(0.0, 0.22, 0.0)
	audio.play_sfx("morale", -6.0, 1.15)
	_spawn_burst(p + Vector3(0.0, 0.8, 0.0), Color(1.0, 0.86, 0.30), 2.8)
	_spawn_float_text(p + Vector3(0.0, 2.4, 0.0), "AVANCAR AQUI!", Color(1.0, 0.88, 0.34), 1.25)
	for a in allies:
		if is_instance_valid(a) and a.alive and a.in_cabo_squad:
			a.order_regroup(2.8)
	alert_triggered.emit("ESQUADRAO ENVIADO AO PONTO MARCADO! (Aperte [R] para chama-los de volta)", Color(0.98, 0.86, 0.34))


func get_cabo_squad_alive_count() -> int:
	var n := 0
	for a in allies:
		if is_instance_valid(a) and a.alive and a.in_cabo_squad:
			n += 1
	return n


func _spawn_unit(role: String, is_ally: bool, slot: int, pos: Vector3) -> VauUnit:
	var u := VauUnit.new()
	var fac := "coroa_planalto" if is_ally else enemy_faction_id
	u.setup(role, is_ally, slot, difficulty_mode, fac)
	add_child(u)
	u.global_position = VauTerrain.clamp_to_map(pos)
	u.unit_died.connect(_on_unit_died)
	u.posture_broken.connect(_on_unit_posture_broken)
	u.attack_landed.connect(_on_unit_attack_landed)
	u.heavy_slam_impact.connect(_on_heavy_slam)
	u.boss_event.connect(_on_boss_event)
	if is_ally:
		allies.append(u)
	else:
		enemies.append(u)
	return u


func find_lock_target(cam_forward: Vector3, current: VauUnit = null) -> VauUnit:
	var best: VauUnit = null
	var best_score := 999999.0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive or e == current:
			continue
		var diff := e.global_position - hero.global_position
		diff.y = 0.0
		var d := diff.length()
		if d > 24.0:
			continue
		var dot := cam_forward.dot(diff.normalized()) if d > 0.1 else 1.0
		var boss_bonus := -6.5 if e.is_boss_role() else 0.0
		var score := d - dot * 5.0 + boss_bonus
		if score < best_score:
			best_score = score
			best = e
	return best


func _spawn_phase1_flank_wave() -> void:
	if phase1_flank_sent:
		return
	phase1_flank_sent = true
	_spawn_unit("shield_enemy", false, 14, Vector3(-16.5, 0.0, -6.5))
	_spawn_unit("scout", false, 15, Vector3(-18.5, 0.0, -2.5))
	_spawn_unit("scout", false, 16, Vector3(16.5, 0.0, -5.5))
	if difficulty_mode == "veterano":
		_spawn_unit("scout", false, 17, Vector3(-15.0, 0.0, 1.5))
	audio.play_sfx("horn", -4.5, 1.12)
	camera_shake_requested.emit(0.35)
	alert_triggered.emit("REFORCO INIMIGO NOS FLANCOS! Batedores do Sertao tentando fechar o cerco!", Color(1.0, 0.56, 0.22))


func spawn_cutscene_burst(pos: Vector3, col: Color, max_r: float) -> void:
	_spawn_burst(pos, col, max_r)


func step_fx_only(delta: float, step_dying_boss := false) -> void:
	_step_fx(delta)
	_step_float_texts(delta)
	if step_dying_boss:
		if is_instance_valid(last_defeated_boss) and not last_defeated_boss.alive:
			last_defeated_boss.step_death_visual(delta, false)
		elif is_instance_valid(active_boss) and not active_boss.alive:
			active_boss.step_death_visual(delta, false)


func trigger_phase2_ambush() -> void:
	if state != "phase1_march":
		return
	state = "phase2_ambush"

	alferes = _spawn_unit("alferes", false, 20, Vector3(1.0, 0.0, -16.5))
	active_boss = alferes
	_spawn_unit("shield_enemy", false, 21, Vector3(-4.5, 0.0, -18.0))
	_spawn_unit("shield_enemy", false, 22, Vector3(5.5, 0.0, -18.0))
	_spawn_unit("scout", false, 23, Vector3(-9.5, 0.0, -16.5))
	_spawn_unit("scout", false, 24, Vector3(9.5, 0.0, -16.5))
	_spawn_unit("scout", false, 25, Vector3(0.0, 0.0, -21.5))
	_spawn_unit("archer", false, 26, Vector3(15.5, 0.0, -25.0))

	var sgt_alive := sergeant != null and is_instance_valid(sergeant) and sergeant.alive
	morale = clampf(morale - (10.0 if sgt_alive else 18.0), 10.0, 100.0)

	audio.play_sfx("horn", -3.0, 0.78)
	camera_shake_requested.emit(0.85)
	if not boss_intro_played:
		boss_intro_played = true
		boss_intro_requested.emit(alferes)
	if sgt_alive:
		objective_updated.emit(
			"BASICO: Segure a margem ate o reforco (%ds) -> Mantem Soldado Raso" % int(ceil(reinforce_timer)),
			"FEITO EXTRAORDINARIO: Proteja o Sargento Teodoro e venca o DUELO contra o Alferes Gaspar -> CABO (5)!"
		)
		alert_triggered.emit("EMBOSCADA! Alferes Gaspar avanca contra o Sargento Teodoro — intercepte Gaspar para salva-lo!", Color(1.0, 0.56, 0.20))
	else:
		objective_updated.emit(
			"BASICO: Segure a margem ate o reforco (%ds) -> Mantem Soldado Raso" % int(ceil(reinforce_timer)),
			"FEITO EXTRAORDINARIO: Reagrupe o pelotao [R] e venca o DUELO contra o Alferes Gaspar -> CABO (5)!"
		)
		alert_triggered.emit("EMBOSCADA! O Alferes Gaspar chegou ao vau — reagrupe os aliados [R] e encare o oficial!", Color(1.0, 0.42, 0.20))


func _end_duel_circle(reset_interruption := false) -> void:
	duel_active = false
	if duel_ring_mesh and is_instance_valid(duel_ring_mesh):
		duel_ring_mesh.queue_free()
	duel_ring_mesh = null
	duel_boss = null
	duel_invader = null
	duel_invader_extra = null
	duel_interceptor = null
	if reset_interruption:
		duel_interrupted = false


func _activate_duel_circle_for(boss: VauUnit, quote: String, custom_radius := 10.4) -> void:
	if duel_active or not (boss and is_instance_valid(boss) and boss.alive):
		return
	duel_active = true
	duel_boss = boss
	duel_radius = custom_radius
	duel_center = (hero.global_position + boss.global_position) * 0.5
	duel_center.y = VauTerrain.get_height(duel_center.x, duel_center.z)

	duel_ring_mesh = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = duel_radius - 0.18
	torus.outer_radius = duel_radius + 0.18
	torus.rings = 48
	torus.ring_segments = 8
	duel_ring_mesh.mesh = torus
	var dmat := StandardMaterial3D.new()
	var is_imperial := (boss.role == "dom_henrique")
	dmat.albedo_color = Color(0.76, 0.34, 0.96, 0.68) if is_imperial else Color(0.98, 0.72, 0.20, 0.65)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.emission_enabled = true
	dmat.emission = Color(0.86, 0.42, 1.0) if is_imperial else Color(1.0, 0.68, 0.18)
	dmat.emission_energy_multiplier = 2.1
	duel_ring_mesh.material_override = dmat
	duel_ring_mesh.position = duel_center + Vector3(0.0, 0.16, 0.0)
	duel_ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(duel_ring_mesh)

	audio.play_sfx("duel_horn", -2.5)
	camera_shake_requested.emit(0.50)
	_spawn_float_text(boss.global_position + Vector3(0.0, 4.2, 0.0), "CIRCULO DE DUELO!", Color(1.0, 0.82, 0.24), 1.45)
	alert_triggered.emit(quote, Color(0.90, 0.62, 1.0) if is_imperial else Color(1.0, 0.80, 0.28))
	duel_lock_requested.emit(boss)


func _trigger_duel_interruption() -> void:
	if duel_interrupted or not duel_active:
		return
	duel_interrupted = true

	var boss_ref: VauUnit = duel_boss if is_instance_valid(duel_boss) else (active_boss if is_instance_valid(active_boss) else null)
	for e in enemies:
		if is_instance_valid(e) and e.alive and e != boss_ref and e.role != "archer":
			if not duel_invader:
				duel_invader = e
			elif difficulty_mode == "veterano" and not duel_invader_extra:
				duel_invader_extra = e
				break
	if not duel_invader:
		duel_invader = _spawn_unit("shield_enemy", false, 30, duel_center + Vector3(duel_radius + 1.5, 0.0, -2.0))
	if difficulty_mode == "veterano" and not duel_invader_extra:
		duel_invader_extra = _spawn_unit("scout", false, 31, duel_center + Vector3(-duel_radius - 1.5, 0.0, -2.0))

	var sgt_ready := sergeant != null and is_instance_valid(sergeant) and sergeant.alive
	var bento_ready := bento != null and is_instance_valid(bento) and bento.alive and not bento.panicked and (rallied_squad or sgt_ready or is_cabo_player)
	if bento_ready:
		duel_interceptor = bento
	elif sgt_ready:
		duel_interceptor = sergeant

	if duel_interceptor:
		var inter_name := duel_interceptor.unit_name.to_upper()
		_spawn_burst(duel_interceptor.global_position + Vector3(0.0, 1.5, 0.0), Color(0.32, 0.88, 1.0), 2.4)
		_spawn_float_text(duel_interceptor.global_position + Vector3(0.0, 3.2, 0.0), "%s INTERCEPTA!" % inter_name, Color(0.42, 0.94, 1.0), 1.3)
		if duel_invader_extra:
			alert_triggered.emit("TRAICAO VETERANA! 2 guardas invadiram! %s segurou um — vigie suas costas!" % inter_name, Color(1.0, 0.52, 0.24))
		else:
			alert_triggered.emit("TRAICAO! Guarda inimigo invadiu o duelo, mas %s entrou na frente para segura-lo!" % inter_name, Color(0.42, 0.94, 1.0))
	else:
		_spawn_float_text(duel_invader.global_position + Vector3(0.0, 3.1, 0.0), "INVASAO NO DUELO!", Color(1.0, 0.28, 0.20), 1.3)
		alert_triggered.emit("TRAICAO! Guarda inimigo invadiu o duelo! (Reagrupar Bento com [R] teria barrado a invasao!)", Color(1.0, 0.34, 0.22))
	audio.play_sfx("horn", -4.0, 1.15)


func _on_boss_event(unit: VauUnit, event_id: String) -> void:
	if not is_instance_valid(unit):
		return
	if event_id == "enrage":
		audio.play_sfx("duel_horn", -2.0, 1.12)
		camera_shake_requested.emit(0.55)
		_spawn_burst(unit.global_position + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.26, 0.14), 3.8)
		if unit.role == "dom_henrique":
			_spawn_float_text(unit.global_position + Vector3(0.0, 5.0, 0.0), "FURIA IMPERIAL! (COROA DE FERRO)", Color(0.92, 0.52, 1.0), 1.5)
			alert_triggered.emit("GRAO-GENERAL DOM HENRIQUE ENTROU EM FURIA IMPERIAL! Cuidado com a onda de choque montada!", Color(0.92, 0.44, 1.0))
		elif unit.role == "marechal_severino":
			_spawn_float_text(unit.global_position + Vector3(0.0, 4.0, 0.0), "MARTELO DA SERRA!", Color(1.0, 0.42, 0.18), 1.4)
			alert_triggered.emit("MARECHAL SEVERINO ACELERA O RITMO! Cuidado com o impacto sismico da Serra Negra!", Color(1.0, 0.44, 0.20))
		else:
			_spawn_float_text(unit.global_position + Vector3(0.0, 4.0, 0.0), "FURIA MARCIAL! (COMBO x3)", Color(1.0, 0.30, 0.16), 1.4)
			alert_triggered.emit("%s ENTROU EM FURIA MARCIAL! Cuidado com o combo de 3 golpes e fintas!" % unit.unit_name.to_upper(), Color(1.0, 0.34, 0.18))
	elif event_id == "feint":
		audio.play_sfx("dash", -4.5, 1.25)
		_spawn_burst(unit.global_position + Vector3(0.0, 1.3, 0.0), Color(1.0, 0.78, 0.24), 2.0)
		_spawn_float_text(unit.global_position + Vector3(0.0, 3.4, 0.0), "FINTA!", Color(1.0, 0.76, 0.22), 1.2)
	elif event_id == "refuse_duel":
		audio.play_sfx("horn", -4.0, 0.82)
		_spawn_float_text(unit.global_position + Vector3(0.0, 3.8, 0.0), "RECUSA DUELO!", Color(1.0, 0.44, 0.20), 1.35)
		if unit.role == "marechal_severino":
			alert_triggered.emit("MARECHAL SEVERINO: 'Duelo? Minha muralha de escudos decide quem respira!' Quebre os guardas dele primeiro!", Color(0.76, 0.86, 0.96))
		else:
			alert_triggered.emit("CAPITAO VALERIO: 'Duelo? Que tolice! Escudeiros, tranquem-no! Use [C] Pinca ou [E] para furar a parede!'", Color(1.0, 0.52, 0.24))
	elif event_id == "order_surround":
		if _count_non_archers(enemies) < 11:
			var spawn_z := -18.0 if unit.role == "marechal_severino" else -24.0
			var s1 := _spawn_unit("scout", false, 38, Vector3(-16.0, 0.0, spawn_z))
			var s2 := _spawn_unit("scout", false, 39, Vector3(16.0, 0.0, spawn_z))
			s1.hidden_in_woods = false
			s2.hidden_in_woods = false
			audio.play_sfx("horn", -4.5, 1.15)
			_spawn_float_text(unit.global_position + Vector3(0.0, 3.8, 0.0), "CERCANDO!", Color(1.0, 0.36, 0.18), 1.3)
			if unit.role == "marechal_severino":
				alert_triggered.emit("MARECHAL SEVERINO CHAMOU FLANQUEADORES NA NEBLINA! Vigie as laterais do desfiladeiro!", Color(0.84, 0.52, 0.24))
			else:
				alert_triggered.emit("CAPITAO VALERIO ORDENOU CERCO! Batedores saindo da mata pelos dois flancos!", Color(1.0, 0.40, 0.20))
	elif event_id == "catarina_ambush":
		# Falso Duelo de Dona Catarina: chama 2 capitaes emboscadores para romper o circulo!
		_end_duel_circle(false)
		var c1 := _spawn_unit("elite_knight", false, 40, unit.global_position + Vector3(-8.5, 0.0, 2.0))
		var c2 := _spawn_unit("scout", false, 41, unit.global_position + Vector3(8.5, 0.0, 2.0))
		c1.unit_name = "Capitao da Onca"
		c2.unit_name = "Batedor da Onca"
		c1.hidden_in_woods = false
		c2.hidden_in_woods = false
		audio.play_sfx("duel_horn", -2.5, 1.35)
		camera_shake_requested.emit(0.60)
		_spawn_burst(unit.global_position + Vector3(0.0, 1.6, 0.0), Color(0.24, 0.92, 0.42), 4.2)
		_spawn_float_text(unit.global_position + Vector3(0.0, 4.0, 0.0), "FALSO DUELO! EMBOSCADA!", Color(0.32, 1.0, 0.48), 1.45)
		alert_triggered.emit("DONA CATARINA: 'ACHARAM QUE ERA DUELO LIMPO?! CAPITAES DA MATA, FECHEM O BOTE!'", Color(0.32, 0.96, 0.46))
	elif event_id == "baltazar_tide_guard":
		# Calculista: Baltazar chama a Guarda do Jacare de Ouro dos dois flancos do cais!
		var g1 := _spawn_unit("elite_knight", false, 42, unit.global_position + Vector3(-9.0, 0.0, 3.0))
		var g2 := _spawn_unit("shield_enemy", false, 43, unit.global_position + Vector3(9.0, 0.0, 3.0))
		g1.unit_name = "Guarda do Jacare"
		g2.unit_name = "Lanceiro do Cais"
		audio.play_sfx("duel_horn", -2.5, 1.08)
		camera_shake_requested.emit(0.62)
		_spawn_burst(unit.global_position + Vector3(0.0, 1.6, 0.0), Color(0.20, 0.88, 0.90), 4.4)
		_spawn_float_text(unit.global_position + Vector3(0.0, 4.0, 0.0), "GUARDA DO JACARE!", Color(0.28, 0.94, 0.96), 1.45)
		alert_triggered.emit("BALTAZAR DAS AGUAS: 'GUARDA DO JACARE DE OURO! FECHEM O CAIS — USE [G] PARA FOCAR O ESQUADRAO!'", Color(0.24, 0.92, 0.94))


func toggle_squad_focus_order(lock_tgt: VauUnit = null) -> bool:
	if not is_battle_active() or awaiting_revive_choice or not hero.alive:
		return false
	var chosen: VauUnit = lock_tgt if (is_instance_valid(lock_tgt) and lock_tgt.alive) else null
	if squad_focus_target != null and is_instance_valid(squad_focus_target) and squad_focus_target.alive:
		if chosen == null or chosen == squad_focus_target:
			squad_focus_target = null
			audio.play_sfx("ui_click", -6.0, 0.90)
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.7, 0.0), "ESQUADRAO LIVRE", Color(0.76, 0.88, 0.98), 1.05)
			alert_triggered.emit("ORDEM [G]: Foco liberado — esquadrao volta a formacao livre!", Color(0.74, 0.88, 0.98))
			return true
	if chosen == null:
		var best_d := 28.0
		for e in enemies:
			if is_instance_valid(e) and e.alive and not e.hidden_in_woods:
				var d := hero.global_position.distance_to(e.global_position)
				if d < best_d:
					best_d = d
					chosen = e
	if chosen == null:
		alert_triggered.emit("Nenhum alvo proximo para o esquadrao focar! Trave mira [Q] e aperte [G].", Color(0.95, 0.78, 0.36))
		return false
	squad_focus_target = chosen
	squad_order_active = false
	if squad_order_marker and is_instance_valid(squad_order_marker):
		squad_order_marker.visible = false
	audio.play_sfx("horn", -5.5, 1.32)
	_spawn_burst(chosen.global_position + Vector3(0.0, 1.6, 0.0), Color(0.24, 0.94, 0.88), 2.8)
	_spawn_float_text(chosen.global_position + Vector3(0.0, 3.1, 0.0), "FOCO DO ESQUADRAO!", Color(0.32, 0.96, 0.90), 1.25)
	alert_triggered.emit("ORDEM [G]: Esquadrao concentrando ataque em %s! (Aperte [G] de novo para soltar)" % chosen.unit_name.to_upper(), Color(0.32, 0.96, 0.90))
	return true


func _on_hero_horse_trample(origin: Vector3, forward: Vector3, damage: float) -> void:
	if not is_battle_active():
		return
	var hits := 0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var to_e := e.global_position - origin
		to_e.y = 0.0
		var d := to_e.length()
		if d <= 3.6:
			var dot := forward.dot(to_e.normalized()) if d > 0.05 else 1.0
			if dot >= 0.0 or d < 1.8:
				var res := e.take_damage(damage, origin, true, 2.4, hero)
				e.add_posture(38.0)
				e.apply_stagger(0.85)
				_spawn_burst(e.global_position + Vector3(0.0, 1.1, 0.0), Color(0.95, 0.78, 0.42), 2.2)
				_spawn_float_text(e.global_position + Vector3(0.0, 2.7, 0.0), "ATROPELO! %d" % int(round(float(res["dmg"]))), Color(1.0, 0.80, 0.30), 1.18)
				hits += 1

	for w in arrow_wagons:
		if not bool(w["burned"]) and origin.distance_to(Vector3(w["pos"])) <= 4.0:
			_damage_wagon(w, damage * 1.15, true)
			hits += 1

	if hill_flag_node and is_instance_valid(hill_flag_node) and not hill_flag_captured:
		if origin.distance_to(hill_flag_pos) <= 4.0:
			_damage_hill_flag(damage * 1.15, true)
			hits += 1

	if hits > 0:
		audio.play_sfx("horse_hoof", -4.0, randf_range(0.88, 1.04))
		audio.play_sfx("heavy_hit", -5.5, 0.95)
		camera_shake_requested.emit(0.32)
		hero.add_impetus(float(hits) * 6.0)


func _on_hero_mount_toggled(mounted: bool) -> void:
	audio.play_sfx("horse_mount", -4.0, 1.0 if mounted else 0.88)
	var col := Color(1.0, 0.86, 0.32) if mounted else Color(0.68, 0.84, 0.96)
	var tag := "CAVALO DE GUERRA MONTADO! (+Dano · Atropelo)" if mounted else "APEADO! (Combate a pe)"
	_spawn_burst(hero.global_position + Vector3(0.0, 1.2, 0.0), col, 2.6)
	_spawn_float_text(hero.global_position + Vector3(0.0, 3.0, 0.0), "MONTADO!" if mounted else "APEADO!", col, 1.22)
	alert_triggered.emit(tag, col)


func try_rally_cry() -> bool:
	if not is_battle_active() or awaiting_revive_choice or not hero.alive:
		return false

	var is_supreme := bool(campaign_bonuses.get("warcry_supreme", false))

	# 1) Primeiro tenta reagrupar soldados em panico (alcance ilimitado com Grito da Virada!)
	var count_panicked_total := _count_panicked()
	var count_rallied := 0
	for a in allies:
		if is_instance_valid(a) and a.alive and a.panicked:
			if is_supreme or hero.global_position.distance_to(a.global_position) <= 22.0:
				a.set_panicked(false)
				a.order_regroup(4.2)
				count_rallied += 1
				_spawn_burst(a.global_position + Vector3(0.0, 1.8, 0.0), Color(0.32, 0.86, 1.0), 1.8)

	if count_rallied > 0:
		rallied_squad = true
		rally_order_cd = 2.5
		morale = clampf(morale + 38.0, 0.0, 100.0)
		hero.add_impetus(24.0)
		hero.add_stamina(35.0)
		if is_supreme and warcry_supreme_cd <= 0.0:
			_fire_supreme_warcry()
		else:
			audio.play_sfx("morale", -3.0)
			_spawn_burst(hero.global_position + Vector3(0.0, 1.4, 0.0), Color(1.0, 0.85, 0.26), 3.6)
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.9, 0.0), "PELOTAO REAGRUPADO!", Color(0.42, 0.94, 1.0), 1.3)
			alert_triggered.emit("BENTO: 'NAO VAMOS FUGIR! SEGUIMOS VOCE!' (%d aliados reagrupados!)" % count_rallied, Color(0.38, 0.94, 1.0))
		return true

	if count_panicked_total > 0:
		alert_triggered.emit("Chegue mais perto dos recrutas em panico (margem sul) e aperte [R]!", Color(1.0, 0.80, 0.35))
		return false

	# 2) Sem panico: [R] cancela ordem de terreno e chama aliados ("A MIM!"), e dispara Grito da Virada se pronto!
	if squad_order_active:
		squad_order_active = false
		squad_order_timer = 0.0
		if squad_order_marker and is_instance_valid(squad_order_marker):
			squad_order_marker.visible = false
	if rally_order_cd > 0.0:
		return false

	var called := 0
	for a in allies:
		if is_instance_valid(a) and a.alive and not a.panicked and a.role != "sergeant":
			a.order_regroup(4.2)
			called += 1

	if is_supreme and warcry_supreme_cd <= 0.0:
		rallied_squad = true
		rally_order_cd = 3.0
		_fire_supreme_warcry()
		return true

	if called > 0:
		rallied_squad = true
		rally_order_cd = 3.0
		audio.play_sfx("horn", -6.5, 1.25)
		_spawn_burst(hero.global_position + Vector3(0.0, 1.3, 0.0), Color(0.38, 0.86, 1.0), 2.8)
		_spawn_float_text(hero.global_position + Vector3(0.0, 2.8, 0.0), "A MIM! (%d ALIADOS)" % called, Color(0.45, 0.92, 1.0), 1.15)
		alert_triggered.emit("ORDEM DE REAGRUPAMENTO: %d aliados correndo para fechar linha com voce!" % called, Color(0.45, 0.92, 1.0))
		return true
	return false


func _fire_supreme_warcry() -> void:
	warcry_supreme_cd = 16.0
	var dur := float(campaign_bonuses.get("warcry_aura_duration", 8.0))
	var dmg_m := 1.0 + float(campaign_bonuses.get("warcry_aura_dmg_mult", 0.28))
	var spd_m := 1.0 + float(campaign_bonuses.get("warcry_aura_speed_mult", 0.15))
	var heal_r := float(campaign_bonuses.get("warcry_heal_ratio", 0.25))
	hero.trigger_warcry_aura(dur, dmg_m, spd_m, heal_r)
	morale = clampf(morale + 25.0, 0.0, 100.0)
	audio.play_sfx("warcry_supreme", -2.5)
	camera_shake_requested.emit(0.62)
	_spawn_burst(hero.global_position + Vector3(0.0, 1.5, 0.0), Color(1.0, 0.48, 0.14), 5.6)
	_spawn_float_text(hero.global_position + Vector3(0.0, 3.4, 0.0), "GRITO DA VIRADA! (+28%% DANO · +25%% VIDA)", Color(1.0, 0.72, 0.20), 1.42)
	alert_triggered.emit("SUPREMA INSTINTIVA: GRITO DA VIRADA! Heroi curado (+25%% Vida), +28%% Dano e +15%% Velocidade por %.0fs!" % dur, Color(1.0, 0.62, 0.18))


func step_battle(delta: float, lock_target: VauUnit = null, real_delta := -1.0) -> void:
	if not is_battle_active() or awaiting_revive_choice:
		return

	var rdt := delta if real_delta < 0.0 else real_delta
	battle_elapsed += delta
	rally_order_cd = maxf(0.0, rally_order_cd - delta)
	warcry_supreme_cd = maxf(0.0, warcry_supreme_cd - delta)
	backdrop.set_morale_ratio(morale)

	# Som de cascos galopando quando montado em movimento
	if hero.is_mounted and hero.alive:
		if hero.global_position.distance_to(_last_hero_pos) > 0.05:
			horse_hoof_timer -= delta
			if horse_hoof_timer <= 0.0:
				horse_hoof_timer = 0.34
				audio.play_sfx("horse_hoof", -11.0, randf_range(0.92, 1.08))
	_last_hero_pos = hero.global_position

	if tactical_eye_active:
		tactical_eye_timer -= rdt
		if tactical_eye_timer <= 0.0:
			tactical_eye_active = false
			tactical_eye_timer = 0.0
			audio.play_sfx("ui_click", -8.0, 0.85)

	if squad_order_active:
		squad_order_timer -= delta
		if squad_order_marker and is_instance_valid(squad_order_marker):
			squad_order_marker.rotation.y += rdt * 2.4
		if squad_order_timer <= 0.0:
			squad_order_active = false
			if squad_order_marker and is_instance_valid(squad_order_marker):
				squad_order_marker.visible = false

	if not is_instance_valid(sergeant):
		sergeant = null
	if not is_instance_valid(bento):
		bento = null
	if not is_instance_valid(alferes):
		alferes = null
	if not is_instance_valid(captain_valerio):
		captain_valerio = null
	if not is_instance_valid(active_boss):
		active_boss = null
	if not is_instance_valid(duel_boss):
		duel_boss = null
	if not is_instance_valid(duel_invader):
		duel_invader = null
	if not is_instance_valid(duel_invader_extra):
		duel_invader_extra = null
	if not is_instance_valid(duel_interceptor):
		duel_interceptor = null
	if not is_instance_valid(squad_focus_target) or not squad_focus_target.alive:
		squad_focus_target = null

	var clean_a: Array[VauUnit] = []
	for a in allies:
		if is_instance_valid(a):
			clean_a.append(a)
	allies = clean_a

	var clean_e: Array[VauUnit] = []
	for e in enemies:
		if is_instance_valid(e):
			clean_e.append(e)
	enemies = clean_e

	# Audio dinamico de intensidade de combate (0.35 base, 0.70 perto do chefe/muitos inimigos, 0.95 em Duelo ou Ato III)
	var nearby_enemies := 0
	for e in enemies:
		if e.alive and hero.global_position.distance_to(e.global_position) <= 15.0:
			nearby_enemies += 1
	var boss_near := active_boss != null and active_boss.alive and hero.global_position.distance_to(active_boss.global_position) <= 18.0
	var intensity := 0.35
	if duel_active or battle_id == "3.1":
		intensity = 0.95
	elif boss_near or nearby_enemies >= 5:
		intensity = 0.72
	elif nearby_enemies >= 2:
		intensity = 0.52
	audio.set_combat_intensity(intensity)

	# Gatilhos de Entrada Cinematografica dos Chefes (1.2, 1.3, 2.1, 2.2 e 3.1)
	if not boss_intro_played and active_boss != null and is_instance_valid(active_boss) and active_boss.alive and battle_elapsed > 1.2:
		var dist_boss := hero.global_position.distance_to(active_boss.global_position)
		var trigger_intro := false
		match state:
			"b12_ambush":
				trigger_intro = dist_boss <= 23.0 or wagons_burned >= 2
			"b13_hill":
				trigger_intro = dist_boss <= 22.0 or hero.global_position.z <= -11.0
			"b21_gorge":
				trigger_intro = dist_boss <= 22.0 or b21_line2_broken
			"b22_woods":
				trigger_intro = dist_boss <= 22.0 or outposts_destroyed >= 3
			"b23_river":
				trigger_intro = dist_boss <= 23.0 or wagons_burned >= 2
			"b31_crown":
				trigger_intro = dist_boss <= 25.0 or hero.global_position.z <= -3.0
		if trigger_intro:
			boss_intro_played = true
			boss_intro_requested.emit(active_boss)
			return

	# Gatilhos de Circulo de Duelo por batalha
	if state == "phase2_ambush" and alferes and alferes.alive:
		if not duel_active and hero.global_position.distance_to(alferes.global_position) <= 13.5:
			_activate_duel_circle_for(alferes, "ALFERES GASPAR: 'ABRAM A RODA! QUERO VER SE ESSE RECRUTA AGUENTA MINHA ALABARDA!' ([Q] Trava Mira)")
		elif duel_active and not duel_interrupted and alferes.hp <= alferes.max_hp * 0.50:
			_trigger_duel_interruption()
	elif state == "b13_hill" and active_boss and active_boss.alive:
		if not duel_active and (hero.global_position.z < -16.0 or hero.global_position.distance_to(active_boss.global_position) <= 13.5):
			_activate_duel_circle_for(active_boss, "CAPITAO DUARTE: 'CHEGOU AO CUME! ABRAM A RODA — O ESTANDARTE DA COLINA SE DECIDE NO ACO!'", 11.2)
		elif duel_active and not duel_interrupted and active_boss.hp <= active_boss.max_hp * 0.50:
			_trigger_duel_interruption()
	elif state == "b22_woods" and active_boss and active_boss.alive and not active_boss.catarina_ambush_triggered:
		if not duel_active and hero.global_position.distance_to(active_boss.global_position) <= 14.0:
			_activate_duel_circle_for(active_boss, "DONA CATARINA: 'VENHA CRUZAR LAMINA COMIGO NA CHUVA, COMANDANTE... SEM NINGUEM ATRAPALHANDO!'", 11.0)
	elif state == "b31_crown" and active_boss and active_boss.alive:
		if not duel_active and hero.global_position.distance_to(active_boss.global_position) <= 16.5:
			_activate_duel_circle_for(active_boss, "GRAO-GENERAL DOM HENRIQUE: 'ABRAM A PLANICIE! SO HA ESPACO PARA UM GRANDE GENERAL SOB ESTE CEU!'", 13.5)
		elif duel_active and not duel_interrupted and active_boss.hp <= active_boss.max_hp * 0.48:
			_trigger_duel_interruption()

	var cur_duel_boss: VauUnit = duel_boss if (is_instance_valid(duel_boss) and duel_boss.alive) else null
	var valid_invader: VauUnit = duel_invader if is_instance_valid(duel_invader) else null
	var valid_interceptor: VauUnit = duel_interceptor if is_instance_valid(duel_interceptor) else null
	var duel_ctx := {
		"active": duel_active and cur_duel_boss != null,
		"boss": cur_duel_boss,
		"center": duel_center,
		"radius": duel_radius,
		"invader": valid_invader,
		"interceptor": valid_interceptor,
	}
	var formation_ctx := {
		"mode": formation_mode if is_cabo_player else "none",
		"hero_fwd": hero.forward_dir,
		"order_active": squad_order_active,
		"order_pos": squad_order_pos,
		"focus_target": squad_focus_target,
		"tactical_eye": tactical_eye_active,
		"flank_damage_mult": float(campaign_bonuses.get("flank_damage_mult", 1.0)),
	}

	var valid_sergeant: VauUnit = sergeant if (sergeant and is_instance_valid(sergeant)) else null
	var anchor_def := Vector3(0.0, 0.0, 10.0) if battle_id in ["1.2", "2.2"] else Vector3(0.0, 0.0, 2.0)
	for a in allies:
		if is_instance_valid(a):
			a.step_ai(delta, allies, enemies, hero, valid_sergeant, anchor_def, duel_ctx, formation_ctx)
	for e in enemies:
		if is_instance_valid(e):
			var e_ctx := duel_ctx
			if duel_invader_extra != null and e == duel_invader_extra:
				e_ctx = duel_ctx.duplicate()
				e_ctx["invader"] = duel_invader_extra
				e_ctx["interceptor"] = null
			e.step_ai(delta, allies, enemies, hero, valid_sergeant, anchor_def, e_ctx, formation_ctx)

	_step_wagons(delta)
	_step_hill_flag(delta)
	_step_volleys(delta)
	_step_fx(delta)
	_step_float_texts(delta)

	var archers_alive := _count_role(enemies, "archer")
	var intact_wagons := _count_intact_wagons()
	if (archers_alive > 0 or intact_wagons > 0) and not duel_active:
		arrow_timer -= delta
		if arrow_timer <= 0.0:
			var is_vet := (difficulty_mode == "veterano")
			var sab_mult := 1.32 if enemy_archers_sabotaged else 1.0
			if battle_id in ["1.2", "2.2", "2.3"]:
				arrow_timer = ((3.0 if is_vet else 3.8) if intact_wagons >= 2 else ((4.2 if is_vet else 5.0) if intact_wagons == 1 else 6.2)) * sab_mult
			elif battle_id == "1.3":
				arrow_timer = (3.2 if is_vet else 4.0) * sab_mult
			elif battle_id == "3.1":
				arrow_timer = (3.6 if is_vet else 4.4) * sab_mult
			elif state == "phase1_march":
				arrow_timer = (4.4 if is_vet else 5.4) * sab_mult
			else:
				arrow_timer = (4.0 if is_vet else 5.0) * sab_mult
			_spawn_arrow_volley(false)
			if (archers_alive >= 2 or intact_wagons >= 2) and (is_vet or state != "phase1_march"):
				_spawn_arrow_volley(true)

	# Bonus de Cabo na 1.1: silenciar os 3 arqueiros da chapada!
	if battle_id == "1.1" and is_cabo_player and not b11_archers_cleared_bonus and archers_alive == 0:
		b11_archers_cleared_bonus = true
		morale = clampf(morale + 15.0, 0.0, 100.0)
		audio.play_sfx("morale", -3.0)
		alert_triggered.emit("OBJETIVO DE CABO CONCLUIDO! Arqueiros da chapada silenciados (+20 Fama extra)!", Color(0.98, 0.86, 0.34))

	_step_battle_state_machine(delta, archers_alive)
	_emit_stats(lock_target)


func _step_battle_state_machine(delta: float, archers_alive: int) -> void:
	match state:
		"phase1_march":
			phase1_timer += delta
			var melee_left := _count_non_archers(enemies)
			if not phase1_flank_sent and (melee_left <= 5 or phase1_timer >= 16.0):
				_spawn_phase1_flank_wave()
			if (phase1_flank_sent and melee_left <= 2) or phase1_timer >= 46.0:
				trigger_phase2_ambush()

		"phase2_ambush":
			reinforce_timer -= delta
			if not duel_active:
				phase2_wave_timer -= delta
				if phase2_wave_timer <= 0.0 and _count_non_archers(enemies) < 10:
					phase2_wave_timer = 26.0 if difficulty_mode == "veterano" else 32.0
					_spawn_unit("scout", false, 35, Vector3(-14.0, 0.0, -19.0))
					_spawn_unit("scout", false, 36, Vector3(14.0, 0.0, -19.0))
					audio.play_sfx("horn", -5.5, 1.18)
					alert_triggered.emit("PRESSAO DO SERTAO! Novos batedores cruzando o norte — avance contra Gaspar!", Color(1.0, 0.52, 0.22))
			var any_panicked := _count_panicked() > 0
			var sgt_alive_now := sergeant != null and is_instance_valid(sergeant) and sergeant.alive
			var feat_line := ""
			if any_panicked:
				feat_line = "FEITO EXTRAORDINARIO: Reagrupe o pelotao em panico [R] e venca o DUELO contra Gaspar!"
			elif is_cabo_player:
				var arch_tag := "Arqueiros OK (+20 Fama)!" if b11_archers_cleared_bonus else "Arqueiros restantes: %d" % archers_alive
				feat_line = "COMANDO DE CABO: %s · Venca o Duelo contra Gaspar!" % arch_tag
			elif sgt_alive_now:
				feat_line = "FEITO EXTRAORDINARIO: Sargento Teodoro resistindo! Venca o DUELO contra Gaspar (+15 Fama se salvar Teodoro)!"
			else:
				feat_line = "FEITO EXTRAORDINARIO: Pelotao sob seu comando! Venca o DUELO contra o Alferes Gaspar -> CABO (5)!"
			objective_updated.emit(
				"BASICO: Segure a margem ate o reforco (%ds) -> Vitoria sem promocao" % maxi(0, int(ceil(reinforce_timer))),
				feat_line
			)
			var cur_alf: VauUnit = alferes if is_instance_valid(alferes) else null
			_emit_boss_bar(cur_alf, cur_alf.unit_name if cur_alf != null else "", duel_active)
			if reinforce_timer <= 0.0 and not gaspar_defeated:
				_finish_battle("basic_victory")

		"b12_ambush":
			reinforce_timer -= delta
			if not b12_reinforce_sent and wagons_burned >= 1:
				b12_reinforce_sent = true
				var w1 := _spawn_unit("scout", false, 32, Vector3(-13.5, 0.0, -14.0))
				var w2 := _spawn_unit("scout", false, 33, Vector3(13.5, 0.0, -14.0))
				w1.hidden_in_woods = false
				w2.hidden_in_woods = false
				audio.play_sfx("horn", -4.5, 1.08)
				alert_triggered.emit("CARROCA EM CHAMAS! Capitao Valerio mandou batedores fecharem a clareira!", Color(1.0, 0.62, 0.22))

			var sq_alive := get_cabo_squad_alive_count()
			if is_cabo_player:
				var bas_txt := "OBRIGACAO DE CABO: Queimar Carrocas (%d/2) · Esquadrao vivo: %d/4" % [wagons_burned, sq_alive]
				if wagons_burned >= 2:
					bas_txt = "CARROCAS DESTRUIDAS (2/2)! Avance contra o Capitao Valerio no bloqueio norte!"
				var feat_txt := "FEITO DE CABO: Derrube o Capitao Valerio (recusa duelo) com 2+ homens do Esquadrao vivos! (Use [C] Pinca!)"
				objective_updated.emit(bas_txt, feat_txt)
			else:
				var s_name := sergeant.unit_name if (sergeant and is_instance_valid(sergeant)) else "Sargento"
				objective_updated.emit(
					"BASICO (RECRUTA): Sobreviva a emboscada na Trilha (%ds) sob %s -> Mantem Recruta" % [maxi(0, int(ceil(reinforce_timer))), s_name],
					"FEITO EXTRAORDINARIO -> CABO: Queime as 2 Carrocas (%d/2) e derrube o Capitao Valerio!" % wagons_burned
				)
				if reinforce_timer <= 0.0 and not valerio_defeated:
					_finish_battle("basic_victory")
			var cur_val: VauUnit = captain_valerio if is_instance_valid(captain_valerio) else null
			_emit_boss_bar(cur_val, (cur_val.unit_name + " (ESTRATEGISTA)") if cur_val != null else "", false)

		"b13_hill":
			reinforce_timer -= delta
			var flag_tag := "ESTANDARTE TOMADO!" if hill_flag_captured else "Estandarte no cume (Norte)"
			var duarte_tag := "Capitao Duarte abatido!" if duarte_defeated else "Derrote Capitao Duarte no cume"
			objective_updated.emit(
				"BASICO: Segure a subida da Colina Vermelha (%ds) · %s" % [maxi(0, int(ceil(reinforce_timer))), flag_tag],
				"FEITO -> CAPITAO (100): %s + %s" % [duarte_tag, flag_tag]
			)
			var cur_b13: VauUnit = active_boss if is_instance_valid(active_boss) else null
			_emit_boss_bar(cur_b13, (cur_b13.unit_name + " (COLINA VERMELHA)") if cur_b13 != null else "", duel_active)
			if reinforce_timer <= 0.0 and not (duarte_defeated and hill_flag_captured):
				_finish_battle("basic_victory")

		"b21_gorge":
			reinforce_timer -= delta
			# Detecta rompimento das duas linhas de escudos na garganta
			var l1_cnt := 0
			var l2_cnt := 0
			for e in enemies:
				if e.alive and e != active_boss and e.role in ["shield_enemy", "elite_knight", "heavy_brute"]:
					if e.global_position.z > -3.0:
						l1_cnt += 1
					elif e.global_position.z > -18.0:
						l2_cnt += 1
			if not b21_line1_broken and l1_cnt == 0 and battle_elapsed > 4.0:
				b21_line1_broken = true
				morale = clampf(morale + 15.0, 0.0, 100.0)
				audio.play_sfx("morale", -3.0)
				alert_triggered.emit("PRIMEIRA MURALHA ROMPIDA! Avance na neblina contra a segunda linha da Serra Negra!", Color(0.56, 0.92, 1.0))
			if b21_line1_broken and not b21_line2_broken and l2_cnt == 0:
				b21_line2_broken = true
				morale = clampf(morale + 18.0, 0.0, 100.0)
				audio.play_sfx("morale", -2.5)
				alert_triggered.emit("SEGUNDA MURALHA ESTILHACADA! Marechal Severino esta exposto diante do Portao de Pedra!", Color(0.98, 0.86, 0.34))

			var lines_n := (1 if b21_line1_broken else 0) + (1 if b21_line2_broken else 0)
			var sq_alive := get_cabo_squad_alive_count()
			objective_updated.emit(
				"BASICO: Quebre a garganta na neblina (%ds) · Muralhas quebradas: %d/2" % [maxi(0, int(ceil(reinforce_timer))), lines_n],
				"FEITO -> MESTRE (1.000): Rompa as 2 muralhas (%d/2) e abata Marechal Severino (Esquadrao: %d)" % [lines_n, sq_alive]
			)
			var cur_b21: VauUnit = active_boss if is_instance_valid(active_boss) else null
			_emit_boss_bar(cur_b21, (cur_b21.unit_name + " (ESTRATEGISTA FRIO)") if cur_b21 != null else "", false)
			if reinforce_timer <= 0.0 and not severino_defeated:
				_finish_battle("basic_victory")

		"b22_woods":
			reinforce_timer -= delta
			objective_updated.emit(
				"BASICO: Sobreviva ao cerco da mata sob chuva (%ds) · Postos destruidos: %d/3" % [maxi(0, int(ceil(reinforce_timer))), outposts_destroyed],
				"FEITO -> GRANDE GENERAL: Destrua os 3 Postos (%d/3) e derrote Dona Catarina da Mata!" % outposts_destroyed
			)
			var cur_b22: VauUnit = active_boss if is_instance_valid(active_boss) else null
			_emit_boss_bar(cur_b22, (cur_b22.unit_name + " (EMBOSCADORA)") if cur_b22 != null else "", duel_active)
			if reinforce_timer <= 0.0 and not catarina_defeated:
				_finish_battle("basic_victory")

		"b23_river":
			reinforce_timer -= delta
			objective_updated.emit(
				"BASICO: Atravesse o Rio Dourado e segure a margem (%ds) · Barcacas: %d/2" % [maxi(0, int(ceil(reinforce_timer))), wagons_burned],
				"FEITO -> GRANDE GENERAL: Incendeie as 2 Barcacas (%d/2) e derrote Baltazar das Aguas!" % wagons_burned
			)
			var cur_b23: VauUnit = active_boss if is_instance_valid(active_boss) else null
			_emit_boss_bar(cur_b23, (cur_b23.unit_name + " (CALCULISTA)") if cur_b23 != null else "", duel_active)
			if reinforce_timer <= 0.0 and not baltazar_defeated:
				_finish_battle("basic_victory")

		"b31_crown":
			b31_wave_timer -= delta
			var cur_b31: VauUnit = active_boss if is_instance_valid(active_boss) else null
			if not duel_active and b31_wave_timer <= 0.0 and _count_non_archers(enemies) < 10 and cur_b31 != null and cur_b31.alive:
				b31_wave_timer = 22.0 if difficulty_mode == "veterano" else 28.0
				_spawn_unit("elite_knight", false, 44, Vector3(-12.0, 0.0, -22.0))
				_spawn_unit("heavy_brute", false, 45, Vector3(12.0, 0.0, -22.0))
				audio.play_sfx("fort_horn", -5.0, 1.10)
				alert_triggered.emit("REFORCO IMPERIAL! Guarda da Costa Alta saindo dos portoes da Fortaleza!", Color(0.86, 0.50, 1.0))

			var allies_n := 0
			for a in allies:
				if is_instance_valid(a) and a.alive:
					allies_n += 1
			objective_updated.emit(
				"BATALHA FINAL: Exercito da Coroa vivo: %d · Quebre a Guarda Imperial diante da Fortaleza!" % allies_n,
				"COROA DO PLANALTO: Derrote o Grao-General Dom Henrique (a cavalo) e sele a Unificacao!"
			)
			_emit_boss_bar(cur_b31, (cur_b31.unit_name + " (COROA DE FERRO)") if cur_b31 != null else "", duel_active)


func _emit_boss_bar(boss: Variant, label: String, duel_on: bool) -> void:
	if is_instance_valid(boss) and boss is VauUnit and (boss as VauUnit).alive:
		var bu := boss as VauUnit
		boss_updated.emit(
			label,
			bu.hp,
			bu.max_hp,
			bu.posture,
			bu.max_posture,
			bu.stagger_timer > 0.0,
			duel_on,
			true
		)
	else:
		boss_updated.emit("", 0.0, 1.0, 0.0, 1.0, false, false, false)


func _step_hill_flag(delta: float) -> void:
	if hill_flag_node == null or not is_instance_valid(hill_flag_node):
		return
	if hill_flag_beacon and is_instance_valid(hill_flag_beacon):
		hill_flag_beacon.visible = tactical_eye_active and not hill_flag_captured
		if hill_flag_beacon.visible:
			hill_flag_beacon.rotation.y += delta * 2.8
	if hill_flag_captured:
		return

	# Captura automatica ao limpar os defensores do cume e se aproximar do estandarte!
	if hero.alive and hero.global_position.distance_to(hill_flag_pos) <= 7.5:
		var hilltop_guards := 0
		for e in enemies:
			if is_instance_valid(e) and e.alive and e != active_boss and e.global_position.distance_to(hill_flag_pos) <= 11.5:
				hilltop_guards += 1
		if hilltop_guards == 0:
			_damage_hill_flag(75.0 * delta, false)


func _count_intact_wagons() -> int:
	var n := 0
	for w in arrow_wagons:
		if not bool(w["burned"]):
			n += 1
	return n


func _step_wagons(delta: float) -> void:
	for w in arrow_wagons:
		var beacon: MeshInstance3D = w["beacon"]
		if is_instance_valid(beacon):
			beacon.visible = tactical_eye_active and not bool(w["burned"])
			if beacon.visible:
				beacon.rotation.y += delta * 3.0
		if bool(w["burned"]):
			var fire_n: Node3D = w["fire"]
			if is_instance_valid(fire_n):
				fire_n.scale.y = 0.92 + sin(battle_elapsed * 12.0) * 0.14
			continue
		var wpos: Vector3 = w["pos"]
		for a in allies:
			if is_instance_valid(a) and a.alive and a.in_cabo_squad and a.global_position.distance_to(wpos) <= 4.4:
				_damage_wagon(w, 18.0 * delta, false)


func _damage_wagon(w: Dictionary, dmg: float, show_fx := true) -> void:
	if bool(w["burned"]):
		return
	w["hp"] = maxf(0.0, float(w["hp"]) - dmg)
	var fill: MeshInstance3D = w["hp_fill"]
	if is_instance_valid(fill):
		fill.scale.x = maxf(0.01, float(w["hp"]) / maxf(1.0, float(w["max_hp"])))
	if show_fx:
		_spawn_burst(Vector3(w["pos"]) + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.64, 0.18), 1.8)
		_spawn_float_text(Vector3(w["pos"]) + Vector3(0.0, 3.3, 0.0), "-%d" % int(round(dmg)), Color(1.0, 0.78, 0.28), 1.05)
	if float(w["hp"]) <= 0.0:
		w["burned"] = true
		wagons_burned += 1
		outposts_destroyed = wagons_burned
		var total_w := maxi(outposts_total, arrow_wagons.size())
		var fire_n: Node3D = w["fire"]
		if is_instance_valid(fire_n):
			fire_n.visible = true
		var hp_bg: MeshInstance3D = w["hp_bg"]
		if is_instance_valid(hp_bg):
			hp_bg.visible = false
		morale = clampf(morale + 18.0, 0.0, 100.0)
		hero.add_impetus(20.0)
		audio.play_sfx("wagon_burn", -2.5)
		camera_shake_requested.emit(0.65)
		_spawn_burst(Vector3(w["pos"]) + Vector3(0.0, 1.8, 0.0), Color(1.0, 0.45, 0.12), 4.8)
		_spawn_float_text(Vector3(w["pos"]) + Vector3(0.0, 3.8, 0.0), "%s INCENDIADO! (%d/%d)" % [str(w["name"]).to_upper(), wagons_burned, total_w], Color(1.0, 0.78, 0.22), 1.45)
		if wagons_burned >= total_w:
			var next_boss_name := "Dona Catarina da Mata" if battle_id == "2.2" else ("Baltazar das Aguas" if battle_id == "2.3" else "Capitao Valerio")
			alert_triggered.emit("TODOS OS %d ALVOS INCENDIADOS! Agora derrube %s!" % [total_w, next_boss_name], Color(0.98, 0.86, 0.34))
		else:
			alert_triggered.emit("%s destruido (%d/%d)! Avance contra os postos restantes!" % [str(w["name"]), wagons_burned, total_w], Color(1.0, 0.74, 0.24))


func _on_hero_attack(info: Dictionary) -> void:
	var kind: String = str(info["kind"])
	var origin: Vector3 = info["origin"]
	var forward: Vector3 = info["forward"]
	var radius: float = float(info["radius"])
	var arc_dot: float = float(info["arc_dot"])
	var damage: float = float(info["damage"])
	var posture_dmg: float = float(info["posture"])
	var break_guard: bool = bool(info["break_guard"])
	var kb_mult: float = float(info["knockback_mult"])
	var weapon_style: String = str(info["weapon_style"])
	var combo_step: int = int(info["combo_step"])
	var is_mixed: bool = bool(info["is_mixed_finisher"])

	if kind == "riposte":
		audio.play_sfx("riposte", -2.0)
	elif kind == "heavy":
		audio.play_sfx("heavy_slash", -4.5, 0.92 + float(info["charge_ratio"]) * 0.16)
	else:
		audio.play_sfx("slash", -7.0, 1.0 + float(combo_step - 1) * 0.08)

	var hits := 0
	var rip_tgt: Variant = info.get("riposte_target", null)

	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var to_e := e.global_position - origin
		to_e.y = 0.0
		var d := to_e.length()
		var is_forced_riposte: bool = (kind == "riposte" and rip_tgt != null and is_instance_valid(rip_tgt) and e == rip_tgt and d <= radius + 1.4)
		if is_forced_riposte or d <= radius:
			var dot := forward.dot(to_e.normalized()) if d > 0.05 else 1.0
			if is_forced_riposte or dot >= arc_dot or d < 1.9:
				var dmg := damage * VauTerrain.get_high_ground_bonus(origin, e.global_position)
				var tip_hit := (weapon_style == "halberd" and d > 2.5)
				if tip_hit:
					dmg *= 1.25
					if e.interrupt_windup():
						_spawn_float_text(e.global_position + Vector3(0.0, 2.7, 0.0), "INTERROMPIDO!", Color(0.46, 0.94, 0.56), 1.05)

				var atk_dir_h: String = str(info.get("attack_dir", ""))
				var duel_on_h: bool = bool(info.get("duel_mode", false))
				var was_alive := e.alive
				var was_gb_vuln := e.gb_vulnerable_timer > 0.0
				var res := e.take_damage(dmg, origin, break_guard, kb_mult, hero, atk_dir_h, duel_on_h)
				var real_dmg := int(round(float(res["dmg"])))
				if not bool(res.get("dir_blocked", false)):
					e.add_posture(posture_dmg * (1.25 if tip_hit else 1.0))

				# EXECUCAO ESTILO FOR HONOR: finalizar inimigo com Ataque Forte [E], Contra-Ataque ou pos-Quebra de Guarda!
				if was_alive and not e.alive and (kind == "heavy" or kind == "riposte" or was_gb_vuln):
					executions_landed += 1
					var is_big_exec := e.is_boss_role() or e.role in ["elite_knight", "heavy_brute", "shield_enemy"]
					var heal_exec := 32.0 if is_big_exec else 18.0
					hero.hp = minf(hero.max_hp, hero.hp + heal_exec)
					hero.add_impetus(24.0)
					morale = clampf(morale + 10.0, 0.0, 100.0)
					audio.play_sfx("riposte", -1.5, 0.90)
					hit_stop_requested.emit(0.11)
					camera_shake_requested.emit(0.68)
					_spawn_burst(e.global_position + Vector3(0.0, 1.35, 0.0), Color(1.0, 0.90, 0.28), 3.6)
					_spawn_sparks(e.global_position + Vector3(0.0, 1.35, 0.0), forward, Color(1.0, 0.92, 0.36), 14, 1.35)
					_spawn_float_text(e.global_position + Vector3(0.0, 3.0, 0.0), "EXECUCAO! +%d" % int(heal_exec), Color(1.0, 0.94, 0.36), 1.25)
					if is_big_exec:
						alert_triggered.emit("EXECUCAO EM %s! (+%d Vida · +24 Impeto)" % [e.unit_name.to_upper(), int(heal_exec)], Color(1.0, 0.90, 0.34))
				elif was_alive and not e.alive:
					audio.play_sfx("kill_confirm", -4.5, randf_range(0.92, 1.08))
					_spawn_sparks(e.global_position + Vector3(0.0, 1.25, 0.0), forward, Color(1.0, 0.72, 0.32), 10, 1.15)
					hit_stop_requested.emit(0.042)

				if kind == "riposte":
					ripostes_landed += 1
					_spawn_burst(e.global_position + Vector3(0.0, 1.3, 0.0), Color(1.0, 0.92, 0.34), 3.0)
					_spawn_sparks(e.global_position + Vector3(0.0, 1.35, 0.0), forward, Color(1.0, 0.95, 0.45), 14, 1.30)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.7, 0.0), "CONTRA! %d" % real_dmg, Color(1.0, 0.92, 0.30), 1.25)
				elif bool(res.get("dir_blocked", false)):
					audio.play_sfx("block", -5.5, 1.05)
					_spawn_sparks(e.global_position + Vector3(0.0, 1.4, 0.0), -forward, Color(0.82, 0.92, 1.0), 8, 0.95)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.5, 0.0), "BLOQ", Color(0.78, 0.86, 0.96), 0.88)
				elif bool(res.get("marked", false)):
					_spawn_sparks(e.global_position + Vector3(0.0, 1.3, 0.0), forward, Color(0.32, 0.96, 1.0), 10, 1.15)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.6, 0.0), "%d!" % real_dmg, Color(0.36, 0.96, 1.0), 1.18)
				elif bool(res.get("flanked", false)):
					flank_hits_landed += 1
					_spawn_sparks(e.global_position + Vector3(0.0, 1.25, 0.0), forward, Color(1.0, 0.82, 0.24), 10, 1.15)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.6, 0.0), "FLANCO %d" % real_dmg, Color(1.0, 0.84, 0.26), 1.12)
				elif bool(res["shield_broken"]):
					audio.play_sfx("guard_break", -3.0)
					_spawn_burst(e.global_position + Vector3(0.0, 1.2, 0.0), Color(1.0, 0.62, 0.18), 2.4)
					_spawn_sparks(e.global_position + Vector3(0.0, 1.25, 0.0), forward, Color(0.86, 0.60, 0.28), 14, 1.25)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.7, 0.0), "QUEBRA! %d" % real_dmg, Color(1.0, 0.68, 0.20), 1.18)
				elif bool(res["shield_blocked"]):
					audio.play_sfx("block", -6.0, 0.92)
					_spawn_sparks(e.global_position + Vector3(0.0, 1.3, 0.0), -forward, Color(0.88, 0.90, 0.95), 7, 0.85)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.4, 0.0), "ESCUDO (%d)" % real_dmg, Color(0.76, 0.80, 0.86), 0.86)
				elif kind == "heavy":
					heavy_hits_landed += 1
					_spawn_sparks(e.global_position + Vector3(0.0, 1.3, 0.0), forward, Color(1.0, 0.66, 0.22), 11, 1.20)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.5, 0.0), "%d!" % real_dmg, Color(1.0, 0.68, 0.24), 1.14)
				elif bool(res["crit"]):
					_spawn_sparks(e.global_position + Vector3(0.0, 1.3, 0.0), forward, Color(1.0, 0.92, 0.36), 10, 1.10)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.5, 0.0), "%d!" % real_dmg, Color(1.0, 0.92, 0.36), 1.10)
				else:
					_spawn_sparks(e.global_position + Vector3(0.0, 1.25, 0.0), forward, Color(1.0, 0.86, 0.56), 6 if combo_step < 3 else 9, 0.92 if combo_step < 3 else 1.12)
					_spawn_float_text(e.global_position + Vector3(0.0, 2.3, 0.0), "%d" % real_dmg, Color(0.95, 0.94, 0.90), 0.90)
				hits += 1

	# Acerta Carrocas / Postos (1.2 e 2.2) e Estandarte da Colina Vermelha (1.3)!
	for w in arrow_wagons:
		if bool(w["burned"]):
			continue
		if origin.distance_to(Vector3(w["pos"])) <= radius + 2.2:
			_damage_wagon(w, damage * (1.35 if kind == "heavy" else 1.0), true)
			hits += 1

	if hill_flag_node and is_instance_valid(hill_flag_node) and not hill_flag_captured:
		if origin.distance_to(hill_flag_pos) <= radius + 2.2:
			_damage_hill_flag(damage * (1.35 if kind == "heavy" else 1.0), true)
			hits += 1

	if hits > 0:
		if kind == "riposte":
			hero.add_impetus(18.0)
			hero.add_mastery(28.0)
			hit_stop_requested.emit(0.098)
			camera_shake_requested.emit(0.58)
		elif kind == "heavy":
			hero.add_impetus(float(hits) * 14.0)
			hero.add_mastery(float(hits) * 18.0)
			audio.play_sfx("heavy_hit", -3.5)
			hit_stop_requested.emit(0.062)
			camera_shake_requested.emit(0.45)
		else:
			hero.add_impetus(float(hits) * (8.5 if combo_step < 3 else 12.5))
			hero.add_mastery(float(hits) * 11.0)
			audio.play_sfx("hit", -4.5, randf_range(0.90, 1.10))
			if combo_step == 3:
				hit_stop_requested.emit(0.036)
			camera_shake_requested.emit(0.20 if combo_step < 3 else 0.36)


func _on_hero_skill(info: Dictionary) -> void:
	var sk_id: String = str(info["id"])
	var origin: Vector3 = info["origin"]
	var forward: Vector3 = info["forward"]
	var radius: float = float(info["radius"])
	var damage: float = float(info["damage"])
	var posture_dmg: float = float(info["posture"])
	var weapon_style: String = str(info["weapon_style"])

	if sk_id != "halberd_whirl_pulse":
		skills_used += 1
		audio.play_sfx("skill", -3.0)
		camera_shake_requested.emit(0.58)
		hit_stop_requested.emit(0.050)

	if sk_id == "sword_bastion":
		_spawn_burst(origin + Vector3(0.0, 1.2, 0.0), Color(0.38, 0.82, 1.0), 3.4)
		_spawn_float_text(origin + Vector3(0.0, 2.7, 0.0), "BASTILHA DE FERRO! (8s)", Color(0.45, 0.88, 1.0), 1.25)
		alert_triggered.emit("BASTILHA DE FERRO ATIVA (8s): Cada Parry solta onda que derruba todos ao redor!", Color(0.45, 0.88, 1.0))
		return
	if sk_id == "halberd_brace":
		_spawn_burst(origin + Vector3(0.0, 1.1, 0.0), Color(0.38, 0.94, 0.56), 2.4)
		_spawn_float_text(origin + Vector3(0.0, 2.7, 0.0), "LANCA FINCADA!", Color(0.42, 0.96, 0.58), 1.2)
		return

	var burst_col := Color(1.0, 0.72, 0.18)
	if sk_id == "great_weight":
		burst_col = Color(1.0, 0.36, 0.14)
		camera_shake_requested.emit(0.88)
	elif sk_id == "sword_thrust":
		burst_col = Color(0.45, 0.88, 1.0)
	_spawn_burst(origin + Vector3(0.0, 1.2, 0.0), burst_col, radius * 0.85)

	var hits := 0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var to_e := e.global_position - origin
		to_e.y = 0.0
		var d := to_e.length()
		var ok := false
		if sk_id in ["halberd_sweep", "halberd_whirl_pulse", "great_weight", "great_storm"]:
			ok = d <= radius
		elif sk_id == "sword_thrust":
			var dot_t := forward.dot(to_e.normalized()) if d > 0.05 else 1.0
			ok = d <= radius and (dot_t >= 0.42 or d < 2.2)
		else:
			var dot := forward.dot(to_e.normalized()) if d > 0.05 else 1.0
			ok = d <= radius and (dot >= -0.15 or d < 2.1)
		if ok:
			var kb := 2.8 if sk_id == "great_storm" else (2.0 if sk_id in ["great_weight", "halberd_sweep"] else 1.45)
			var dmg_final := damage
			if sk_id == "sword_thrust" and e.stagger_timer > 0.0:
				dmg_final *= 1.55
			var res := e.take_damage(dmg_final, origin, true, kb)
			e.add_posture(posture_dmg)
			e.apply_stagger(1.45 if sk_id in ["sword_bash", "great_weight"] else 0.95)
			_spawn_float_text(e.global_position + Vector3(0.0, 2.7, 0.0), "%d!" % int(round(float(res["dmg"]))), burst_col, 1.2)
			hits += 1

	for w in arrow_wagons:
		if bool(w["burned"]):
			continue
		if origin.distance_to(Vector3(w["pos"])) <= radius + 2.4:
			_damage_wagon(w, damage * 1.35, true)
			hits += 1

	if hill_flag_node and is_instance_valid(hill_flag_node) and not hill_flag_captured:
		if origin.distance_to(hill_flag_pos) <= radius + 2.4:
			_damage_hill_flag(damage * 1.35, true)
			hits += 1

	if hits > 0:
		hero.add_mastery(float(hits) * 22.0)
		if sk_id == "great_weight":
			morale = clampf(morale + 18.0, 0.0, 100.0)
			_spawn_float_text(origin + Vector3(0.0, 3.0, 0.0), "PESO DO GENERAL! (+18 MORAL)", Color(1.0, 0.82, 0.24), 1.3)
		elif weapon_style == "greatsword":
			morale = clampf(morale + 8.0, 0.0, 100.0)


func _on_hero_brace_counter(attacker: Node3D, pos: Vector3, damage: float) -> void:
	audio.play_sfx("riposte", -2.0)
	hit_stop_requested.emit(0.080)
	camera_shake_requested.emit(0.65)
	_spawn_burst(pos, Color(0.36, 0.98, 0.62), 3.4)
	if attacker and is_instance_valid(attacker) and attacker is VauUnit:
		var au := attacker as VauUnit
		var res := au.take_damage(damage * 1.45, hero.global_position, true, 2.2)
		au.add_posture(95.0)
		au.apply_stagger(2.2)
		_spawn_float_text(au.global_position + Vector3(0.0, 3.0, 0.0), "INVESTIDA TRAVADA! %d" % int(round(float(res["dmg"]))), Color(0.42, 1.0, 0.62), 1.35)
		alert_triggered.emit("LANCA FINCADA! Voce travou o avanco de %s em cheio!" % au.unit_name, Color(0.42, 1.0, 0.62))


func _on_hero_parry(attacker: Node3D, pos: Vector3, bastion_active: bool) -> void:
	parries_landed += 1
	audio.play_sfx("parry", -2.0)
	hit_stop_requested.emit(0.072)
	camera_shake_requested.emit(0.48)
	_spawn_burst(pos, Color(1.0, 0.92, 0.32), 3.2 if bastion_active else 2.6)

	var mor_gain := 14.0 if hero.weapon_style == "sword_shield" else 8.0
	morale = clampf(morale + mor_gain, 0.0, 100.0)

	if attacker and is_instance_valid(attacker) and attacker is VauUnit:
		var au := attacker as VauUnit
		au.add_posture(68.0)
		au.apply_stagger(2.05)
		_spawn_sparks(pos, (au.global_position - pos).normalized(), Color(1.0, 0.96, 0.55), 16, 1.40)
		_spawn_float_text(pos + Vector3(0.0, 1.4, 0.0), "PARRY!", Color(1.0, 0.95, 0.35), 1.25)
	else:
		_spawn_sparks(pos, hero.forward_dir, Color(1.0, 0.96, 0.55), 14, 1.25)
		_spawn_float_text(pos + Vector3(0.0, 1.4, 0.0), "PARRY!", Color(1.0, 0.95, 0.35), 1.25)

	if bastion_active:
		audio.play_sfx("skill", -4.0, 1.2)
		_spawn_burst(hero.global_position + Vector3(0.0, 1.1, 0.0), Color(0.42, 0.88, 1.0), 5.2)
		for e in enemies:
			if is_instance_valid(e) and e.alive and hero.global_position.distance_to(e.global_position) <= 5.4:
				e.take_damage(34.0, hero.global_position, true, 2.1)
				e.add_posture(58.0)
				e.apply_stagger(1.7)


func _on_hero_block(pos: Vector3) -> void:
	audio.play_sfx("block", -5.5, randf_range(0.94, 1.08))
	_spawn_sparks(pos, hero.forward_dir, Color(0.76, 0.92, 1.0), 8, 1.0)


func _on_hero_guard_broken(pos: Vector3) -> void:
	audio.play_sfx("guard_break", -2.5)
	camera_shake_requested.emit(0.58)
	damage_flash_requested.emit(0.65)
	_spawn_burst(pos, Color(1.0, 0.28, 0.20), 2.5)
	_spawn_sparks(pos, -hero.forward_dir, Color(1.0, 0.42, 0.22), 12, 1.15)
	_spawn_float_text(pos + Vector3(0.0, 1.3, 0.0), "GUARDA QUEBRADA!", Color(1.0, 0.30, 0.22), 1.20)


func _on_hero_feint(feint_dir: String, pos: Vector3) -> void:
	audio.play_sfx("dash", -7.5, 1.38)
	_spawn_burst(pos, Color(0.92, 0.96, 1.0), 1.5)
	_spawn_float_text(pos + Vector3(0.0, 1.4, 0.0), "FINTA!", Color(0.90, 0.95, 1.0), 1.12)
	# Atrai a guarda dos inimigos proximos (especialmente o chefe) para o lado fintado!
	for e in enemies:
		if is_instance_valid(e) and e.alive and hero.global_position.distance_to(e.global_position) <= 6.2:
			e.bait_guard_with_feint(feint_dir)


func _on_hero_guard_break(info: Dictionary) -> void:
	var origin: Vector3 = info["origin"]
	var forward: Vector3 = info["forward"]
	var rad: float = float(info.get("radius", 3.4))
	var pref_target: Variant = info.get("target", null)
	audio.play_sfx("dash", -5.0, 0.85)

	var target_hit: VauUnit = null
	if is_instance_valid(pref_target) and pref_target is VauUnit and (pref_target as VauUnit).alive:
		if origin.distance_to((pref_target as VauUnit).global_position) <= rad + 0.8:
			target_hit = pref_target as VauUnit
	if target_hit == null:
		var best_d := rad
		for e in enemies:
			if not is_instance_valid(e) or not e.alive:
				continue
			var diff := e.global_position - origin
			diff.y = 0.0
			var d := diff.length()
			if d <= best_d and (d < 1.8 or forward.dot(diff.normalized()) >= 0.25):
				best_d = d
				target_hit = e

	if target_hit == null:
		return

	# Pedra-Papel-Tesoura do For Honor: Ataque inimigo ja no fim vence Quebra de Guarda;
	# caso contrario, Quebra de Guarda abre totalmente o inimigo para um Ataque Forte garantido!
	if target_hit.windup_active and target_hit.get_windup_progress() > 0.45:
		_spawn_float_text(target_hit.global_position + Vector3(0.0, 2.7, 0.0), "ATAQUE VENCE QUEBRA!", Color(1.0, 0.56, 0.24), 1.05)
		return

	if target_hit.has_shield_intact:
		target_hit.break_shield()
	target_hit.apply_guard_break_stun(1.45)
	target_hit.add_posture(38.0)
	hero.add_impetus(14.0)
	audio.play_sfx("guard_break", -2.5, 1.15)
	hit_stop_requested.emit(0.055)
	camera_shake_requested.emit(0.40)
	_spawn_burst(target_hit.global_position + Vector3(0.0, 1.35, 0.0), Color(1.0, 0.72, 0.20), 2.6)
	_spawn_float_text(target_hit.global_position + Vector3(0.0, 2.9, 0.0), "GUARDA ABERTA! [E] FORTE!", Color(1.0, 0.86, 0.24), 1.30)


func _on_hero_counter_gb(attacker: Node3D, pos: Vector3) -> void:
	audio.play_sfx("block", -3.0, 1.25)
	camera_shake_requested.emit(0.32)
	_spawn_burst(pos, Color(0.42, 0.92, 1.0), 2.4)
	_spawn_float_text(pos + Vector3(0.0, 1.5, 0.0), "CONTRA-QUEBRA!", Color(0.45, 0.95, 1.0), 1.25)
	if is_instance_valid(attacker) and attacker is VauUnit:
		var au := attacker as VauUnit
		au.apply_stagger(0.65)
		var push_d := au.global_position - hero.global_position
		push_d.y = 0.0
		if push_d.length() > 0.1:
			au.knockback = push_d.normalized() * 5.2


func _on_unit_posture_broken(unit: VauUnit) -> void:
	audio.play_sfx("guard_break", -2.5, 1.1)
	hit_stop_requested.emit(0.055)
	camera_shake_requested.emit(0.42)
	_spawn_burst(unit.global_position + Vector3(0.0, 1.4, 0.0), Color(1.0, 0.84, 0.22), 3.0)
	_spawn_float_text(unit.global_position + Vector3(0.0, 3.1, 0.0), "POSTURA QUEBRADA!", Color(1.0, 0.86, 0.22), 1.35)


func _on_unit_attack_landed(attacker: VauUnit, target: Node3D, damage: float, unblockable: bool, _is_charge: bool, is_shield_bash := false, attack_dir := "", is_guard_break := false) -> void:
	if target == hero:
		var res := hero.take_damage(damage, attacker.global_position, attacker, unblockable, false, is_shield_bash, attack_dir, is_guard_break)
		if res == "gb_window":
			audio.play_sfx("guard_break", -5.0, 1.35)
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.7, 0.0), "[F] CONTRA-QUEBRA!", Color(1.0, 0.42, 0.22), 1.3)
		elif res == "gb_interrupted":
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.6, 0.0), "QUEBRA CORTADA!", Color(0.50, 0.95, 0.62), 1.1)
		elif res == "wrong_guard":
			audio.play_sfx("hit", -4.0, 0.78)
			camera_shake_requested.emit(0.42)
			damage_flash_requested.emit(0.55)
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.7, 0.0), "GUARDA NO LADO ERRADO!", Color(1.0, 0.36, 0.22), 1.2)
		elif res == "backstab":
			audio.play_sfx("heavy_hit", -3.0, 0.9)
			camera_shake_requested.emit(0.52)
			damage_flash_requested.emit(0.72)
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.7, 0.0), "PELAS COSTAS! (+35%)", Color(1.0, 0.24, 0.18), 1.25)
		elif res == "hit":
			audio.play_sfx("hit", -5.0, 0.82)
			camera_shake_requested.emit(0.36)
			damage_flash_requested.emit(0.42)
		elif res == "hyper_hit":
			audio.play_sfx("hit", -5.5, 0.72)
			_spawn_float_text(hero.global_position + Vector3(0.0, 2.6, 0.0), "HIPER-ARMADURA!", Color(1.0, 0.64, 0.20), 1.05)
	elif target is VauUnit:
		(target as VauUnit).take_damage(damage, attacker.global_position, unblockable)


func _on_heavy_slam(attacker: VauUnit, pos: Vector3, radius: float, damage: float, attack_dir := "top") -> void:
	audio.play_sfx("heavy_hit", -2.5, 0.72)
	camera_shake_requested.emit(0.75)
	var slam_col := Color(0.86, 0.30, 1.0) if attacker.role == "dom_henrique" else Color(0.98, 0.20, 0.14)
	_spawn_burst(pos + Vector3(0.0, 0.6, 0.0), slam_col, radius * 0.9)
	if hero.alive and hero.global_position.distance_to(pos) <= radius:
		var res := hero.take_damage(damage, pos, attacker, true, false, false, attack_dir, false)
		if res in ["hit", "backstab", "wrong_guard"]:
			damage_flash_requested.emit(0.85)
			alert_triggered.emit("GOLPE LARANJA NAO BLOQUEAVEL! Esquive [Espaco] ou de Parry [E/Dir] no clarao branco!", Color(1.0, 0.32, 0.24))
	for a in allies:
		if is_instance_valid(a) and a.alive and a.global_position.distance_to(pos) <= radius:
			a.take_damage(damage * 0.65, pos, true)


func _on_unit_died(unit: VauUnit) -> void:
	if unit.is_ally:
		if unit == sergeant:
			sergeant_fell_in_combat = true
			morale = clampf(morale - 36.0, 10.0, 100.0)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.4, 0.0), Color(0.95, 0.22, 0.16), 3.2)
			_spawn_float_text(unit.global_position + Vector3(0.0, 3.2, 0.0), "%s CAIU!" % unit.unit_name.to_upper(), Color(1.0, 0.28, 0.20), 1.4)
			audio.play_sfx("horn", -2.5, 0.72)
			camera_shake_requested.emit(0.70)
			var broke_count := 0
			for a in allies:
				if is_instance_valid(a) and a.alive and a != unit and a.role in ["bento", "recruit", "ally_shield"]:
					if not rallied_squad:
						a.set_panicked(true)
						broke_count += 1
			if broke_count > 0:
				alert_triggered.emit("%s CAIU EM COMBATE! %d aliados entraram em panico — aperte [R] perto deles!" % [unit.unit_name.to_upper(), broke_count], Color(1.0, 0.34, 0.20))
			else:
				alert_triggered.emit("%s CAIU EM COMBATE! O pelotao manteve a linha com voce!" % unit.unit_name.to_upper(), Color(1.0, 0.56, 0.22))
		else:
			morale = clampf(morale - 8.5, 0.0, 100.0)
			if unit == bento:
				alert_triggered.emit("%s CAIU FERIDO EM COMBATE!" % unit.unit_name.to_upper(), Color(1.0, 0.45, 0.30))
	else:
		kills += 1
		if unit == squad_focus_target:
			squad_focus_target = null
		morale = clampf(morale + 5.5, 0.0, 100.0)
		if hero.weapon_style == "greatsword":
			for e in enemies:
				if is_instance_valid(e) and e.alive and e != unit and unit.global_position.distance_to(e.global_position) <= 5.5:
					e.add_posture(28.0)
			_spawn_float_text(unit.global_position + Vector3(0.0, 2.5, 0.0), "CHOQUE DE MEDO!", Color(1.0, 0.52, 0.20), 1.0)

		# Checagem de queda de Chefes de todas as 6 batalhas!
		if unit.is_boss_role():
			last_defeated_boss = unit
		if unit == alferes:
			gaspar_defeated = true
			_end_duel_circle(false)
			morale = 100.0
			camera_shake_requested.emit(0.85)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.85, 0.24), 5.2)
			_finish_battle("cabo_distinction" if (is_cabo_player and b11_archers_cleared_bonus) else "promoted")
		elif unit == captain_valerio:
			valerio_defeated = true
			morale = 100.0
			camera_shake_requested.emit(0.90)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.85, 0.24), 5.6)
			if is_cabo_player:
				var sq_alive := get_cabo_squad_alive_count()
				_finish_battle("cabo_distinction" if (wagons_burned >= 2 and sq_alive >= 2) else "basic_victory")
			else:
				_finish_battle("promoted" if wagons_burned >= 2 else "basic_victory")
		elif unit.role == "captain_duarte":
			duarte_defeated = true
			_end_duel_circle(false)
			morale = 100.0
			camera_shake_requested.emit(0.90)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.6, 0.0), Color(1.0, 0.85, 0.24), 5.6)
			if hill_flag_captured:
				_finish_battle("promoted" if rank_order < 2 else "cabo_distinction")
			else:
				audio.play_sfx("morale", -2.5)
				alert_triggered.emit("CAPITAO DUARTE DERROTADO! Tome o Estandarte da Colina Vermelha no cume para selar a promocao!", Color(0.98, 0.86, 0.34))
		elif unit.role == "marechal_severino":
			severino_defeated = true
			morale = 100.0
			camera_shake_requested.emit(0.95)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.8, 0.0), Color(0.82, 0.90, 1.0), 6.0)
			var sq_alive := get_cabo_squad_alive_count()
			var half_ok := (sq_alive >= maxi(1, int(ceil(float(initial_squad_count) * 0.5)))) if is_cabo_player else (_count_alive_allies() >= 3)
			if b21_line1_broken and b21_line2_broken and half_ok:
				_finish_battle("promoted" if rank_order < 3 else "cabo_distinction")
			else:
				_finish_battle("basic_victory")
		elif unit.role == "dona_catarina":
			catarina_defeated = true
			_end_duel_circle(false)
			morale = 100.0
			camera_shake_requested.emit(0.95)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.8, 0.0), Color(0.32, 0.96, 0.52), 6.0)
			if outposts_destroyed >= 3:
				_finish_battle("promoted" if rank_order < 4 else "cabo_distinction")
			else:
				_finish_battle("basic_victory")
		elif unit.role == "baltazar_aguas":
			baltazar_defeated = true
			_end_duel_circle(false)
			morale = 100.0
			camera_shake_requested.emit(0.98)
			_spawn_burst(unit.global_position + Vector3(0.0, 1.8, 0.0), Color(0.24, 0.92, 0.94), 6.2)
			if wagons_burned >= 2:
				_finish_battle("promoted" if rank_order < 4 else "cabo_distinction")
			else:
				_finish_battle("basic_victory")
		elif unit.role == "dom_henrique":
			henrique_defeated = true
			_end_duel_circle(false)
			morale = 100.0
			camera_shake_requested.emit(1.15)
			_spawn_burst(unit.global_position + Vector3(0.0, 2.2, 0.0), Color(1.0, 0.86, 0.28), 7.2)
			_finish_battle("promoted" if rank_order < 4 else "cabo_distinction")


func _count_alive_allies() -> int:
	var n := 0
	for a in allies:
		if is_instance_valid(a) and a.alive:
			n += 1
	return n


func _compute_squad_respawn_pos() -> Dictionary:
	var sum_pos := Vector3.ZERO
	var cnt := 0
	var anchor_name := ""
	if bento and is_instance_valid(bento) and bento.alive and not bento.panicked:
		sum_pos += bento.global_position
		cnt += 1
		anchor_name = bento.unit_name
	elif sergeant and is_instance_valid(sergeant) and sergeant.alive:
		sum_pos += sergeant.global_position
		cnt += 1
		anchor_name = sergeant.unit_name
	for a in allies:
		if is_instance_valid(a) and a.alive and not a.panicked:
			sum_pos += a.global_position
			cnt += 1
	if cnt == 0:
		return {"available": false, "pos": get_medic_pos(), "label": "Sem pelotao firme no front"}
	var avg := sum_pos / float(cnt)
	var safe_back := VauTerrain.clamp_to_map(avg + Vector3(0.0, 0.0, 5.5))
	var lbl := "Retaguarda do Pelotao (perto de %s)" % anchor_name if not anchor_name.is_empty() else "Retaguarda do Pelotao (%d aliados)" % cnt
	return {"available": true, "pos": safe_back, "label": lbl}


func _on_hero_downed() -> void:
	tactical_eye_active = false
	tactical_eye_timer = 0.0
	if medic_charges > 0:
		awaiting_revive_choice = true
		audio.battle_active = false
		var next_w := medic_used_count + 1
		var new_hp_mult := maxf(0.55, 1.0 - float(next_w) * 0.20)
		var new_max_hp := int(round(hero.base_max_hp * new_hp_mult))
		var hp_pen_pct := int(round((1.0 - new_hp_mult) * 100.0))
		var dmg_pen_pct := int(round((1.0 - maxf(0.76, 1.0 - float(next_w) * 0.10)) * 100.0))
		var spd_pen_pct := int(round((1.0 - maxf(0.84, 1.0 - float(next_w) * 0.06)) * 100.0))
		var squad_opt := _compute_squad_respawn_pos()
		hero_downed_decision.emit({
			"charges_now": medic_charges,
			"charges_after": medic_charges - 1,
			"medic_max": medic_max_charges,
			"next_wounded_level": next_w,
			"old_max_hp": int(round(hero.max_hp)),
			"new_max_hp": new_max_hp,
			"hp_penalty_pct": hp_pen_pct,
			"dmg_penalty_pct": dmg_pen_pct,
			"spd_penalty_pct": spd_pen_pct,
			"morale_now": int(round(morale)),
			"morale_after": int(round(clampf(morale - 12.0, 5.0, 100.0))),
			"medic_label": "Tenda do Medico (Margem Sul · Local Seguro)",
			"squad_available": bool(squad_opt["available"]),
			"squad_label": str(squad_opt["label"]),
		})
	else:
		_finish_battle("defeat")


func confirm_revive(spawn_choice: String) -> void:
	if not awaiting_revive_choice or medic_charges <= 0:
		return
	awaiting_revive_choice = false
	medic_charges -= 1
	medic_used_count += 1

	var spawn_pos := get_medic_pos()
	var place_txt := "Tenda do Medico (Margem Sul)"
	if spawn_choice == "squad":
		var squad_opt := _compute_squad_respawn_pos()
		if bool(squad_opt["available"]):
			spawn_pos = squad_opt["pos"]
			place_txt = str(squad_opt["label"])

	_end_duel_circle(active_boss != null and is_instance_valid(active_boss) and active_boss.hp > active_boss.max_hp * 0.50)

	audio.battle_active = true
	audio.play_sfx("medic", -3.0)
	hero.revive_at_medic(spawn_pos, medic_used_count)
	morale = clampf(morale - 12.0, 5.0, 100.0)
	_spawn_burst(spawn_pos + Vector3(0.0, 1.4, 0.0), Color(0.35, 0.95, 0.55), 3.2)

	var regrouped := 0
	var sgt_dead := sergeant == null or not is_instance_valid(sergeant) or not sergeant.alive
	if rallied_squad or sgt_dead or spawn_choice == "squad":
		for a in allies:
			if is_instance_valid(a) and a.alive and not a.panicked and a.role != "sergeant":
				a.order_regroup(4.5)
				regrouped += 1

	var follow_note := " · %d aliados reagrupando com voce!" % regrouped if regrouped > 0 else " · Aperte [R] para chamar aliados!"
	alert_triggered.emit(
		"RETORNO FERIDO em %s (Vida %d · Restam %d cargas)%s" % [place_txt, int(hero.max_hp), medic_charges, follow_note],
		Color(1.0, 0.78, 0.28)
	)
	hero_revived_confirmed.emit()


func confirm_retreat_defeat() -> void:
	awaiting_revive_choice = false
	_finish_battle("defeat")


func _spawn_arrow_volley(lead_shot := false) -> void:
	var lead := hero.forward_dir * 4.2 if lead_shot else Vector3.ZERO
	var aim := hero.global_position + lead + Vector3(randf_range(-2.6, 2.6), 0.0, randf_range(-2.6, 2.6))
	var impact := VauTerrain.clamp_to_map(aim + WIND_DRIFT)
	var radius := 4.7 if difficulty_mode == "veterano" else 4.4

	var ring := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = 0.06
	ring.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.32, 0.14, 0.42)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.98, 0.34, 0.14)
	mat.emission_energy_multiplier = 1.35
	ring.material_override = mat
	ring.position = impact + Vector3(0.0, 0.10, 0.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)

	var shafts := Node3D.new()
	shafts.position = impact + Vector3(-WIND_DRIFT.x, 22.0, -5.0)
	var amat := VisualFactory.get_mat("arrow_shaft", Color(0.96, 0.84, 0.42), 0.4, 0.2, 0.6)
	for i in range(12):
		var a := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.06, 1.35, 0.06)
		a.mesh = box
		a.material_override = amat
		var ang := randf_range(0.0, TAU)
		var r := randf_range(0.3, radius * 0.85)
		a.position = Vector3(cos(ang) * r, randf_range(-1.5, 1.5), sin(ang) * r)
		a.rotation_degrees = Vector3(14.0, 0.0, -14.0)
		shafts.add_child(a)
	add_child(shafts)

	var dur := 1.55 if difficulty_mode == "veterano" else 1.75
	audio.play_sfx("arrows", -8.0)
	volleys.append({"pos": impact, "radius": radius, "timer": dur, "duration": dur, "ring": ring, "shafts": shafts})


func _step_volleys(delta: float) -> void:
	var kept: Array[Dictionary] = []
	var arrow_dmg := 35.0 if difficulty_mode == "veterano" else 28.0
	var ally_sab_mult := 0.70 if enemy_archers_sabotaged else 1.0
	for v in volleys:
		v["timer"] = float(v["timer"]) - delta
		var prog := 1.0 - clampf(float(v["timer"]) / float(v["duration"]), 0.0, 1.0)
		var impact: Vector3 = v["pos"]
		var shafts: Variant = v["shafts"]
		if is_instance_valid(shafts):
			(shafts as Node3D).position = (impact + Vector3(-WIND_DRIFT.x, 22.0, -5.0)).lerp(impact + Vector3(0.0, 0.6, 0.0), prog)

		if float(v["timer"]) <= 0.0:
			var rad: float = float(v["radius"])
			if hero.alive and hero.global_position.distance_to(impact) <= rad:
				var ares := hero.take_damage(arrow_dmg, impact, null, false, true, false)
				if ares == "hit":
					damage_flash_requested.emit(0.55)
					camera_shake_requested.emit(0.35)
					var shown_dmg := int(round(arrow_dmg * clampf(1.0 - hero.arrow_defense_mod, 0.35, 1.35)))
					_spawn_float_text(hero.global_position + Vector3(0.0, 2.6, 0.0), "FLECHADA! -%d" % shown_dmg, Color(1.0, 0.34, 0.20), 1.15)
			for a in allies:
				if is_instance_valid(a) and a.alive and a.global_position.distance_to(impact) <= rad:
					var ally_arrow_dmg := (3.5 if (a.in_cabo_squad and formation_mode == "shieldwall") else 14.0) * ally_sab_mult
					a.take_damage(ally_arrow_dmg, impact, false)
			if is_instance_valid(v["ring"]):
				(v["ring"] as Node).queue_free()
			if is_instance_valid(shafts):
				(shafts as Node).queue_free()
		else:
			kept.append(v)
	volleys = kept


func _spawn_burst(pos: Vector3, col: Color, max_r: float) -> void:
	# Anel de onda de choque horizontal nitido (substitui esfera translucida)
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.22
	t.outer_radius = 0.34
	t.rings = 20
	t.ring_segments = 6
	m.mesh = t
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(col.r, col.g, col.b, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mat
	m.position = Vector3(pos.x, VauTerrain.get_height(pos.x, pos.z) + 0.22, pos.z)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	fx_bursts.append({"node": m, "mat": mat, "timer": 0.26, "dur": 0.26, "max_r": minf(max_r * 1.15, 4.2)})


func _spawn_sparks(pos: Vector3, dir: Vector3, col: Color, count := 8, speed_mult := 1.0) -> void:
	# Faiscas metalicas direcionais e estilhas com gravidade real
	var base_d := dir
	base_d.y = 0.0
	if base_d.length() < 0.05:
		base_d = Vector3(0.0, 0.0, -1.0)
	else:
		base_d = base_d.normalized()
	for i in range(count):
		var sp := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.045, 0.045, randf_range(0.22, 0.42))
		sp.mesh = b
		var smat := StandardMaterial3D.new()
		smat.albedo_color = col
		smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		smat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sp.material_override = smat
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sp.position = pos + Vector3(randf_range(-0.18, 0.18), randf_range(-0.15, 0.22), randf_range(-0.18, 0.18))
		add_child(sp)
		var spread := Vector3(randf_range(-1.0, 1.0), randf_range(0.35, 1.35), randf_range(-1.0, 1.0)).normalized()
		var vel := (base_d * 0.65 + spread * 0.95).normalized() * randf_range(4.8, 10.5) * speed_mult
		var dur := randf_range(0.20, 0.36)
		fx_sparks.append({"node": sp, "mat": smat, "vel": vel, "timer": dur, "dur": dur})


func _step_fx(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for fx in fx_bursts:
		fx["timer"] = float(fx["timer"]) - delta
		var fx_node: Variant = fx["node"]
		if float(fx["timer"]) <= 0.0 or not is_instance_valid(fx_node):
			if is_instance_valid(fx_node):
				(fx_node as Node).queue_free()
		else:
			var prog := 1.0 - float(fx["timer"]) / float(fx["dur"])
			var eased := 1.0 - pow(1.0 - prog, 2.2)
			var sc := lerpf(0.65, float(fx["max_r"]), eased)
			(fx_node as Node3D).scale = Vector3(sc, 0.45, sc)
			fx["mat"].albedo_color.a = (1.0 - prog) * 0.68
			kept.append(fx)
	fx_bursts = kept

	var kept_sp: Array[Dictionary] = []
	for sp in fx_sparks:
		sp["timer"] = float(sp["timer"]) - delta
		var sp_node: Variant = sp["node"]
		if float(sp["timer"]) <= 0.0 or not is_instance_valid(sp_node):
			if is_instance_valid(sp_node):
				(sp_node as Node).queue_free()
		else:
			var n := sp_node as Node3D
			var v: Vector3 = sp["vel"]
			v.y -= 18.0 * delta
			sp["vel"] = v
			n.position += v * delta
			if v.length() > 0.2:
				n.look_at(n.position + v, Vector3.UP)
			var prog := 1.0 - float(sp["timer"]) / float(sp["dur"])
			sp["mat"].albedo_color.a = 1.0 - prog
			kept_sp.append(sp)
	fx_sparks = kept_sp


func _spawn_float_text(pos: Vector3, txt: String, col: Color, scale_mult := 1.0) -> void:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.font_size = int(round(24.0 * minf(scale_mult, 1.22)))
	lbl.outline_size = 4
	lbl.modulate = col
	lbl.outline_modulate = Color(0.05, 0.04, 0.04, 0.92)
	lbl.pixel_size = 0.0046
	lbl.position = pos + Vector3(randf_range(-0.26, 0.26), 0.0, randf_range(-0.14, 0.14))
	add_child(lbl)
	float_texts.append({"node": lbl, "timer": 0.72, "dur": 0.72})


func _step_float_texts(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for ft in float_texts:
		ft["timer"] = float(ft["timer"]) - delta
		var lbl: Label3D = ft["node"]
		if float(ft["timer"]) <= 0.0 or not is_instance_valid(lbl):
			if is_instance_valid(lbl):
				lbl.queue_free()
		else:
			lbl.position.y += delta * 1.45
			var alpha := clampf(float(ft["timer"]) / 0.35, 0.0, 1.0)
			lbl.modulate.a = alpha
			kept.append(ft)
	float_texts = kept


func _finish_battle(result_type: String) -> void:
	state = "ended"
	duel_active = false
	tactical_eye_active = false
	tactical_eye_timer = 0.0
	audio.battle_active = false
	audio.set_rain_active(false)
	audio.set_combat_intensity(0.0)
	boss_updated.emit("", 0.0, 1.0, 0.0, 1.0, false, false, false)

	var survivors := 0
	var bento_alive := false
	var sgt_alive_end := sergeant != null and is_instance_valid(sergeant) and sergeant.alive
	var cabo_sq_alive := get_cabo_squad_alive_count()
	for a in allies:
		if is_instance_valid(a) and a.alive and a.role in ["bento", "recruit", "ally_shield", "squad_veteran"]:
			survivors += 1
			if a.role == "bento":
				bento_alive = true

	var prof := hero.get_weapon_profile()
	var bdata := StoryData.get_battle(battle_id)
	var base_fama := 0
	if battle_id in ["1.1", "1.2"]:
		if result_type == "cabo_distinction":
			base_fama = 65
		elif result_type == "promoted":
			base_fama = 50 if battle_id == "1.2" else 45
		elif result_type == "basic_victory":
			base_fama = 24 if (battle_id == "1.2" and is_cabo_player) else 14
		if battle_id == "1.1" and sgt_alive_end and result_type != "defeat":
			base_fama += 15
		if battle_id == "1.1" and b11_archers_cleared_bonus and result_type != "defeat":
			base_fama += 20
	else:
		if result_type in ["promoted", "cabo_distinction"]:
			base_fama = int(bdata.get("reward_fame_feat", 90))
		elif result_type == "basic_victory":
			base_fama = int(bdata.get("reward_fame_basic", 40))

	var final_fama := int(round(float(base_fama) * 1.25)) if difficulty_mode == "veterano" else base_fama
	var summary := {
		"battle_id": battle_id,
		"played_as_cabo": is_cabo_player,
		"rank_order": rank_order,
		"difficulty": difficulty_mode,
		"weapon_name": prof["name"],
		"weapon_mastery_lvl": hero.get_mastery_level(),
		"weapon_mastery_xp": int(hero.weapon_mastery[hero.weapon_style]),
		"kills": kills,
		"parries": parries_landed,
		"ripostes": ripostes_landed,
		"heavy_hits": heavy_hits_landed,
		"flank_hits": flank_hits_landed,
		"executions": executions_landed,
		"skills": skills_used,
		"medic_used": medic_used_count,
		"rallied": rallied_squad,
		"survivors": survivors,
		"cabo_squad_alive": cabo_sq_alive,
		"wagons_burned": wagons_burned,
		"wagons_total": outposts_total,
		"hill_flag_captured": hill_flag_captured,
		"b11_archers_cleared": b11_archers_cleared_bonus,
		"bento_alive": bento_alive,
		"sergeant_alive": sgt_alive_end,
		"time": int(round(battle_elapsed)),
		"fama_ganha": final_fama,
	}
	battle_ended.emit(result_type, summary)


func _count_role(list: Array[VauUnit], role_name: String) -> int:
	var n := 0
	for u in list:
		if is_instance_valid(u) and u.alive and u.role == role_name:
			n += 1
	return n


func _count_non_archers(list: Array[VauUnit]) -> int:
	var n := 0
	for u in list:
		if is_instance_valid(u) and u.alive and u.role != "archer":
			n += 1
	return n


func _count_panicked() -> int:
	var n := 0
	for a in allies:
		if is_instance_valid(a) and a.alive and a.panicked:
			n += 1
	return n


func _emit_stats(lock_target: Variant = null) -> void:
	var allies_alive := 0
	for a in allies:
		if is_instance_valid(a) and a.alive:
			allies_alive += 1
	var enemies_alive := 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			enemies_alive += 1

	var prof := hero.get_weapon_profile()
	var skills_raw: Array = prof["skills"]
	var skills_info: Array[Dictionary] = []
	for i in range(3):
		var sk: Dictionary = skills_raw[i]
		skills_info.append({
			"slot": i,
			"name": str(sk["name"]),
			"short": str(sk["short"]),
			"cost": float(sk["cost"]),
			"cd": hero.skill_cooldowns[i],
			"max_cd": float(sk["cd"]),
			"ready": hero.can_use_skill(i),
		})

	var lock_valid := is_instance_valid(lock_target) and lock_target is VauUnit and (lock_target as VauUnit).alive
	var lock_u: VauUnit = (lock_target as VauUnit) if lock_valid else null
	var boss_pos := active_boss.global_position if (is_instance_valid(active_boss) and active_boss.alive) else Vector3.INF
	var flag_pos_out := hill_flag_pos if (is_instance_valid(hill_flag_node) and not hill_flag_captured) else Vector3.INF

	stats_updated.emit({
		"battle_id": battle_id,
		"state": state,
		"difficulty": difficulty_mode,
		"is_cabo": is_cabo_player,
		"rank_order": rank_order,
		"rank_short": campaign_rank_short,
		"fame": campaign_fame,
		"has_horse": hero.has_horse_unlocked,
		"is_mounted": hero.is_mounted,
		"specialization": specialization,
		"warcry_active": hero.warcry_aura_timer > 0.0,
		"maneuver_active": hero.maneuver_dr_timer > 0.0,
		"pre_battle_plan": pre_battle_plan,
		"formation_mode": formation_mode,
		"tactical_eye_active": tactical_eye_active,
		"tactical_eye_timer": tactical_eye_timer,
		"tactical_eye_charges": tactical_eye_charges,
		"tactical_eye_max": tactical_eye_max,
		"squad_order_active": squad_order_active,
		"squad_focus_name": squad_focus_target.unit_name if (is_instance_valid(squad_focus_target) and squad_focus_target.alive) else "",
		"cabo_squad_alive": get_cabo_squad_alive_count(),
		"wagons_burned": wagons_burned,
		"wagons_total": outposts_total,
		"wagons_list": arrow_wagons,
		"hill_flag_pos": flag_pos_out,
		"hill_flag_captured": hill_flag_captured,
		"active_boss_pos": boss_pos,
		"allies_alive": allies_alive,
		"enemies_alive": enemies_alive,
		"panicked_count": _count_panicked(),
		"morale": morale,
		"medic_charges": medic_charges,
		"medic_max": medic_max_charges,
		"hero_hp": hero.hp,
		"hero_max_hp": hero.max_hp,
		"hero_stamina": hero.stamina,
		"hero_max_stamina": hero.max_stamina,
		"wounded_level": hero.wounded_level,
		"impetus": hero.impetus,
		"skills_info": skills_info,
		"weapon_style": hero.weapon_style,
		"weapon_name": prof["name"],
		"passive_name": prof["passive_name"],
		"mastery_lvl": hero.get_mastery_level(),
		"in_mud": hero.in_mud,
		"in_woods": hero.in_woods,
		"is_blocking": hero.is_blocking,
		"riposte_ready": hero.is_riposte_ready(),
		"heavy_charge": hero.get_heavy_charge_ratio(),
		"bastion_active": hero.bastion_timer > 0.0,
		"brace_active": hero.brace_timer > 0.0,
		"hyper_armor": hero.hyper_armor_timer > 0.0,
		"guard_broken": hero.guard_break_timer > 0.0,
		"duel_active": duel_active,
		"lock_active": lock_valid,
		"lock_name": lock_u.unit_name if lock_u != null else "",
		"lock_hp": lock_u.hp if lock_u != null else 0.0,
		"lock_max_hp": lock_u.max_hp if lock_u != null else 1.0,
		"lock_posture": lock_u.posture if lock_u != null else 0.0,
		"lock_max_posture": lock_u.max_posture if lock_u != null else 1.0,
		"fh_active": hero.lock_duel_active and lock_valid,
		"fh_hero_stance": hero.stance_dir,
		"fh_enemy_guard": lock_u.guard_dir if lock_u != null else "top",
		"fh_enemy_attacking": (lock_u.windup_active and lock_u.windup_target == hero) if lock_u != null else false,
		"fh_enemy_attack_dir": lock_u.attack_dir if lock_u != null else "top",
		"fh_enemy_progress": lock_u.get_windup_progress() if lock_u != null else 0.0,
		"fh_enemy_parry_flash": (lock_u.is_in_parry_window() and lock_u.windup_target == hero) if lock_u != null else false,
		"fh_enemy_unblockable": lock_u.windup_unblockable if lock_u != null else false,
		"fh_enemy_gb": ((lock_u.windup_active and lock_u.windup_is_gb and lock_u.windup_target == hero) if lock_u != null else false) or (hero.incoming_gb_counter_timer > 0.0),
		"fh_can_feint": hero.can_feint(),
		"fh_feedback": hero.last_duel_feedback,
		"fh_target_pos": (lock_u.global_position + Vector3(0.0, 1.75 if not lock_u.is_mounted_boss else 2.55, 0.0)) if lock_u != null else Vector3.ZERO,
		"hero_pos": hero.global_position,
		"allies_list": allies,
		"enemies_list": enemies,
		"medic_pos": get_medic_pos(),
		"alferes_pos": alferes.global_position if (is_instance_valid(alferes) and alferes.alive) else boss_pos,
	})

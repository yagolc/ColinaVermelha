class_name VauUnit
extends Node3D

## Unidades 3D de COROA DO PLANALTO (Atos I, II e III):
## Aliados (Teodoro, Bento, Veteranos, Escudeiros, Recrutas), Tropas Rivais de todas as Capitanias
## (Batedores, Escudeiros, Arqueiros, Cavaleiros de Elite, Destruidores Pesados) e Chefes Lendarios
## (Alferes Gaspar, Capitao Valerio, Capitao Duarte, General Lourenco, Marechal Severino,
## Dona Catarina da Mata e Grao-General Dom Henrique a cavalo).
## Inclui driver real de animacoes KayKit GLB (com fallback procedural), Barra de Postura,
## claroes de Parry, Marca Tatica (Leitura de Brecha), Circulo de Duelo e Trava de Mira.

signal unit_died(unit: VauUnit)
signal posture_broken(unit: VauUnit)
signal attack_landed(attacker: VauUnit, target: Node3D, damage: float, unblockable: bool, is_charge: bool, is_shield_bash: bool, attack_dir: String, is_guard_break: bool)
signal heavy_slam_impact(attacker: VauUnit, pos: Vector3, radius: float, damage: float, attack_dir: String)
signal boss_event(unit: VauUnit, event_id: String)

var role := "scout"
var faction_id := ""
var is_ally := false
var in_cabo_squad := false
var squad_slot := -1 # 0..4+ para os membros do Esquadrao/Companhia sob comando direto
var hidden_in_woods := false
var unit_name := ""
var slot_index := 0
var difficulty_mode := "padrao" # padrao, veterano

# Conquista estilo Dynasty Warriors: Setor/Base de origem, Capitao de Setor e Contra-Ataque
var home_base_id := ""
var home_base_pos := Vector3.INF
var is_sector_captain := false
var raid_target_pos := Vector3.INF
var march_target_pos := Vector3.INF

var max_hp := 72.0
var hp := 72.0
var max_posture := 75.0
var posture := 0.0
var posture_decay_delay := 0.0

var base_speed := 6.6
var attack_damage := 16.0
var attack_range := 2.55
var attack_cooldown := 1.28
var attack_timer := 0.45
var alive := true
var has_shield_intact := false
var flank_side := 1.0 # -1 esquerda ou +1 direita para batedores cercarem

var panicked := false
var rallied := false
var regroup_timer := 0.0
var stagger_timer := 0.0
var knockback := Vector3.ZERO
var hit_flash_timer := 0.0
var swing_anim := 0.0
var walk_phase := 0.0
var death_timer := 0.0

# Marca Tatica Suprema (Estrategista: Leitura de Brecha)
var marked_timer := 0.0
var marked_crit_mult := 1.0

# Estados de aviso (telegrafado) para leitura nitida de Parry vs Esquiva
var windup_active := false
var windup_timer := 0.0
var windup_duration := 0.44
var windup_unblockable := false
var windup_is_charge := false
var windup_is_bash := false
var windup_is_gb := false
var windup_target: Node3D = null

# Sistema Direcional estilo For Honor (Esquerda / Cima / Direita)
var guard_dir := "top" # left, top, right
var attack_dir := "top" # left, top, right
var guard_switch_timer := 1.2
var gb_cd_timer := 4.5
var feint_baited_timer := 0.0
var gb_vulnerable_timer := 0.0
var boss_combo_left := 0
var boss_enraged := false
var boss_hits_taken_streak := 0
var boss_feint_cd := 0.0
var strategist_taunt_cd := 0.0
var strategist_summon_cd := 7.5
var catarina_ambush_triggered := false
var baltazar_guard_called := false
var shield_bash_cd := 2.6
var heavy_cd_timer := 4.6
var charge_cd_timer := 2.8
var heavy_radius := 4.8

# Rig 3D + Driver KayKit GLB + Montaria de Chefe
var rig_root: Node3D
var body_pivot: Node3D
var weapon_pivot: Node3D
var shield_pivot: Node3D
var banner_node: Node3D
var anim_player: AnimationPlayer = null
var anim_map: Dictionary = {}
var uses_glb := false
var model_node: Node3D = null
var _cur_anim_state := ""
var _anim_lock_timer := 0.0
var _death_anim_played := false
var _hit_overlay_mat: StandardMaterial3D = null
var _hit_overlay_timer := 0.0
var _hit_recoil_pitch := 0.0
var _hit_recoil_roll := 0.0
var horse_node: Node3D = null
var is_mounted_boss := false
var fame_aura_ring: MeshInstance3D = null
var fame_aura_mat: StandardMaterial3D = null

var hp_bar_fill: MeshInstance3D
var posture_bar_fill: MeshInstance3D
var telegraph_ring: MeshInstance3D
var telegraph_mat: StandardMaterial3D
var parry_glint: MeshInstance3D
var parry_glint_mat: StandardMaterial3D
var status_marker: MeshInstance3D
var status_mat: StandardMaterial3D
var lock_marker: MeshInstance3D
var mark_ring: MeshInstance3D
var mark_ring_mat: StandardMaterial3D
var tactical_beacon: MeshInstance3D
var tactical_beacon_mat: StandardMaterial3D
var formation_mode := "none"


func is_boss_role() -> bool:
	return role in [
		"alferes",
		"captain_strategist",
		"captain_duarte",
		"general_lourenco",
		"marechal_severino",
		"dona_catarina",
		"baltazar_aguas",
		"dom_henrique",
	]


func is_officer_or_boss() -> bool:
	return is_boss_role() or is_sector_captain or role == "sector_captain"


func setup(p_role: String, p_is_ally: bool, p_slot: int, p_difficulty := "padrao", p_faction_id := "") -> void:
	role = p_role
	is_ally = p_is_ally
	slot_index = p_slot
	difficulty_mode = p_difficulty
	if p_faction_id.is_empty():
		faction_id = "coroa_planalto" if is_ally else "sertao_vermelho"
	else:
		faction_id = p_faction_id
	flank_side = -1.0 if (p_slot % 2 == 0) else 1.0
	walk_phase = randf_range(0.0, TAU)

	var is_vet := (difficulty_mode == "veterano")
	var e_hp_m := 1.22 if is_vet else 1.0
	var e_dmg_m := 1.28 if is_vet else 1.0
	var e_cd_m := 0.84 if is_vet else 1.0

	match role:
		"sergeant":
			max_hp = 390.0
			max_posture = 140.0
			base_speed = 5.2
			attack_damage = 19.0
			attack_range = 2.75
			attack_cooldown = 1.65
			unit_name = "Sargento Teodoro"
		"bento":
			max_hp = 240.0
			max_posture = 115.0
			base_speed = 5.6
			attack_damage = 18.0
			attack_range = 2.65
			attack_cooldown = 1.55
			unit_name = "Bento"
		"squad_veteran":
			max_hp = 190.0
			max_posture = 110.0
			base_speed = 5.3
			attack_damage = 16.0
			attack_range = 2.60
			attack_cooldown = 1.68
			has_shield_intact = true
			unit_name = "Veterano do Esquadrao"
		"ally_shield":
			max_hp = 185.0
			max_posture = 105.0
			base_speed = 4.4
			attack_damage = 13.0
			attack_cooldown = 1.80
			has_shield_intact = true
			unit_name = "Escudeiro do Planalto"
		"recruit":
			max_hp = 132.0
			max_posture = 78.0
			base_speed = 5.2
			attack_damage = 13.0
			attack_cooldown = 1.70
			unit_name = "Recruta"
		"ally_footman":
			max_hp = 104.0
			max_posture = 62.0
			base_speed = 5.3
			attack_damage = 11.0
			attack_cooldown = 1.85
			unit_name = "Soldado da Coroa"
		"footman":
			max_hp = 38.0 * e_hp_m
			max_posture = 38.0 * e_hp_m
			base_speed = 4.9 if is_vet else 4.6
			attack_damage = 11.0 * e_dmg_m
			attack_cooldown = 2.35 * e_cd_m
			unit_name = _faction_troop_name("Soldado")
		"sector_captain":
			is_sector_captain = true
			max_hp = 265.0 * e_hp_m
			max_posture = 118.0 * e_hp_m
			base_speed = 5.5 if is_vet else 5.2
			attack_damage = 23.0 * e_dmg_m
			attack_range = 2.95
			attack_cooldown = 1.62 * e_cd_m
			has_shield_intact = (p_slot % 2 == 0)
			heavy_radius = 4.3
			unit_name = _faction_troop_name("Capitao")
		"scout":
			max_hp = 68.0 * e_hp_m
			max_posture = 55.0 * e_hp_m
			base_speed = 5.4 if is_vet else 5.0
			attack_damage = 18.0 * e_dmg_m
			attack_cooldown = 1.72 * e_cd_m
			unit_name = _faction_troop_name("Batedor")
		"shield_enemy":
			max_hp = 118.0 * e_hp_m
			max_posture = 85.0 * e_hp_m
			base_speed = 4.3 if is_vet else 4.0
			attack_damage = 21.0 * e_dmg_m
			attack_cooldown = 1.94 * e_cd_m
			has_shield_intact = true
			unit_name = _faction_troop_name("Escudeiro")
		"archer":
			max_hp = 52.0 * e_hp_m
			max_posture = 42.0 * e_hp_m
			base_speed = 4.1
			attack_damage = 14.0 * e_dmg_m
			attack_cooldown = 1.90 * e_cd_m
			unit_name = "Besteiro Imperial" if faction_id == "costa_alta" else _faction_troop_name("Arqueiro")
		"elite_knight":
			max_hp = 175.0 * e_hp_m
			max_posture = 115.0 * e_hp_m
			base_speed = 4.8 if is_vet else 4.5
			attack_damage = 25.0 * e_dmg_m
			attack_range = 2.75
			attack_cooldown = 1.76 * e_cd_m
			has_shield_intact = true
			unit_name = "Guarda Imperial" if faction_id == "costa_alta" else _faction_troop_name("Cavaleiro de Elite")
		"heavy_brute":
			max_hp = 165.0 * e_hp_m
			max_posture = 98.0 * e_hp_m
			base_speed = 4.6 if is_vet else 4.3
			attack_damage = 30.0 * e_dmg_m
			attack_range = 3.10
			attack_cooldown = 2.02 * e_cd_m
			has_shield_intact = false
			heavy_radius = 4.0
			unit_name = _faction_troop_name("Destruidor")
		"alferes":
			max_hp = 460.0 * e_hp_m
			max_posture = 150.0 * e_hp_m
			base_speed = 5.9 if is_vet else 5.5
			attack_damage = 27.0 * e_dmg_m
			attack_range = 3.50
			attack_cooldown = 1.62 * e_cd_m
			heavy_radius = 5.0
			unit_name = "Alferes Gaspar"
		"captain_strategist":
			max_hp = 410.0 * e_hp_m
			max_posture = 138.0 * e_hp_m
			base_speed = 5.6 if is_vet else 5.3
			attack_damage = 25.0 * e_dmg_m
			attack_range = 2.95
			attack_cooldown = 1.68 * e_cd_m
			has_shield_intact = true
			heavy_radius = 4.5
			unit_name = "Capitao Valerio"
		"captain_duarte":
			max_hp = 500.0 * e_hp_m
			max_posture = 160.0 * e_hp_m
			base_speed = 6.1 if is_vet else 5.7
			attack_damage = 29.0 * e_dmg_m
			attack_range = 3.35
			attack_cooldown = 1.56 * e_cd_m
			has_shield_intact = true
			heavy_radius = 5.2
			unit_name = "Capitao Duarte"
		"general_lourenco":
			max_hp = 460.0 * e_hp_m
			max_posture = 145.0 * e_hp_m
			base_speed = 5.7 if is_vet else 5.3
			attack_damage = 28.0 * e_dmg_m
			attack_range = 3.60
			attack_cooldown = 1.64 * e_cd_m
			heavy_radius = 5.0
			unit_name = "General Dom Lourenco"
		"marechal_severino":
			max_hp = 560.0 * e_hp_m
			max_posture = 175.0 * e_hp_m
			base_speed = 5.2 if is_vet else 4.8
			attack_damage = 30.0 * e_dmg_m
			attack_range = 3.15
			attack_cooldown = 1.68 * e_cd_m
			has_shield_intact = true
			heavy_radius = 5.6
			unit_name = "Marechal Severino"
		"dona_catarina":
			max_hp = 470.0 * e_hp_m
			max_posture = 140.0 * e_hp_m
			base_speed = 6.8 if is_vet else 6.3
			attack_damage = 26.0 * e_dmg_m
			attack_range = 2.95
			attack_cooldown = 1.40 * e_cd_m
			has_shield_intact = false
			heavy_radius = 4.6
			unit_name = "Dona Catarina da Mata"
		"baltazar_aguas":
			max_hp = 580.0 * e_hp_m
			max_posture = 172.0 * e_hp_m
			base_speed = 6.0 if is_vet else 5.6
			attack_damage = 30.0 * e_dmg_m
			attack_range = 3.55
			attack_cooldown = 1.54 * e_cd_m
			has_shield_intact = false
			heavy_radius = 5.2
			unit_name = "Baltazar das Aguas"
		"dom_henrique":
			max_hp = 720.0 * e_hp_m
			max_posture = 205.0 * e_hp_m
			base_speed = 7.3 if is_vet else 6.8
			attack_damage = 34.0 * e_dmg_m
			attack_range = 4.00
			attack_cooldown = 1.50 * e_cd_m
			has_shield_intact = false
			heavy_radius = 6.2
			unit_name = "Grao-General Dom Henrique"

	hp = max_hp
	posture = 0.0
	_build_visuals()


func _faction_troop_name(base_title: String) -> String:
	match faction_id:
		"serra_negra":
			return "%s da Serra Negra" % base_title
		"mata_fechada":
			return "%s da Mata" % base_title
		"confederacao_aguas":
			return "%s das Aguas" % base_title
		"costa_alta":
			return "%s Imperial" % base_title
		_:
			return "%s do Sertao" % base_title


func _resolve_unit_anim(logical_state: String) -> String:
	if anim_map.has(logical_state):
		return logical_state
	match logical_state:
		"attack_2":
			return "attack_alt" if anim_map.has("attack_alt") else "attack"
		"heavy":
			return "attack_alt" if anim_map.has("attack_alt") else "attack"
		_:
			return logical_state


func play_cutscene_anim(logical_state: String, blend: float = 0.14, speed_scale: float = 0.84) -> void:
	if uses_glb and anim_player and is_instance_valid(anim_player):
		anim_player.speed_scale = speed_scale
	_play_unit_anim(logical_state, blend, 0.0, true)


func _play_unit_anim(logical_state: String, blend: float = 0.14, lock_dur: float = 0.0, force_restart: bool = false) -> void:
	if not uses_glb or anim_player == null or not is_instance_valid(anim_player):
		return
	var resolved := _resolve_unit_anim(logical_state)
	if not force_restart and _cur_anim_state == resolved and lock_dur <= 0.0 and anim_player.is_playing():
		return
	if force_restart and anim_player.is_playing():
		var target_clip := str(anim_map.get(resolved, resolved))
		if anim_player.current_animation == target_clip:
			anim_player.stop()
	anim_player.speed_scale = 0.84 if (is_boss_role() or role in ["heavy_brute", "shield_enemy", "elite_knight"]) else 0.90
	if AssetCatalog.play_anim(anim_player, anim_map, resolved, blend):
		_cur_anim_state = resolved
		if lock_dur > 0.0:
			_anim_lock_timer = maxf(_anim_lock_timer, lock_dur)


func _build_visuals() -> void:
	var w_style := "sword_shield"
	match role:
		"alferes", "general_lourenco", "dom_henrique":
			w_style = "halberd"
		"heavy_brute":
			w_style = "greatsword"
		"dona_catarina":
			w_style = "dagger"
		"archer":
			w_style = "bow"
		_:
			w_style = "sword_shield"

	var rig_role := "shield_enemy" if role == "ally_shield" else role
	var parts := VisualFactory.build_warrior_rig(rig_role, is_ally, w_style, faction_id)
	rig_root = parts.get("root") as Node3D
	body_pivot = parts.get("body") as Node3D
	weapon_pivot = parts.get("weapon") as Node3D
	shield_pivot = parts.get("shield") as Node3D
	banner_node = parts.get("banner") as Node3D
	anim_player = parts.get("anim_player", null) as AnimationPlayer
	var raw_map: Variant = parts.get("anim_map", {})
	anim_map = raw_map if raw_map is Dictionary else {}
	uses_glb = bool(parts.get("uses_glb", false))
	model_node = parts.get("model_node", null) as Node3D
	_cur_anim_state = ""
	_anim_lock_timer = 0.0
	_death_anim_played = false

	if rig_root:
		add_child(rig_root)

	_hit_overlay_mat = StandardMaterial3D.new()
	_hit_overlay_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hit_overlay_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hit_overlay_mat.albedo_color = Color(1.0, 0.92, 0.78, 0.0)

	# Grao-General Dom Henrique luta A CAVALO com Aura de Fama Roxo-Imperial & Ouro!
	if role == "dom_henrique":
		is_mounted_boss = true
		horse_node = VisualFactory.build_warhorse(false, "costa_alta")
		add_child(horse_node)
		if rig_root:
			rig_root.position.y = 1.05

		fame_aura_ring = MeshInstance3D.new()
		var ftorus := TorusMesh.new()
		ftorus.inner_radius = 2.05
		ftorus.outer_radius = 2.38
		ftorus.rings = 36
		ftorus.ring_segments = 8
		fame_aura_ring.mesh = ftorus
		fame_aura_mat = StandardMaterial3D.new()
		fame_aura_mat.albedo_color = Color(0.68, 0.28, 0.92, 0.72)
		fame_aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fame_aura_mat.emission_enabled = true
		fame_aura_mat.emission = Color(0.86, 0.56, 0.98)
		fame_aura_mat.emission_energy_multiplier = 2.6
		fame_aura_ring.material_override = fame_aura_mat
		fame_aura_ring.position.y = 0.18
		fame_aura_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fame_aura_ring)

	if uses_glb:
		_play_unit_anim("idle", 0.05)

	var is_big_boss := is_boss_role()
	var mount_y_off := 1.05 if is_mounted_boss else 0.0

	# Barra de vida + barra de postura finas e discretas para a camera proxima
	if is_big_boss or role in ["sergeant", "bento", "shield_enemy", "squad_veteran", "elite_knight", "heavy_brute", "sector_captain"]:
		var bw := 1.48 if role == "dom_henrique" else (1.30 if is_big_boss else (1.14 if role == "sector_captain" else 0.92))
		var by := (3.55 if is_big_boss else (3.12 if role == "sector_captain" else 2.68)) + mount_y_off

		var bg := MeshInstance3D.new()
		var bgbox := BoxMesh.new()
		bgbox.size = Vector3(bw, 0.095, 0.04)
		bg.mesh = bgbox
		bg.material_override = VisualFactory.get_mat("vau_hp_bg", Color(0.08, 0.08, 0.10), 0.9)
		bg.position = Vector3(0.0, by, 0.0)
		add_child(bg)

		hp_bar_fill = MeshInstance3D.new()
		var fbox := BoxMesh.new()
		fbox.size = Vector3(bw - 0.06, 0.065, 0.05)
		hp_bar_fill.mesh = fbox
		hp_bar_fill.material_override = VisualFactory.get_mat(
			"vau_hp_fill_" + str(is_ally),
			Color(0.24, 0.85, 0.45) if is_ally else Color(0.95, 0.24, 0.18),
			0.4,
			0.0,
			0.4
		)
		bg.add_child(hp_bar_fill)

		if not is_ally:
			var pbg := MeshInstance3D.new()
			var pbgbox := BoxMesh.new()
			pbgbox.size = Vector3(bw, 0.055, 0.035)
			pbg.mesh = pbgbox
			pbg.material_override = VisualFactory.get_mat("vau_pos_bg", Color(0.10, 0.08, 0.06), 0.9)
			pbg.position = Vector3(0.0, by - 0.095, 0.0)
			add_child(pbg)

			posture_bar_fill = MeshInstance3D.new()
			var pfbox := BoxMesh.new()
			pfbox.size = Vector3(bw - 0.05, 0.04, 0.045)
			posture_bar_fill.mesh = pfbox
			posture_bar_fill.material_override = VisualFactory.get_mat("vau_pos_fill", Color(1.0, 0.78, 0.20), 0.3, 0.0, 0.8)
			posture_bar_fill.scale.x = 0.01
			pbg.add_child(posture_bar_fill)

	# Anel de aviso vazado no chao (AMBAR = Parry! | VERMELHO = Nao bloqueavel / Esquive!)
	telegraph_ring = MeshInstance3D.new()
	var ttorus := TorusMesh.new()
	ttorus.inner_radius = 1.38
	ttorus.outer_radius = 1.64
	ttorus.rings = 28
	ttorus.ring_segments = 8
	telegraph_ring.mesh = ttorus
	telegraph_mat = StandardMaterial3D.new()
	telegraph_mat.albedo_color = Color(1.0, 0.78, 0.15, 0.72)
	telegraph_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	telegraph_mat.emission_enabled = true
	telegraph_mat.emission = Color(1.0, 0.75, 0.12)
	telegraph_mat.emission_energy_multiplier = 2.0
	telegraph_ring.material_override = telegraph_mat
	telegraph_ring.position.y = 0.12
	telegraph_ring.visible = false
	telegraph_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(telegraph_ring)

	# Clarao nitido na arma no instante exato de dar PARRY
	parry_glint = MeshInstance3D.new()
	var gs := SphereMesh.new()
	gs.radius = 0.15
	gs.height = 0.30
	parry_glint.mesh = gs
	parry_glint_mat = StandardMaterial3D.new()
	parry_glint_mat.albedo_color = Color(1.0, 0.96, 0.70, 0.92)
	parry_glint_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	parry_glint_mat.emission_enabled = true
	parry_glint_mat.emission = Color(1.0, 0.92, 0.45)
	parry_glint_mat.emission_energy_multiplier = 3.8
	parry_glint.material_override = parry_glint_mat
	parry_glint.position = Vector3(0.42, (1.95 if is_big_boss else 1.55) + mount_y_off, -0.68)
	parry_glint.visible = false
	parry_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(parry_glint)

	# Marcador acima da cabeca (PANICO vermelho | ATORDOADO dourado)
	status_marker = MeshInstance3D.new()
	var smesh := BoxMesh.new()
	smesh.size = Vector3(0.32, 0.72, 0.32)
	status_marker.mesh = smesh
	status_mat = StandardMaterial3D.new()
	status_mat.albedo_color = Color(1.0, 0.22, 0.16)
	status_mat.emission_enabled = true
	status_mat.emission = Color(1.0, 0.22, 0.16)
	status_mat.emission_energy_multiplier = 1.8
	status_marker.material_override = status_mat
	status_marker.position = Vector3(0.0, (3.8 if is_big_boss else 3.1) + mount_y_off, 0.0)
	status_marker.visible = false
	add_child(status_marker)

	# Anel branco limpo no chao sob o alvo travado (estilo For Honor, sem poluir o corpo do inimigo)
	lock_marker = MeshInstance3D.new()
	var ltorus := TorusMesh.new()
	ltorus.inner_radius = 1.62 if is_mounted_boss else 1.00
	ltorus.outer_radius = 1.78 if is_mounted_boss else 1.14
	ltorus.rings = 36
	ltorus.ring_segments = 8
	lock_marker.mesh = ltorus
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.96, 0.98, 1.0, 0.88)
	lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lmat.emission_enabled = true
	lmat.emission = Color(0.94, 0.97, 1.0)
	lmat.emission_energy_multiplier = 2.4
	lock_marker.material_override = lmat
	lock_marker.position = Vector3(0.0, 0.09, 0.0)
	lock_marker.visible = false
	lock_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lock_marker)

	# Anel luminoso de Marca Tatica (Especializacao Estrategista: Leitura de Brecha +28% Critico!)
	mark_ring = MeshInstance3D.new()
	var mtorus := TorusMesh.new()
	mtorus.inner_radius = 0.88
	mtorus.outer_radius = 1.12
	mtorus.rings = 24
	mtorus.ring_segments = 8
	mark_ring.mesh = mtorus
	mark_ring_mat = StandardMaterial3D.new()
	mark_ring_mat.albedo_color = Color(0.28, 0.96, 1.0, 0.88)
	mark_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mark_ring_mat.emission_enabled = true
	mark_ring_mat.emission = Color(0.98, 0.88, 0.32)
	mark_ring_mat.emission_energy_multiplier = 3.2
	mark_ring.material_override = mark_ring_mat
	mark_ring.position = Vector3(0.0, 0.24, 0.0)
	mark_ring.visible = false
	mark_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mark_ring)

	# Farol tatico 3D (aparece no Olhar de General [V] para ler emboscadas, flancos e esquadrao!)
	tactical_beacon = MeshInstance3D.new()
	var t_cyl := CylinderMesh.new()
	t_cyl.top_radius = 0.06
	t_cyl.bottom_radius = 0.68 if is_big_boss else (0.48 if in_cabo_squad else 0.36)
	t_cyl.height = 5.8 if is_big_boss else 3.4
	t_cyl.radial_segments = 6
	tactical_beacon.mesh = t_cyl
	tactical_beacon_mat = StandardMaterial3D.new()
	var bcol := Color(0.28, 0.84, 1.0, 0.78) if is_ally else (Color(1.0, 0.24, 0.16, 0.88) if is_big_boss else Color(1.0, 0.45, 0.18, 0.72))
	tactical_beacon_mat.albedo_color = bcol
	tactical_beacon_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tactical_beacon_mat.emission_enabled = true
	tactical_beacon_mat.emission = bcol
	tactical_beacon_mat.emission_energy_multiplier = 2.8
	tactical_beacon.material_override = tactical_beacon_mat
	tactical_beacon.position = Vector3(0.0, (2.8 if is_big_boss else 2.1) + mount_y_off, 0.0)
	tactical_beacon.visible = false
	tactical_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(tactical_beacon)


func apply_tactical_mark(dur: float, mult: float) -> void:
	if not alive or is_ally:
		return
	marked_timer = maxf(marked_timer, dur)
	marked_crit_mult = maxf(1.0, mult)
	hidden_in_woods = false
	visible = true
	if mark_ring and is_instance_valid(mark_ring):
		mark_ring.visible = true


func set_locked_on(val: bool) -> void:
	if lock_marker and is_instance_valid(lock_marker):
		lock_marker.visible = val and alive


func set_panicked(val: bool) -> void:
	panicked = val
	if val:
		rallied = false
		regroup_timer = 0.0
		_cancel_windup()
	else:
		rallied = true


func order_regroup(duration := 4.0) -> void:
	if not alive or not is_ally or panicked:
		return
	if role != "sergeant":
		rallied = true
	regroup_timer = maxf(regroup_timer, duration)
	_cancel_windup()


func _cancel_windup() -> void:
	windup_active = false
	windup_is_charge = false
	windup_is_bash = false
	windup_is_gb = false
	boss_combo_left = 0
	if telegraph_ring:
		telegraph_ring.visible = false
	if parry_glint:
		parry_glint.visible = false


func get_windup_progress() -> float:
	if not windup_active:
		return 0.0
	return clampf(1.0 - (windup_timer / maxf(windup_duration, 0.05)), 0.0, 1.0)


func is_in_parry_window() -> bool:
	if not alive or not windup_active or windup_is_gb:
		return false
	return windup_timer <= 0.36


func bait_guard_with_feint(feint_dir: String) -> void:
	if not alive or is_ally or stagger_timer > 0.0:
		return
	if feint_dir in ["left", "top", "right"]:
		guard_dir = feint_dir
		feint_baited_timer = 0.90
		guard_switch_timer = 0.90


func apply_guard_break_stun(duration := 1.35) -> void:
	if not alive:
		return
	_cancel_windup()
	stagger_timer = maxf(stagger_timer, duration)
	gb_vulnerable_timer = maxf(gb_vulnerable_timer, duration)
	_play_unit_anim("hit", 0.05, minf(duration, 0.48), true)


func _pick_next_guard_dir(avoid_dir := "") -> String:
	var dirs: Array[String] = ["left", "top", "right"]
	if not avoid_dir.is_empty():
		dirs.erase(avoid_dir)
	return dirs[randi() % dirs.size()]


func apply_stagger(duration: float) -> void:
	stagger_timer = maxf(stagger_timer, duration)
	_cancel_windup()
	_play_unit_anim("hit", 0.06, minf(duration, 0.45), true)


func interrupt_windup() -> bool:
	if not alive or not windup_active:
		return false
	if windup_unblockable and is_boss_role():
		return false
	_cancel_windup()
	stagger_timer = maxf(stagger_timer, 0.70)
	_play_unit_anim("hit", 0.06, 0.35, true)
	return true


func break_shield() -> void:
	if not has_shield_intact:
		return
	has_shield_intact = false
	if shield_pivot:
		shield_pivot.visible = false
	apply_stagger(1.65)


func add_posture(amount: float) -> bool:
	if not alive or is_ally or stagger_timer > 0.0:
		return false
	posture = minf(max_posture, posture + amount)
	posture_decay_delay = 2.4
	_refresh_posture_bar()
	if posture >= max_posture:
		posture = 0.0
		_refresh_posture_bar()
		if has_shield_intact:
			break_shield()
		apply_stagger(2.5)
		posture_broken.emit(self)
		return true
	return false


func _refresh_posture_bar() -> void:
	if posture_bar_fill and is_instance_valid(posture_bar_fill):
		posture_bar_fill.scale.x = maxf(0.01, clampf(posture / maxf(1.0, max_posture), 0.0, 1.0))


func _hide_combat_markers_on_death() -> void:
	if status_marker and is_instance_valid(status_marker):
		status_marker.visible = false
	if telegraph_ring and is_instance_valid(telegraph_ring):
		telegraph_ring.visible = false
	if parry_glint and is_instance_valid(parry_glint):
		parry_glint.visible = false
	if lock_marker and is_instance_valid(lock_marker):
		lock_marker.visible = false
	if mark_ring and is_instance_valid(mark_ring):
		mark_ring.visible = false
	if tactical_beacon and is_instance_valid(tactical_beacon):
		tactical_beacon.visible = false
	if fame_aura_ring and is_instance_valid(fame_aura_ring):
		fame_aura_ring.visible = false
	if hp_bar_fill and is_instance_valid(hp_bar_fill):
		var hp_p := hp_bar_fill.get_parent()
		if hp_p is Node3D:
			(hp_p as Node3D).visible = false
	if posture_bar_fill and is_instance_valid(posture_bar_fill):
		var pos_p := posture_bar_fill.get_parent()
		if pos_p is Node3D:
			(pos_p as Node3D).visible = false


func step_death_visual(delta: float, allow_free := true) -> void:
	if alive:
		return
	death_timer += delta
	if uses_glb:
		if not _death_anim_played:
			_death_anim_played = true
			_play_unit_anim("death", 0.10, 99.0, true)
		if is_mounted_boss and rig_root:
			rig_root.position.y = lerpf(rig_root.position.y, 0.0, clampf(delta * 5.0, 0.0, 1.0))
	elif rig_root:
		rig_root.rotation.x = lerpf(rig_root.rotation.x, PI * 0.48, clampf(delta * 5.2, 0.0, 1.0))
		rig_root.position.y = lerpf(rig_root.position.y, -0.4, clampf(delta * 3.8, 0.0, 1.0))
	if horse_node and is_instance_valid(horse_node):
		horse_node.rotation.z = lerpf(horse_node.rotation.z, PI * 0.42, clampf(delta * 4.2, 0.0, 1.0))
	_hide_combat_markers_on_death()
	if allow_free and death_timer > 1.8:
		queue_free()


func step_ai(
	delta: float,
	allies: Array[VauUnit],
	enemies: Array[VauUnit],
	hero: HeroRecruit,
	sergeant_ref: VauUnit,
	rally_anchor: Vector3,
	duel_ctx: Dictionary = {},
	formation_ctx: Dictionary = {}
) -> void:
	if not alive:
		step_death_visual(delta, true)
		return

	if not is_instance_valid(windup_target):
		windup_target = null
	_anim_lock_timer = maxf(0.0, _anim_lock_timer - delta)
	var tactical_eye: bool = bool(formation_ctx.get("tactical_eye", false))
	var flank_dmg_bonus: float = float(formation_ctx.get("flank_damage_mult", 1.0))
	formation_mode = str(formation_ctx.get("mode", "none")) if in_cabo_squad else "none"

	# Marca Tatica Suprema (Leitura de Brecha)
	if marked_timer > 0.0:
		marked_timer = maxf(0.0, marked_timer - delta)
		if marked_timer <= 0.0:
			marked_crit_mult = 1.0
	if mark_ring and is_instance_valid(mark_ring):
		mark_ring.visible = marked_timer > 0.0
		if mark_ring.visible:
			mark_ring.rotation.y += delta * 4.2
			var mp := 1.0 + sin(Time.get_ticks_msec() * 0.015) * 0.14
			mark_ring.scale = Vector3(mp, 1.0, mp)

	# Aura de Fama de Dom Henrique
	if fame_aura_ring and is_instance_valid(fame_aura_ring):
		fame_aura_ring.rotation.y += delta * 1.4
		var fp := (1.16 if boss_enraged else 1.0) + sin(Time.get_ticks_msec() * 0.008) * 0.08
		fame_aura_ring.scale = Vector3(fp, 1.0, fp)
		if boss_enraged and fame_aura_mat:
			fame_aura_mat.albedo_color = Color(1.0, 0.72, 0.22, 0.80)
			fame_aura_mat.emission = Color(1.0, 0.64, 0.18)

	# Furtividade de emboscada na mata (Mapas 1.2 e 2.2): inimigos ocultos aparecem ao chegar perto, com Olhar [V] ou marcados!
	if not is_ally and hidden_in_woods:
		var d_hero_w := global_position.distance_to(hero.global_position) if hero and hero.alive else 999.0
		if d_hero_w <= 14.5 or marked_timer > 0.0:
			hidden_in_woods = false
		visible = (not hidden_in_woods) or tactical_eye
	else:
		visible = true

	if tactical_beacon:
		tactical_beacon.visible = tactical_eye or marked_timer > 0.0
		if tactical_beacon.visible:
			tactical_beacon.rotation.y += delta * 2.5
			if marked_timer > 0.0 and not is_ally:
				tactical_beacon_mat.albedo_color = Color(0.32, 0.96, 1.0, 0.86)
				tactical_beacon_mat.emission = Color(1.0, 0.88, 0.28)
			elif in_cabo_squad:
				tactical_beacon_mat.albedo_color = Color(0.98, 0.84, 0.28, 0.85)
				tactical_beacon_mat.emission = Color(0.98, 0.84, 0.28)
			elif hidden_in_woods:
				tactical_beacon_mat.albedo_color = Color(1.0, 0.62, 0.14, 0.92)
				tactical_beacon_mat.emission = Color(1.0, 0.62, 0.14)

	attack_timer = maxf(0.0, attack_timer - delta)
	hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	if _hit_overlay_timer > 0.0:
		_hit_overlay_timer -= delta
		if _hit_overlay_timer <= 0.0:
			_apply_unit_overlay(rig_root, null)
		elif _hit_overlay_mat != null:
			_hit_overlay_mat.albedo_color.a = clampf(_hit_overlay_timer / 0.12, 0.0, 1.0) * 0.62
	if rig_root and alive:
		_hit_recoil_pitch = lerpf(_hit_recoil_pitch, 0.0, clampf(delta * 15.0, 0.0, 1.0))
		_hit_recoil_roll = lerpf(_hit_recoil_roll, 0.0, clampf(delta * 15.0, 0.0, 1.0))
		rig_root.rotation.x = _hit_recoil_pitch
		rig_root.rotation.z = _hit_recoil_roll
	swing_anim = maxf(0.0, swing_anim - delta * 4.8)
	boss_feint_cd = maxf(0.0, boss_feint_cd - delta)
	strategist_taunt_cd = maxf(0.0, strategist_taunt_cd - delta)
	strategist_summon_cd = maxf(0.0, strategist_summon_cd - delta)
	shield_bash_cd = maxf(0.0, shield_bash_cd - delta)
	gb_cd_timer = maxf(0.0, gb_cd_timer - delta)
	feint_baited_timer = maxf(0.0, feint_baited_timer - delta)
	gb_vulnerable_timer = maxf(0.0, gb_vulnerable_timer - delta)
	regroup_timer = maxf(0.0, regroup_timer - delta)

	# Troca natural de guarda direcional (estilo For Honor)
	if not is_ally and stagger_timer <= 0.0 and not windup_active:
		guard_switch_timer -= delta
		if guard_switch_timer <= 0.0:
			var is_smart := is_officer_or_boss() or role in ["elite_knight", "shield_enemy"]
			if is_smart and hero and hero.alive and hero.lock_duel_active and randf() < (0.42 if is_officer_or_boss() else 0.28):
				guard_dir = hero.stance_dir
			else:
				guard_dir = _pick_next_guard_dir(guard_dir)
			guard_switch_timer = randf_range(0.95, 1.55) if is_officer_or_boss() else randf_range(1.4, 2.3)

	# Gatilhos de fase de cada Chefe!
	if role in ["alferes", "captain_duarte"] and not boss_enraged and hp <= max_hp * 0.58:
		boss_enraged = true
		base_speed += 0.65
		attack_cooldown *= 0.86
		boss_event.emit(self, "enrage")
	elif role == "marechal_severino" and not boss_enraged and hp <= max_hp * 0.50:
		boss_enraged = true
		base_speed += 0.55
		attack_cooldown *= 0.88
		boss_event.emit(self, "enrage")
	elif role == "dona_catarina" and not catarina_ambush_triggered and hp <= max_hp * 0.60:
		catarina_ambush_triggered = true
		boss_enraged = true
		base_speed += 0.80
		attack_cooldown *= 0.86
		boss_event.emit(self, "catarina_ambush")
	elif role == "baltazar_aguas" and not baltazar_guard_called and hp <= max_hp * 0.58:
		baltazar_guard_called = true
		boss_enraged = true
		base_speed += 0.72
		attack_cooldown *= 0.85
		boss_event.emit(self, "baltazar_tide_guard")
	elif role == "dom_henrique" and not boss_enraged and hp <= max_hp * 0.55:
		boss_enraged = true
		base_speed += 0.90
		attack_cooldown *= 0.84
		boss_event.emit(self, "enrage")

	if lock_marker and lock_marker.visible:
		lock_marker.rotation.y += delta * 3.8

	# Recuperacao lenta de postura se o inimigo nao estiver sob pressao
	if not is_ally and posture > 0.0 and stagger_timer <= 0.0:
		posture_decay_delay = maxf(0.0, posture_decay_delay - delta)
		if posture_decay_delay <= 0.0:
			posture = maxf(0.0, posture - 9.0 * delta)
			_refresh_posture_bar()

	if banner_node:
		banner_node.rotation.z = sin(walk_phase * 1.4) * 0.15

	# Marcador de estado (Atordoado > Panico)
	if stagger_timer > 0.0:
		stagger_timer -= delta
		if status_marker:
			status_marker.visible = true
			status_mat.albedo_color = Color(1.0, 0.86, 0.22)
			status_mat.emission = Color(1.0, 0.86, 0.22)
			status_marker.rotation.y += delta * 7.0
		if not uses_glb and body_pivot:
			body_pivot.rotation.x = lerpf(body_pivot.rotation.x, -0.35, clampf(delta * 10.0, 0.0, 1.0))
		if knockback.length() > 0.15:
			global_position += knockback * delta
			knockback = knockback.lerp(Vector3.ZERO, clampf(delta * 7.0, 0.0, 1.0))
			global_position = VauTerrain.clamp_to_map(global_position)
		return
	else:
		if not uses_glb and body_pivot:
			body_pivot.rotation.x = lerpf(body_pivot.rotation.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		if status_marker:
			status_marker.visible = panicked
			if panicked:
				status_mat.albedo_color = Color(1.0, 0.22, 0.16)
				status_mat.emission = Color(1.0, 0.22, 0.16)
				status_marker.position.y = 2.95 + sin(walk_phase * 2.5) * 0.22

	if not uses_glb:
		if body_pivot:
			var sy := 1.0 + sin(hit_flash_timer * 24.0) * 0.12 if hit_flash_timer > 0.0 else 1.0
			body_pivot.scale = body_pivot.scale.lerp(Vector3(1.0, sy, 1.0), clampf(delta * 14.0, 0.0, 1.0))
		if weapon_pivot and not windup_active:
			weapon_pivot.rotation.x = -sin(swing_anim * PI) * 1.7

	# Executando aviso de golpe (janela nitida para Parry ou Esquiva)
	if windup_active:
		windup_timer -= delta
		if not uses_glb and weapon_pivot:
			weapon_pivot.rotation.x = -1.65 if not windup_is_charge else -1.10
		var prog := 1.0 - clampf(windup_timer / maxf(windup_duration, 0.05), 0.0, 1.0)
		if telegraph_ring:
			telegraph_ring.visible = true
			if windup_unblockable:
				var r_scale := (heavy_radius / 1.6) * (0.45 + prog * 0.55)
				telegraph_ring.scale = Vector3(r_scale, 1.0, r_scale)
			else:
				var s := 0.85 + prog * 0.60
				telegraph_ring.scale = Vector3(s, 1.0, s)
		if parry_glint and not is_ally:
			parry_glint.visible = true
			if windup_unblockable:
				parry_glint_mat.albedo_color = Color(1.0, 0.20, 0.14, 0.90)
				parry_glint_mat.emission = Color(1.0, 0.16, 0.10)
				parry_glint.scale = Vector3.ONE * (0.8 + prog * 0.9)
			else:
				# Nos ultimos 0.34s, o brilho explode em branco-dourado = HORA EXATA DO PARRY!
				var in_sweet := windup_timer <= 0.34
				parry_glint_mat.albedo_color = Color(1.0, 1.0, 0.88, 0.98) if in_sweet else Color(1.0, 0.78, 0.18, 0.72)
				parry_glint_mat.emission = Color(1.0, 0.98, 0.65) if in_sweet else Color(1.0, 0.72, 0.15)
				parry_glint_mat.emission_energy_multiplier = 5.5 if in_sweet else 2.2
				parry_glint.scale = Vector3.ONE * (1.75 if in_sweet else (0.55 + prog * 0.55))

		if windup_timer <= 0.0:
			var was_unblockable := windup_unblockable
			var was_charge := windup_is_charge
			var was_bash := windup_is_bash
			var was_gb := windup_is_gb
			var atk_dir_now := attack_dir
			var tgt := windup_target
			windup_active = false
			windup_is_charge = false
			windup_is_bash = false
			windup_is_gb = false
			windup_target = null
			if telegraph_ring:
				telegraph_ring.visible = false
			if parry_glint:
				parry_glint.visible = false
			swing_anim = 1.0
			_play_unit_anim("heavy" if (was_unblockable or was_charge) else ("attack_2" if boss_combo_left % 2 == 1 else "attack"), 0.07, 0.34, true)
			if not is_instance_valid(tgt):
				tgt = null

			if was_charge and tgt and is_instance_valid(tgt):
				var cdir := tgt.global_position - global_position
				cdir.y = 0.0
				if cdir.length() > 0.2:
					var max_lunge := 8.2 if role == "dom_henrique" else (6.0 if role == "dona_catarina" else 5.2)
					var lunge := minf(max_lunge, maxf(0.0, cdir.length() - 1.4))
					global_position = VauTerrain.clamp_to_map(global_position + cdir.normalized() * lunge)
			elif (was_bash or was_gb) and tgt and is_instance_valid(tgt):
				var bdir := tgt.global_position - global_position
				bdir.y = 0.0
				if bdir.length() > 0.2:
					global_position = VauTerrain.clamp_to_map(global_position + bdir.normalized() * 1.1)

			if was_unblockable:
				var slam_mult := 1.85 if role in ["marechal_severino", "dom_henrique"] else 1.75
				heavy_slam_impact.emit(self, global_position, heavy_radius, attack_damage * slam_mult, atk_dir_now)
			elif tgt and is_instance_valid(tgt):
				var hit_reach := attack_range + (2.3 if was_charge else 1.25)
				if global_position.distance_to(tgt.global_position) <= hit_reach:
					var dmg_m := 1.35 if was_charge else (0.95 if was_bash else (0.25 if was_gb else 1.0))
					if in_cabo_squad and formation_mode == "wedge":
						dmg_m *= 1.32
					elif in_cabo_squad and formation_mode == "pincer":
						dmg_m *= 1.22 * flank_dmg_bonus
					var break_it := (in_cabo_squad and formation_mode == "wedge")
					attack_landed.emit(self, tgt, attack_damage * dmg_m, break_it, was_charge, was_bash, atk_dir_now, was_gb)
				# Chefes marciais / emboscadores emendam Combos de 2-3 golpes trocando de direcao!
				if not was_gb and role in ["alferes", "captain_duarte", "dona_catarina", "dom_henrique"] and boss_combo_left > 0 and stagger_timer <= 0.0 and alive and is_instance_valid(tgt):
					boss_combo_left -= 1
					if global_position.distance_to(tgt.global_position) <= attack_range + 3.0:
						var step_d := tgt.global_position - global_position
						step_d.y = 0.0
						if step_d.length() > 0.2:
							global_position = VauTerrain.clamp_to_map(global_position + step_d.normalized() * 1.15)
						var next_wind := 0.48 if role == "dona_catarina" else (0.50 if boss_enraged else 0.56)
						if difficulty_mode == "veterano":
							next_wind -= 0.05
						_start_windup(tgt, next_wind, false, false, false, false, _pick_next_guard_dir(atk_dir_now))
		return

	# Knockback residual
	if knockback.length() > 0.15:
		global_position += knockback * delta
		knockback = knockback.lerp(Vector3.ZERO, clampf(delta * 7.0, 0.0, 1.0))
		global_position = VauTerrain.clamp_to_map(global_position)
		return

	# Fuga em panico (aliados recuam para a margem sul ate serem reagrupados com [R])
	if is_ally and panicked:
		var flee_pt := Vector3(-10.0 + float(slot_index - 2) * 3.2, 0.0, 24.5)
		_move_toward(flee_pt, base_speed * 1.12, delta, allies)
		return

	# Comportamento do CIRCULO DE DUELO (GDD Secao 3.3) — suporta Gaspar, Duarte, Catarina e Dom Henrique!
	var duel_active: bool = bool(duel_ctx.get("active", false))
	var duel_center: Vector3 = duel_ctx.get("center", Vector3.ZERO)
	var duel_radius: float = float(duel_ctx.get("radius", 10.0))
	var duel_boss: Variant = duel_ctx.get("boss", null)
	var duel_invader: Variant = duel_ctx.get("invader", null)
	var duel_interceptor: Variant = duel_ctx.get("interceptor", null)
	var is_duel_boss: bool = (duel_boss != null and is_instance_valid(duel_boss) and duel_boss == self) or (duel_boss == null and role == "alferes")

	if duel_active and not is_duel_boss and role != "archer":
		var is_invader: bool = (duel_invader != null and is_instance_valid(duel_invader) and duel_invader == self)
		var is_interceptor: bool = (duel_interceptor != null and is_instance_valid(duel_interceptor) and duel_interceptor == self)
		if is_interceptor and duel_invader != null and is_instance_valid(duel_invader) and duel_invader.alive:
			var spd_i := base_speed * 1.25 * VauTerrain.get_speed_multiplier(global_position.x, global_position.z)
			_move_toward(duel_invader.global_position, spd_i, delta, allies)
			if global_position.distance_to(duel_invader.global_position) <= attack_range + 0.35 and attack_timer <= 0.0:
				attack_timer = 1.05
				_start_windup(duel_invader, 0.24, false, false, false)
			return
		elif is_invader:
			var inv_tgt: Node3D = hero
			if duel_interceptor != null and is_instance_valid(duel_interceptor) and duel_interceptor.alive:
				if global_position.distance_to(duel_interceptor.global_position) < 4.5:
					inv_tgt = duel_interceptor
			var spd_inv := base_speed * 1.15 * VauTerrain.get_speed_multiplier(global_position.x, global_position.z)
			_move_toward(inv_tgt.global_position, spd_inv, delta, enemies)
			if global_position.distance_to(inv_tgt.global_position) <= attack_range and attack_timer <= 0.0:
				attack_timer = attack_cooldown
				_start_windup(inv_tgt, 0.44 if inv_tgt == hero else 0.28, false, false, false)
			return
		else:
			var ang := float(slot_index) * 1.18 + (0.0 if is_ally else PI)
			var rim_pos := duel_center + Vector3(cos(ang) * (duel_radius + 1.4), 0.0, sin(ang) * (duel_radius + 1.4))
			var spd_rim := base_speed * VauTerrain.get_speed_multiplier(global_position.x, global_position.z)
			if global_position.distance_to(rim_pos) > 1.8:
				_move_toward(rim_pos, spd_rim, delta, allies if is_ally else enemies)
			else:
				var look_c := duel_center - global_position
				look_c.y = 0.0
				if look_c.length() > 0.2:
					rotation.y = lerp_angle(rotation.y, atan2(-look_c.x, -look_c.z), clampf(delta * 8.0, 0.0, 1.0))
				if _anim_lock_timer <= 0.0:
					_play_unit_anim("idle", 0.16)
			return

	var opponents := enemies if is_ally else allies
	var target: Node3D = null
	var focus_tgt_raw: Variant = formation_ctx.get("focus_target", null)
	var focus_tgt: VauUnit = (focus_tgt_raw as VauUnit) if (is_ally and is_instance_valid(focus_tgt_raw) and focus_tgt_raw is VauUnit and (focus_tgt_raw as VauUnit).alive) else null
	if duel_active and is_duel_boss and hero.alive:
		target = hero
	elif focus_tgt != null:
		target = focus_tgt
	elif role == "alferes" and not duel_active and sergeant_ref and is_instance_valid(sergeant_ref) and sergeant_ref.alive:
		var d_hero := global_position.distance_to(hero.global_position) if hero.alive else 999.0
		var d_sgt := global_position.distance_to(sergeant_ref.global_position)
		target = hero if (hero.alive and d_hero < 8.5 and d_hero < d_sgt + 2.0) else sergeant_ref
	else:
		target = _find_target(opponents, hero)

	var desired := global_position
	var spd := base_speed * VauTerrain.get_speed_multiplier(global_position.x, global_position.z)

	if is_ally:
		if focus_tgt != null:
			spd *= 1.16
		var slot_off := Vector3(float((slot_index % 2) * 2 - 1) * (2.2 + float(int(slot_index / 4)) * 1.1), 0.0, 2.2 + float(int(slot_index / 2)) * 1.4)
		var follow_hero_pt := hero.global_position + slot_off
		var sgt_alive := sergeant_ref != null and is_instance_valid(sergeant_ref) and sergeant_ref.alive

		# ORDEM DE FOCO [G] (Smash & Grab): aliados cercam e pressionam o alvo focado!
		if focus_tgt != null and not (duel_active and focus_tgt == duel_boss) and regroup_timer <= 0.0:
			var ang_f := float(slot_index) * 1.45
			var ring_pt := focus_tgt.global_position + Vector3(cos(ang_f) * 2.1, 0.0, sin(ang_f) * 2.1)
			desired = focus_tgt.global_position if global_position.distance_to(focus_tgt.global_position) <= 4.2 else ring_pt
		# COMANDO DE CABO / CAPITAO+: Formacoes reais [Z] Cunha, [X] Muralha e [C] Pinca!
		elif in_cabo_squad and formation_mode != "none" and hero.alive:
			var h_fwd: Vector3 = formation_ctx.get("hero_fwd", hero.forward_dir)
			var h_right := Vector3(-h_fwd.z, 0.0, h_fwd.x)
			var order_active: bool = bool(formation_ctx.get("order_active", false))
			var order_pos: Vector3 = formation_ctx.get("order_pos", hero.global_position)
			var anchor_pt := order_pos if order_active else hero.global_position
			var idx4 := clampi(squad_slot % 4, 0, 3)
			var row_extra := float(int(maxi(0, squad_slot) / 4)) * 2.1

			var f_slot := anchor_pt
			var engage_dist := 6.5
			match formation_mode:
				"wedge":
					spd *= 1.24
					var w_offs := [
						Vector3(-1.8, 0.0, -1.6),
						Vector3(1.8, 0.0, -1.6),
						Vector3(-3.3, 0.0, -3.2),
						Vector3(3.3, 0.0, -3.2),
					]
					var wo: Vector3 = w_offs[idx4]
					f_slot = anchor_pt + h_right * wo.x + h_fwd * (-wo.z - row_extra)
					engage_dist = 9.0
				"shieldwall":
					spd *= 0.84
					var sw_xs: Array[float] = [-2.7, -0.9, 0.9, 2.7]
					var sw_x: float = sw_xs[idx4]
					f_slot = anchor_pt + h_fwd * (2.5 - row_extra) + h_right * sw_x
					engage_dist = 3.8
				"pincer":
					spd *= 1.15
					var side_p := -1.0 if idx4 < 2 else 1.0
					var depth_p := (1.6 if (idx4 % 2 == 0) else 3.8) + row_extra * 0.5
					if target and is_instance_valid(target) and anchor_pt.distance_to(target.global_position) < 16.0:
						var t_fwd := Vector3(-sin(target.rotation.y), 0.0, -cos(target.rotation.y)).normalized()
						var t_right := Vector3(-t_fwd.z, 0.0, t_fwd.x)
						f_slot = target.global_position - t_fwd * (2.2 + depth_p * 0.4) + t_right * (side_p * 3.4)
						if global_position.distance_to(target.global_position) < 4.5:
							f_slot = target.global_position
					else:
						f_slot = anchor_pt + h_right * (side_p * 6.4) + h_fwd * (3.2 + depth_p)
					engage_dist = 11.5

			var dist_slot := global_position.distance_to(f_slot)
			if regroup_timer > 0.0 or (order_active and dist_slot > 5.0):
				desired = f_slot
				spd *= 1.18
				if target and global_position.distance_to(target.global_position) > 3.2:
					target = null
			elif target and is_instance_valid(target) and (global_position.distance_to(target.global_position) <= engage_dist or target.global_position.distance_to(f_slot) <= engage_dist):
				if formation_mode == "pincer" and global_position.distance_to(target.global_position) > 3.4:
					desired = f_slot
				else:
					desired = target.global_position
			else:
				desired = f_slot
		elif role == "sergeant":
			if regroup_timer > 0.0 and hero.alive:
				desired = hero.global_position + Vector3(0.0, 0.0, -2.5)
				spd *= 1.18
			elif target and global_position.distance_to(target.global_position) < 16.0:
				desired = target.global_position
			else:
				desired = Vector3(0.0, 0.0, -4.5)
		elif rallied or not sgt_alive:
			var dist_hero := global_position.distance_to(hero.global_position) if hero.alive else 0.0
			if hero.alive and (regroup_timer > 0.0 or dist_hero > 12.5):
				desired = follow_hero_pt
				spd *= 1.24
				if target and global_position.distance_to(target.global_position) > 3.2:
					target = null
			elif target and hero.alive and (global_position.distance_to(target.global_position) < 6.5 or target.global_position.distance_to(hero.global_position) < 9.5):
				desired = target.global_position
			else:
				desired = follow_hero_pt
		elif role == "ally_footman":
			if hero.alive and regroup_timer > 0.0:
				desired = follow_hero_pt
				spd *= 1.18
				target = null
			elif target and global_position.distance_to(target.global_position) < 16.0:
				desired = target.global_position
			elif march_target_pos.is_finite():
				desired = march_target_pos
			else:
				desired = rally_anchor
		else:
			if hero.alive and regroup_timer > 0.0:
				desired = follow_hero_pt
				spd *= 1.20
				target = null
			else:
				var anchor := sergeant_ref.global_position if sgt_alive else rally_anchor
				if target and global_position.distance_to(target.global_position) < 11.5:
					desired = target.global_position
				elif march_target_pos.is_finite() and not sgt_alive:
					desired = march_target_pos
				else:
					desired = anchor + Vector3(float(slot_index - 3) * 2.1, 0.0, 2.6)
	else:
		# IA INIMIGA COORDENADA POR SETOR, CONTRA-ATAQUE, DOUTRINA E CHEFE:
		var leash_home := home_base_pos.is_finite() and not raid_target_pos.is_finite()
		var dist_home := global_position.distance_to(home_base_pos) if leash_home else 0.0
		var tgt_dist_home := target.global_position.distance_to(home_base_pos) if (leash_home and target != null and is_instance_valid(target)) else 0.0

		if raid_target_pos.is_finite():
			if target and global_position.distance_to(target.global_position) < 13.0:
				desired = target.global_position
			else:
				desired = raid_target_pos
		elif leash_home and (target == null or (tgt_dist_home > 26.0 and global_position.distance_to(target.global_position) > 12.0)):
			# Defensores de setor guardam sua base ate o heroi ou aliados atacarem o setor!
			var pat_ang := float(slot_index) * 1.37
			var pat_r := 3.2 if is_sector_captain else (5.5 + float(slot_index % 3) * 2.1)
			desired = home_base_pos + Vector3(cos(pat_ang) * pat_r, 0.0, sin(pat_ang) * pat_r)
			if dist_home > 28.0:
				target = null
		elif role in ["captain_strategist", "marechal_severino"]:
			var guards_near := 0
			for eg in enemies:
				if is_instance_valid(eg) and eg.alive and eg != self and eg.role in ["shield_enemy", "scout", "elite_knight"] and global_position.distance_to(eg.global_position) < 16.0:
					guards_near += 1
			var d_h_cap := global_position.distance_to(hero.global_position) if hero.alive else 999.0
			if guards_near >= 2 and d_h_cap < 11.5:
				var away_c := global_position - hero.global_position
				away_c.y = 0.0
				var retreat_dir := away_c.normalized() if away_c.length() > 0.1 else Vector3(0.0, 0.0, -1.0)
				desired = VauTerrain.clamp_to_map(global_position + retreat_dir * 6.5)
				if strategist_taunt_cd <= 0.0:
					strategist_taunt_cd = 10.5
					boss_event.emit(self, "refuse_duel")
			elif strategist_summon_cd <= 0.0 and d_h_cap < 26.0:
				strategist_summon_cd = 14.0 if difficulty_mode == "padrao" else 11.0
				boss_event.emit(self, "order_surround")
				desired = target.global_position if target else Vector3(0.0, 0.0, -24.0)
			elif target and d_h_cap < 20.0:
				desired = target.global_position
			else:
				desired = Vector3(0.0, 0.0, -24.0 if role == "marechal_severino" else -28.0)
		elif role == "archer":
			if target and global_position.distance_to(target.global_position) < 9.0:
				var away := global_position - target.global_position
				away.y = 0.0
				if away.length() > 0.1:
					desired = VauTerrain.clamp_to_map(global_position + away.normalized() * 6.5)
				else:
					desired = global_position + Vector3(0.0, 0.0, -5.0)
			else:
				desired = global_position
		elif role in ["shield_enemy", "elite_knight"] and target == hero and hero.alive:
			var shield_slot_off := (float(slot_index % 3) - 1.0) * 2.1
			var right_v := Vector3(-hero.forward_dir.z, 0.0, hero.forward_dir.x)
			desired = hero.global_position + hero.forward_dir * 2.15 + right_v * shield_slot_off
			if global_position.distance_to(hero.global_position) < 4.0:
				desired = hero.global_position
		elif role in ["scout", "dona_catarina"] and target == hero and hero.alive:
			var dist_h := global_position.distance_to(hero.global_position)
			if dist_h > 2.8 and dist_h < 13.0 and not duel_active:
				var right_h := Vector3(-hero.forward_dir.z, 0.0, hero.forward_dir.x)
				var flank_pt := hero.global_position - hero.forward_dir * 2.3 + right_h * (flank_side * 3.1)
				desired = flank_pt
			else:
				desired = hero.global_position
		else:
			desired = target.global_position if target else Vector3(0.0, 0.0, 6.0)

	_move_toward(desired, spd, delta, allies if is_ally else enemies)

	# Disparo de ataque com aviso visual legivel e padroes coordenados
	if target and is_instance_valid(target):
		var d := global_position.distance_to(target.global_position)
		if role in ["alferes", "captain_duarte", "general_lourenco", "marechal_severino", "dona_catarina", "dom_henrique"]:
			heavy_cd_timer -= delta
			charge_cd_timer -= delta
			if heavy_cd_timer <= 0.0 and d < heavy_radius + 0.9:
				heavy_cd_timer = 5.4 if boss_enraged else 6.4
				if role == "dom_henrique":
					heavy_cd_timer = 4.9 if boss_enraged else 5.8
				if difficulty_mode == "veterano":
					heavy_cd_timer *= 0.88
				boss_combo_left = 0
				_start_windup(target, 1.02 if difficulty_mode == "veterano" else 1.14, true, false, false)
				return
			var max_charge_d := 14.5 if role == "dom_henrique" else 10.6
			if charge_cd_timer <= 0.0 and d > 4.0 and d < max_charge_d and role != "marechal_severino":
				charge_cd_timer = 4.8 if role == "dom_henrique" else (5.2 if boss_enraged else 6.2)
				boss_combo_left = 0
				_start_windup(target, 0.70 if difficulty_mode == "veterano" else 0.78, false, true, false)
				return
			if role == "marechal_severino" and has_shield_intact and target == hero and d <= attack_range + 0.6 and shield_bash_cd <= 0.0 and attack_timer <= 0.0:
				shield_bash_cd = 5.2 if difficulty_mode == "padrao" else 4.0
				attack_timer = attack_cooldown
				_start_windup(target, 0.62, false, false, true)
				return
		elif role == "sector_captain":
			heavy_cd_timer -= delta
			if heavy_cd_timer <= 0.0 and d <= heavy_radius + 0.6 and attack_timer <= 0.0:
				heavy_cd_timer = 7.2 if difficulty_mode == "padrao" else 5.8
				attack_timer = attack_cooldown
				_start_windup(target, 1.04, true, false, false, false, "top")
				return
			if has_shield_intact and target == hero and d <= attack_range + 0.45 and shield_bash_cd <= 0.0 and attack_timer <= 0.0:
				shield_bash_cd = 5.4 if difficulty_mode == "padrao" else 4.2
				attack_timer = attack_cooldown
				_start_windup(target, 0.60, false, false, true)
				return
		elif role == "heavy_brute":
			heavy_cd_timer -= delta
			if heavy_cd_timer <= 0.0 and d <= heavy_radius + 0.5 and attack_timer <= 0.0:
				heavy_cd_timer = 7.4 if difficulty_mode == "padrao" else 5.8
				attack_timer = attack_cooldown
				_start_windup(target, 1.08, true, false, false)
				return
		elif role in ["shield_enemy", "elite_knight"] and has_shield_intact and target == hero and d <= attack_range + 0.45 and shield_bash_cd <= 0.0 and attack_timer <= 0.0:
			shield_bash_cd = 5.8 if difficulty_mode == "padrao" else 4.6
			attack_timer = attack_cooldown
			_start_windup(target, 0.62, false, false, true)
			return

		# Em duelo travado (For Honor), capitaes, elites e chefes tentam Quebra de Guarda se o heroi ficar so defendendo!
		if not is_ally and target == hero and hero.lock_duel_active and (is_officer_or_boss() or role in ["elite_knight", "shield_enemy"]) and d <= attack_range + 0.35 and gb_cd_timer <= 0.0 and attack_timer <= 0.0:
			if hero.is_blocking or randf() < 0.24:
				gb_cd_timer = 7.2 if difficulty_mode == "padrao" else 5.6
				attack_timer = attack_cooldown
				_start_windup(target, 0.62, false, false, false, true, "top")
				return

		if d <= attack_range and attack_timer <= 0.0:
			attack_timer = attack_cooldown * randf_range(0.90, 1.15)
			var wind := 0.64 if (not is_ally and target == hero) else 0.34
			if role == "footman" and target == hero:
				wind = 0.72
			if role == "dona_catarina" and target == hero:
				wind = 0.54
			if difficulty_mode == "veterano" and not is_ally and target == hero:
				wind -= 0.06
			if role in ["alferes", "captain_duarte", "dona_catarina", "dom_henrique"] and target == hero:
				boss_combo_left = 2 if boss_enraged else 1
			var chosen_dir := _pick_next_guard_dir("")
			if not is_ally and target == hero and hero.lock_duel_active and (is_officer_or_boss() or role == "elite_knight") and randf() < 0.62:
				chosen_dir = _pick_next_guard_dir(hero.stance_dir)
			_start_windup(target, wind, false, false, false, false, chosen_dir)


func _start_windup(target: Node3D, dur: float, unblockable: bool, is_charge: bool, is_bash := false, is_gb := false, p_dir := "") -> void:
	windup_active = true
	windup_timer = dur
	windup_duration = dur
	windup_unblockable = unblockable
	windup_is_charge = is_charge
	windup_is_bash = is_bash
	windup_is_gb = is_gb
	windup_target = target
	if p_dir in ["left", "top", "right"]:
		attack_dir = p_dir
	elif unblockable or is_charge:
		attack_dir = "top"
	else:
		attack_dir = _pick_next_guard_dir("")
	if not is_gb:
		guard_dir = attack_dir
	if target and is_instance_valid(target):
		var dir := target.global_position - global_position
		dir.y = 0.0
		if dir.length() > 0.1:
			rotation.y = atan2(-dir.x, -dir.z)
	if telegraph_ring and not is_ally:
		if unblockable:
			telegraph_mat.albedo_color = Color(0.98, 0.14, 0.12, 0.58)
			telegraph_mat.emission = Color(1.0, 0.16, 0.10)
		elif is_charge or is_bash:
			telegraph_mat.albedo_color = Color(1.0, 0.54, 0.14, 0.68)
			telegraph_mat.emission = Color(1.0, 0.52, 0.12)
		else:
			telegraph_mat.albedo_color = Color(1.0, 0.82, 0.18, 0.60)
			telegraph_mat.emission = Color(1.0, 0.80, 0.15)


func _move_toward(desired: Vector3, spd: float, delta: float, same_team: Array[VauUnit]) -> void:
	var to_dest := desired - global_position
	to_dest.y = 0.0
	var dist := to_dest.length()

	var sep := Vector3.ZERO
	for other in same_team:
		if other == self or not is_instance_valid(other) or not other.alive:
			continue
		var diff := global_position - other.global_position
		diff.y = 0.0
		var d2 := diff.length_squared()
		if d2 > 0.001 and d2 < 2.25:
			sep += diff.normalized() * (1.5 - sqrt(d2)) * 2.5

	var move_vec := Vector3.ZERO
	if dist > 1.25:
		move_vec = to_dest.normalized() * spd
	move_vec += sep

	var moved := false
	if move_vec.length() > 0.2:
		var flat := Vector3(move_vec.x, 0.0, move_vec.z)
		if flat.length() > 0.15:
			moved = true
			rotation.y = lerp_angle(rotation.y, atan2(-flat.x, -flat.z), clampf(delta * 9.0, 0.0, 1.0))
		global_position += flat * delta
		global_position = VauTerrain.clamp_to_map(global_position)
		walk_phase += delta * flat.length() * 1.4
		if is_mounted_boss and horse_node and is_instance_valid(horse_node):
			var gs := sin(walk_phase * 1.05)
			horse_node.rotation.x = lerpf(horse_node.rotation.x, gs * 0.09, clampf(delta * 10.0, 0.0, 1.0))
			horse_node.position.y = absf(gs) * 0.10
			if rig_root:
				rig_root.position.y = 1.05 + absf(gs) * 0.10
		elif not uses_glb and rig_root:
			rig_root.position.y = absf(sin(walk_phase)) * 0.15
	else:
		global_position.y = VauTerrain.get_height(global_position.x, global_position.z)
		if is_mounted_boss and horse_node and is_instance_valid(horse_node):
			horse_node.rotation.x = lerpf(horse_node.rotation.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			horse_node.position.y = lerpf(horse_node.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
			if rig_root:
				rig_root.position.y = 1.05
		elif uses_glb and rig_root:
			rig_root.position.y = 0.0

	if uses_glb and _anim_lock_timer <= 0.0:
		if moved:
			_play_unit_anim("run" if spd >= 6.0 else "walk", 0.14)
		else:
			_play_unit_anim("idle", 0.16)


func _find_target(opponents: Array[VauUnit], hero: HeroRecruit) -> Node3D:
	var best: Node3D = null
	var best_d := 999999.0
	for u in opponents:
		if not is_instance_valid(u) or not u.alive or (u.is_ally and u.panicked):
			continue
		var d := global_position.distance_to(u.global_position)
		if d < best_d:
			best_d = d
			best = u
	if not is_ally and hero and hero.alive:
		var dp := global_position.distance_to(hero.global_position) - (3.2 if is_boss_role() else 1.2)
		if dp < best_d:
			best = hero
	return best


func take_damage(amount: float, from_pos: Vector3, break_guard := false, kb_mult := 1.0, attacker_node: Node3D = null, attack_dir_in := "", duel_mode := false) -> Dictionary:
	if not alive:
		return {"dmg": 0.0, "shield_broken": false, "shield_blocked": false, "dir_blocked": false, "crit": false, "flanked": false, "boss_feint": false, "marked": false}

	var final_dmg := amount
	var broke_shield := false
	var shield_blocked := false
	var dir_blocked := false
	var is_crit := false
	var is_flanked := false
	var did_feint := false
	var was_marked := false

	# Verifica se o golpe veio pelas costas (flanco) -> ignora escudo e da +35% dano!
	var unit_fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y)).normalized()
	var to_atk := from_pos - global_position
	to_atk.y = 0.0
	if to_atk.length() > 0.1:
		var dot_front := unit_fwd.dot(to_atk.normalized())
		if dot_front < -0.25:
			is_flanked = true

	# Bloqueio Direcional estilo For Honor (em duelo travado, capitaes/elites/chefes defendem ataques leves na mesma direcao da guarda!)
	var dir_matches := duel_mode and (not is_ally) and (attack_dir_in in ["left", "top", "right"]) and (attack_dir_in == guard_dir) and (not windup_active) and (stagger_timer <= 0.0) and (not is_flanked)
	var can_dir_block := dir_matches and (not break_guard) and (is_officer_or_boss() or role in ["elite_knight", "shield_enemy"])

	if stagger_timer > 0.0:
		final_dmg *= 1.60 # Contra-ataque apos Parry, Quebra de Guarda ou Quebra de Postura!
		is_crit = true
	elif is_flanked:
		final_dmg *= 1.35
		if in_cabo_squad and formation_mode == "wedge":
			final_dmg *= 1.18 # Cunha e vulneravel nos flancos!
		is_crit = true
	elif in_cabo_squad and formation_mode == "shieldwall":
		final_dmg *= 0.50 # Muralha de Escudos protege muito contra dano frontal!
	elif can_dir_block:
		dir_blocked = true
		final_dmg *= 0.18
		guard_switch_timer = 0.85
	elif has_shield_intact:
		if break_guard:
			break_shield()
			broke_shield = true
			final_dmg *= 1.18
		elif not (duel_mode and attack_dir_in in ["left", "top", "right"] and attack_dir_in != guard_dir):
			# Em modo duelo For Honor, bater numa direcao ABERTA fura a guarda mesmo de escudeiros!
			shield_blocked = true
			final_dmg *= 0.30
			if not is_ally and role in ["shield_enemy", "elite_knight", "marechal_severino"]:
				shield_bash_cd = minf(shield_bash_cd, 0.35)

	# Especializacao Estrategista: Leitura de Brecha (+28% dano critico enquanto marcado!)
	if marked_timer > 0.0 and not is_ally:
		final_dmg *= marked_crit_mult
		is_crit = true
		was_marked = true

	hp -= final_dmg
	hit_flash_timer = 0.22
	# Flash emissivo real e recuo corporal no modelo 3D ao levar impacto!
	if dir_blocked or shield_blocked:
		_trigger_unit_hit_flash(Color(0.65, 0.85, 1.0, 0.50), 0.10)
		_hit_recoil_pitch = -0.14
	elif broke_shield or is_crit:
		_trigger_unit_hit_flash(Color(1.0, 0.86, 0.30, 0.68), 0.15)
		_hit_recoil_pitch = -0.34
		_hit_recoil_roll = randf_range(-0.22, 0.22)
	else:
		_trigger_unit_hit_flash(Color(1.0, 0.94, 0.86, 0.62), 0.12)
		_hit_recoil_pitch = -0.24 if not is_boss_role() else -0.14
		_hit_recoil_roll = randf_range(-0.16, 0.16)
	if not windup_active:
		_play_unit_anim("hit", 0.05, 0.22, true)

	# Chefes ageis/marciais punem spam de ataques leves com FINTA + Passo Lateral + Contra-Estocada!
	if role in ["alferes", "captain_duarte", "dona_catarina"] and alive and stagger_timer <= 0.0 and not windup_active:
		if not break_guard:
			boss_hits_taken_streak += 1
			var streak_lim := 2 if (role == "dona_catarina" or boss_enraged or difficulty_mode == "veterano") else 3
			if boss_hits_taken_streak >= streak_lim and boss_feint_cd <= 0.0 and attacker_node and is_instance_valid(attacker_node):
				boss_hits_taken_streak = 0
				boss_feint_cd = 3.6 if role == "dona_catarina" else (4.5 if difficulty_mode == "veterano" else 5.8)
				did_feint = true
				var side := Vector3(-unit_fwd.z, 0.0, unit_fwd.x) * (1.0 if randf() > 0.5 else -1.0)
				var dash_dist := 3.4 if role == "dona_catarina" else 2.5
				global_position = VauTerrain.clamp_to_map(global_position + side * dash_dist - unit_fwd * 1.1)
				boss_combo_left = 1 if (boss_enraged or role == "dona_catarina") else 0
				_start_windup(attacker_node, 0.36 if role == "dona_catarina" else 0.42, false, false, false)
				boss_event.emit(self, "feint")
		else:
			boss_hits_taken_streak = 0

	var kb_dir := global_position - from_pos
	kb_dir.y = 0.0
	if kb_dir.length() > 0.01 and not did_feint:
		var kb_str := (1.4 if role == "dom_henrique" else (1.8 if is_boss_role() else (2.2 if shield_blocked else 4.6))) * kb_mult
		knockback = kb_dir.normalized() * kb_str

	if hp_bar_fill and is_instance_valid(hp_bar_fill):
		hp_bar_fill.scale.x = maxf(0.01, clampf(hp / max_hp, 0.0, 1.0))

	if hp <= 0.0:
		alive = false
		_hit_overlay_timer = 0.0
		_apply_unit_overlay(rig_root, null)
		_cancel_windup()
		_hide_combat_markers_on_death()
		_play_unit_anim("death", 0.08, 99.0, true)
		_death_anim_played = true
		unit_died.emit(self)

	return {
		"dmg": final_dmg,
		"shield_broken": broke_shield,
		"shield_blocked": shield_blocked,
		"dir_blocked": dir_blocked,
		"crit": is_crit,
		"flanked": is_flanked,
		"boss_feint": did_feint,
		"marked": was_marked,
	}


func _trigger_unit_hit_flash(col: Color, dur: float) -> void:
	if _hit_overlay_mat == null:
		return
	_hit_overlay_mat.albedo_color = col
	_hit_overlay_timer = maxf(_hit_overlay_timer, dur)
	_apply_unit_overlay(rig_root, _hit_overlay_mat)


func _apply_unit_overlay(node: Node, mat: Material) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_overlay = mat
	for ch in node.get_children():
		_apply_unit_overlay(ch, mat)

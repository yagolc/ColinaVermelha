class_name HeroRecruit
extends Node3D

## Heroi controlado pelo jogador em COROA DO PLANALTO (Atos I, II e III).
## Combate completo do GDD:
## - Ataque Leve (3 golpes) + Ataque Forte (toque rapido ou carregado) + Combos Mistos (Leve->Forte)
## - Folego (Stamina) + Quebra de Guarda + Bloqueio + Aparar Perfeito (Parry) + Contra-Ataque (Riposte)
## - 3 Estilos de Arma com 3 Skills Ativas (1/2/3) + Passiva de Maestria real
## - Driver de Animacoes KayKit GLB (com fallback procedural) + 5 Patentes + Cavalo de Guerra [H]
## - Integracao com Arvore de Comando (Estrategista / Instintivo) e Planos Pre-Batalha.

signal attack_performed(info: Dictionary)
signal skill_performed(info: Dictionary)
signal parry_succeeded(attacker: Node3D, pos: Vector3, bastion_active: bool)
signal block_succeeded(pos: Vector3)
signal guard_broken(pos: Vector3)
signal feint_performed(stance_dir: String, pos: Vector3)
signal guard_break_performed(info: Dictionary)
signal counter_gb_succeeded(attacker: Node3D, pos: Vector3)
signal brace_counter_triggered(attacker: Node3D, pos: Vector3, damage: float)
signal charge_full_reached()
signal hero_damaged(current_hp: float, max_hp: float, wounded_level: int)
signal hero_downed()
signal horse_trample_hit(origin: Vector3, forward: Vector3, damage: float)
signal mount_toggled(mounted: bool)

var weapon_style := "sword_shield" # sword_shield, halberd, greatsword
var weapon_mastery: Dictionary = {
	"sword_shield": 0.0,
	"halberd": 0.0,
	"greatsword": 0.0,
}

var base_max_hp := 170.0
var max_hp := 170.0
var hp := 170.0
var difficulty_mode := "padrao"
var rank_id := "recruta" # recruta, cabo, capitao, coronel, general
var is_cabo_rank := false
var active_formation := "none" # none, wedge, shieldwall, pincer
var in_woods := false
var wounded_level := 0
var alive := true

# Bonus de Campanha (Arvore de Comando + Plano Pre-Batalha + Delegacao)
var melee_damage_mult := 1.0
var impetus_gain_mult := 1.0
var charge_damage_mult := 1.0
var move_speed_mult := 1.0
var terrain_slow_mult := 1.0
var arrow_defense_mod := 0.0

# Buffs ativos de Comando (Manobra Coordenada & Grito da Virada)
var maneuver_dr_timer := 0.0
var warcry_aura_timer := 0.0
var warcry_dmg_mult := 1.0
var warcry_spd_mult := 1.0

# Cavalo de Guerra [H] (Capitao 100+)
var has_horse_unlocked := false
var is_mounted := false
var horse_node: Node3D = null
var horse_trample_cd := 0.0
var hoof_sfx_timer := 0.0

# Folego (Stamina) e Impeto
var max_stamina := 100.0
var stamina := 100.0
var stamina_regen_delay := 0.0
var guard_break_timer := 0.0

var impetus := 20.0
var max_impetus := 100.0
var skill_cooldowns: Array[float] = [0.0, 0.0, 0.0]

# Movimento, Inercia, Passada Suave, Fila de Comandos (Input Buffer) e Defesa
var forward_dir := Vector3(0.0, 0.0, -1.0)
var move_speed := 8.1
var move_velocity := Vector3.ZERO
var lunge_vel := Vector3.ZERO
var in_mud := false
var _input_buffer_action := ""
var _input_buffer_timer := 0.0
var _buffered_heavy_ratio := 0.0
var _hit_overlay_mat: StandardMaterial3D = null
var _hit_overlay_timer := 0.0
var _slash_dir_sign := 1.0
var _slash_start_yaw := 0.0
var _slash_sweep_total := 2.4

# Cadencia de golpe (pequeno windup real antes do impacto para peso marcial)
var pending_attack_timer := 0.0
var pending_attack_payload: Dictionary = {}

var is_blocking := false
var parry_window_timer := 0.0
var block_flash := 0.0
var riposte_window_timer := 0.0
var riposte_target: Node3D = null

# Sistema Direcional estilo For Honor (Guarda 3 Direcoes: left / top / right)
var stance_dir := "top" # left, top, right
var lock_duel_active := false
var _stance_mouse_acc := Vector2.ZERO
var _stance_switch_cd := 0.0
var gb_cooldown := 0.0
var incoming_gb_counter_timer := 0.0
var incoming_gb_attacker: Node3D = null
var last_duel_feedback := ""
var last_duel_feedback_timer := 0.0

# Ataque Forte (Carregado) + Hiper-Armadura + Buffs de Skills
var charging_heavy := false
var heavy_charge_time := 0.0
var heavy_charge_notified := false
var hyper_armor_timer := 0.0
var bastion_timer := 0.0        # Skill 3 Espada e Escudo: Bastilha de Ferro
var brace_timer := 0.0          # Skill 2 Alabarda: Lanca Fincada
var whirlwind_timer := 0.0      # Skill 3 Alabarda: Turbilhao da Vanguarda
var whirlwind_pulse_cd := 0.0

# Esquiva
var dash_timer := 0.0
var dash_cooldown := 0.0
var dash_dir := Vector3.ZERO
var invuln_timer := 0.0

# Animacao e Combos
var combo_step := 0
var combo_reset_timer := 0.0
var attack_cooldown := 0.0
var swing_anim := 0.0
var heavy_anim := 0.0
var thrust_anim := 0.0
var skill_anim := 0.0
var walk_phase := 0.0
var hit_flash := 0.0
var showcase_time := 0.0
var showcase_flourish := 0.0

# Rig 3D + Driver KayKit GLB
var rig_root: Node3D
var body_pivot: Node3D
var weapon_pivot: Node3D
var shield_pivot: Node3D
var anim_player: AnimationPlayer = null
var anim_map: Dictionary = {}
var uses_glb := false
var model_node: Node3D = null
var _cur_anim_state := ""
var _anim_lock_timer := 0.0
var _death_anim_played := false

# Efeitos visuais de combate
var slash_arc: MeshInstance3D
var slash_mat: StandardMaterial3D
var thrust_fx: MeshInstance3D
var thrust_mat: StandardMaterial3D
var parry_ring: MeshInstance3D
var parry_ring_mat: StandardMaterial3D
var aura_ring: MeshInstance3D
var aura_mat: StandardMaterial3D
var slash_timer := 0.0
var slash_kind := "light" # light, heavy, thrust, spin


func _ready() -> void:
	set_weapon_style("sword_shield")


func get_weapon_profile(style: String = weapon_style) -> Dictionary:
	match style:
		"halberd":
			return {
				"name": "Alabarda / Lanca Longa",
				"passive_name": "Alcance Dominante",
				"passive_desc": "Acertar com a ponta da haste da +25% dano e interrompe golpes inimigos antes de encostarem.",
				"dmg": [30.0, 36.0, 48.0],
				"heavy_dmg": 64.0,
				"radius": 5.1,
				"heavy_radius": 5.5,
				"arc_dot": -0.18,
				"cd": [0.46, 0.48, 0.64],
				"heavy_cd": 0.80,
				"windup": 0.12,
				"heavy_windup": 0.17,
				"light_stam": 10.0,
				"parry_win": 0.30,
				"block_mult": 0.28,
				"block_stam": 15.0,
				"speed_mult": 0.99,
				"skills": [
					{
						"id": "halberd_sweep",
						"name": "Varredura em Arco",
						"short": "Varredura",
						"cost": 35.0,
						"cd": 6.0,
						"dmg": 48.0,
						"rad": 5.8,
						"posture": 48.0,
						"desc": "Golpe amplo de 360 graus que limpa a linha e empurra inimigos.",
					},
					{
						"id": "halberd_brace",
						"name": "Lanca Fincada",
						"short": "Lanca Finc.",
						"cost": 45.0,
						"cd": 7.5,
						"dmg": 68.0,
						"rad": 5.4,
						"posture": 78.0,
						"desc": "Finca a haste no chao (2.0s): trava investidas de chefe e contra-ataca com dano critico.",
					},
					{
						"id": "halberd_whirl",
						"name": "Turbilhao da Vanguarda",
						"short": "Turbilhao",
						"cost": 65.0,
						"cd": 12.0,
						"dmg": 34.0,
						"rad": 5.6,
						"posture": 38.0,
						"desc": "Avanco giratorio (3 golpes amplos) que rasga a linha inimiga.",
					},
				],
			}
		"greatsword":
			return {
				"name": "Montante (Espadao)",
				"passive_name": "Furia Inabalavel",
				"passive_desc": "Golpes fortes e Skills tem Hiper-Armadura (nao sao interrompidos) e abates causam choque de medo.",
				"dmg": [40.0, 48.0, 64.0],
				"heavy_dmg": 88.0,
				"radius": 4.6,
				"heavy_radius": 5.2,
				"arc_dot": -0.28,
				"cd": [0.54, 0.58, 0.76],
				"heavy_cd": 0.90,
				"windup": 0.15,
				"heavy_windup": 0.20,
				"light_stam": 12.0,
				"parry_win": 0.28,
				"block_mult": 0.32,
				"block_stam": 16.0,
				"speed_mult": 0.95,
				"skills": [
					{
						"id": "great_breaker",
						"name": "Quebra-Muralha",
						"short": "Quebra-Mur.",
						"cost": 35.0,
						"cd": 6.5,
						"dmg": 64.0,
						"rad": 4.9,
						"posture": 75.0,
						"desc": "Impacto vertical brutal que estilhaca escudos e quebra posturas.",
					},
					{
						"id": "great_storm",
						"name": "Corte da Tempestade",
						"short": "Tempestade",
						"cost": 50.0,
						"cd": 8.5,
						"dmg": 78.0,
						"rad": 5.6,
						"posture": 68.0,
						"desc": "Corte horizontal carregado com Hiper-Armadura que arremessa soldados longe.",
					},
					{
						"id": "great_weight",
						"name": "Peso do General",
						"short": "Peso Gen.",
						"cost": 70.0,
						"cd": 14.0,
						"dmg": 88.0,
						"rad": 6.6,
						"posture": 92.0,
						"desc": "Impacto esmagador que treme o chao, derruba rivais e inflama a moral (+18).",
					},
				],
			}
		_:
			return {
				"name": "Espada e Escudo",
				"passive_name": "Mestre do Aparar",
				"passive_desc": "Maior janela de Parry (0.38s); aparar perfeito recupera +48 Folego e sobe +14 Moral aliada.",
				"dmg": [27.0, 32.0, 44.0],
				"heavy_dmg": 58.0,
				"radius": 3.8,
				"heavy_radius": 4.3,
				"arc_dot": -0.12,
				"cd": [0.36, 0.38, 0.52],
				"heavy_cd": 0.68,
				"windup": 0.09,
				"heavy_windup": 0.14,
				"light_stam": 8.5,
				"parry_win": 0.38,
				"block_mult": 0.12,
				"block_stam": 10.0,
				"speed_mult": 1.06,
				"skills": [
					{
						"id": "sword_bash",
						"name": "Encontrao de Escudo",
						"short": "Encontrao",
						"cost": 35.0,
						"cd": 5.5,
						"dmg": 40.0,
						"rad": 4.3,
						"posture": 72.0,
						"desc": "Avanco firme de escudo que estilhaca guarda e atordoa quem estiver a frente.",
					},
					{
						"id": "sword_thrust",
						"name": "Estocada de Brecha",
						"short": "Estocada",
						"cost": 45.0,
						"cd": 7.0,
						"dmg": 58.0,
						"rad": 5.4,
						"posture": 55.0,
						"desc": "Avanco perfurante veloz (+65% dano letal em alvos atordoados ou logo apos Parry).",
					},
					{
						"id": "sword_bastion",
						"name": "Bastilha de Ferro",
						"short": "Bastilha",
						"cost": 65.0,
						"cd": 13.0,
						"dmg": 36.0,
						"rad": 5.2,
						"posture": 65.0,
						"desc": "Por 8s, bloqueio gasta metade do folego e cada Parry solta onda que derruba quem cerca.",
					},
				],
			}


func get_mastery_level(style: String = weapon_style) -> int:
	return 1 + int(floor(float(weapon_mastery.get(style, 0.0)) / 100.0))


func load_mastery(saved: Dictionary) -> void:
	for k in ["sword_shield", "halberd", "greatsword"]:
		weapon_mastery[k] = maxf(0.0, float(saved.get(k, 0.0)))


func export_mastery() -> Dictionary:
	return weapon_mastery.duplicate(true)


func add_mastery(xp: float) -> void:
	weapon_mastery[weapon_style] = float(weapon_mastery.get(weapon_style, 0.0)) + xp


func add_impetus(amount: float) -> void:
	var gained := amount * impetus_gain_mult if amount > 0.0 else amount
	impetus = clampf(impetus + gained, 0.0, max_impetus)


func add_stamina(amount: float) -> void:
	stamina = clampf(stamina + amount, 0.0, max_stamina)


func spend_stamina(cost: float) -> void:
	stamina = maxf(0.0, stamina - cost)
	stamina_regen_delay = 0.62


func apply_campaign_bonuses(bonuses: Dictionary) -> void:
	has_horse_unlocked = bool(bonuses.get("has_horse", false))
	melee_damage_mult = maxf(0.5, float(bonuses.get("melee_damage_mult", 1.0)))
	impetus_gain_mult = maxf(0.5, float(bonuses.get("impetus_gain_mult", 1.0)))
	charge_damage_mult = maxf(0.5, float(bonuses.get("charge_damage_mult", 1.0)))
	move_speed_mult = maxf(0.5, float(bonuses.get("move_speed_mult", 1.0)))
	terrain_slow_mult = clampf(float(bonuses.get("terrain_slow_mult", 1.0)), 0.1, 1.5)
	arrow_defense_mod = float(bonuses.get("arrow_defense_mod", 0.0))
	var r_id := str(bonuses.get("rank_id", ""))
	if not r_id.is_empty():
		set_rank_id(r_id)


func trigger_maneuver_buff(dur: float, stam_refund: float) -> void:
	maneuver_dr_timer = maxf(maneuver_dr_timer, dur)
	add_stamina(stam_refund)


func trigger_warcry_aura(dur: float, dmg_m: float, spd_m: float, heal_ratio: float) -> void:
	warcry_aura_timer = maxf(warcry_aura_timer, dur)
	warcry_dmg_mult = maxf(1.0, dmg_m)
	warcry_spd_mult = maxf(1.0, spd_m)
	if heal_ratio > 0.0 and alive:
		hp = minf(max_hp, hp + max_hp * heal_ratio)
		hero_damaged.emit(hp, max_hp, wounded_level)
	_play_glb_anim("cheer", 0.10, 0.55, true)


func toggle_mount() -> bool:
	if not alive or not has_horse_unlocked or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		return false
	if horse_node == null or not is_instance_valid(horse_node):
		horse_node = VisualFactory.build_warhorse(true, "coroa_planalto")
		add_child(horse_node)
	is_mounted = not is_mounted
	horse_node.visible = is_mounted
	horse_node.rotation = Vector3.ZERO
	horse_node.position = Vector3.ZERO
	if rig_root and is_instance_valid(rig_root):
		rig_root.position.y = 0.94 if is_mounted else 0.0
	horse_trample_cd = 0.25
	hoof_sfx_timer = 0.18
	if is_mounted:
		brace_timer = 0.0
	mount_toggled.emit(is_mounted)
	return true


func dismount_quietly() -> void:
	is_mounted = false
	if horse_node and is_instance_valid(horse_node):
		horse_node.visible = false
		horse_node.rotation = Vector3.ZERO
		horse_node.position = Vector3.ZERO
	if rig_root and is_instance_valid(rig_root):
		rig_root.position.y = 0.0


func _get_rig_role_for_rank() -> String:
	match rank_id:
		"cabo":
			return "hero_cabo"
		"capitao":
			return "hero_capitao"
		"coronel":
			return "hero_coronel"
		"general":
			return "hero_general"
		_:
			return "hero"


func set_rank_id(p_rank_id: String) -> void:
	var clean := p_rank_id if p_rank_id in ["recruta", "cabo", "capitao", "coronel", "general"] else "recruta"
	var new_cabo := (clean != "recruta")
	if rank_id == clean and is_cabo_rank == new_cabo:
		return
	rank_id = clean
	is_cabo_rank = new_cabo
	set_weapon_style(weapon_style)


func set_rank_visual(is_cabo: bool) -> void:
	if is_cabo and rank_id == "recruta":
		set_rank_id("cabo")
	elif not is_cabo and rank_id != "recruta":
		set_rank_id("recruta")


func _resolve_anim_state(logical_state: String) -> String:
	if anim_map.has(logical_state):
		return logical_state
	match logical_state:
		"walk_back", "strafe_left", "strafe_right":
			return "walk"
		"dodge_back", "dodge_left", "dodge_right":
			return "dodge"
		"attack_2":
			return "attack_alt" if anim_map.has("attack_alt") else "attack"
		"attack_3":
			return "heavy" if anim_map.has("heavy") else "attack"
		"thrust":
			return "heavy" if anim_map.has("heavy") else "attack"
		"spin":
			return "heavy" if anim_map.has("heavy") else ("attack_alt" if anim_map.has("attack_alt") else "attack")
		_:
			return logical_state


func play_cutscene_anim(logical_state: String, blend: float = 0.14, speed_scale: float = 0.90) -> void:
	if uses_glb and anim_player and is_instance_valid(anim_player):
		anim_player.speed_scale = speed_scale
	_play_glb_anim(logical_state, blend, 0.0, true)


func _play_glb_anim(logical_state: String, blend: float = 0.14, lock_dur: float = 0.0, force_restart: bool = false) -> void:
	if not uses_glb or anim_player == null or not is_instance_valid(anim_player):
		return
	var resolved := _resolve_anim_state(logical_state)
	if not force_restart and _cur_anim_state == resolved and lock_dur <= 0.0 and anim_player.is_playing():
		return
	if force_restart and anim_player.is_playing():
		var target_clip := str(anim_map.get(resolved, resolved))
		if anim_player.current_animation == target_clip:
			anim_player.stop()
	var spd_scale := 0.92
	if weapon_style == "greatsword" and logical_state in ["attack", "attack_2", "attack_3", "heavy", "spin"]:
		spd_scale = 0.80
	elif weapon_style == "halberd" and logical_state in ["attack", "attack_2", "attack_3", "heavy", "spin"]:
		spd_scale = 0.86
	anim_player.speed_scale = spd_scale
	if AssetCatalog.play_anim(anim_player, anim_map, resolved, blend):
		_cur_anim_state = resolved
		if lock_dur > 0.0:
			_anim_lock_timer = maxf(_anim_lock_timer, lock_dur)


func set_weapon_style(style: String) -> void:
	weapon_style = style
	if rig_root and is_instance_valid(rig_root):
		rig_root.queue_free()

	var parts := VisualFactory.build_warrior_rig(_get_rig_role_for_rank(), true, weapon_style, "coroa_planalto")
	rig_root = parts.get("root") as Node3D
	body_pivot = parts.get("body") as Node3D
	weapon_pivot = parts.get("weapon") as Node3D
	shield_pivot = parts.get("shield") as Node3D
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
		rig_root.position.y = 0.94 if is_mounted else 0.0
	if uses_glb:
		_play_glb_anim("idle", 0.05)

	if not slash_arc or not is_instance_valid(slash_arc):
		slash_arc = MeshInstance3D.new()
		slash_arc.mesh = _build_slash_blade_mesh(1.35, 2.55, 145.0, 18)
		slash_mat = StandardMaterial3D.new()
		slash_mat.albedo_color = Color(1.0, 0.94, 0.72, 0.88)
		slash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		slash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		slash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		slash_mat.vertex_color_use_as_albedo = true
		slash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		slash_arc.material_override = slash_mat
		slash_arc.position = Vector3(0.0, 1.32, -0.35)
		slash_arc.visible = false
		slash_arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(slash_arc)

	if not thrust_fx or not is_instance_valid(thrust_fx):
		thrust_fx = MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.02
		cone.bottom_radius = 0.24
		cone.height = 3.4
		thrust_fx.mesh = cone
		thrust_mat = StandardMaterial3D.new()
		thrust_mat.albedo_color = Color(1.0, 0.96, 0.75, 0.82)
		thrust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		thrust_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		thrust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		thrust_fx.material_override = thrust_mat
		thrust_fx.rotation_degrees.x = -90.0
		thrust_fx.position = Vector3(0.0, 1.28, -2.1)
		thrust_fx.visible = false
		thrust_fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(thrust_fx)

	if _hit_overlay_mat == null:
		_hit_overlay_mat = StandardMaterial3D.new()
		_hit_overlay_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_hit_overlay_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_hit_overlay_mat.albedo_color = Color(1.0, 0.35, 0.25, 0.0)

	if not parry_ring or not is_instance_valid(parry_ring):
		parry_ring = MeshInstance3D.new()
		var ptorus := TorusMesh.new()
		ptorus.inner_radius = 1.18
		ptorus.outer_radius = 1.38
		ptorus.rings = 24
		ptorus.ring_segments = 8
		parry_ring.mesh = ptorus
		parry_ring_mat = StandardMaterial3D.new()
		parry_ring_mat.albedo_color = Color(1.0, 0.90, 0.35, 0.72)
		parry_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		parry_ring_mat.emission_enabled = true
		parry_ring_mat.emission = Color(1.0, 0.86, 0.25)
		parry_ring_mat.emission_energy_multiplier = 2.4
		parry_ring.material_override = parry_ring_mat
		parry_ring.position = Vector3(0.0, 0.14, 0.0)
		parry_ring.visible = false
		parry_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(parry_ring)

	if not aura_ring or not is_instance_valid(aura_ring):
		aura_ring = MeshInstance3D.new()
		var atorus := TorusMesh.new()
		atorus.inner_radius = 1.42
		atorus.outer_radius = 1.66
		atorus.rings = 28
		atorus.ring_segments = 8
		aura_ring.mesh = atorus
		aura_mat = StandardMaterial3D.new()
		aura_mat.albedo_color = Color(0.98, 0.56, 0.14, 0.55)
		aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		aura_mat.emission_enabled = true
		aura_mat.emission = Color(1.0, 0.60, 0.15)
		aura_mat.emission_energy_multiplier = 2.2
		aura_ring.material_override = aura_mat
		aura_ring.position = Vector3(0.0, 0.16, 0.0)
		aura_ring.visible = false
		aura_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(aura_ring)


func _build_slash_blade_mesh(inner_r: float, outer_r: float, arc_deg: float, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_rad := deg_to_rad(arc_deg * 0.5)
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var a0 := lerpf(-half_rad, half_rad, t0)
		var a1 := lerpf(-half_rad, half_rad, t1)
		# Largura afina nas pontas (crescente de lamina afiada)
		var w0 := sin(t0 * PI)
		var w1 := sin(t1 * PI)
		var r_in0 := lerpf(outer_r * 0.92, inner_r, pow(w0, 0.72))
		var r_in1 := lerpf(outer_r * 0.92, inner_r, pow(w1, 0.72))
		var r_out0 := outer_r * (0.94 + 0.06 * w0)
		var r_out1 := outer_r * (0.94 + 0.06 * w1)
		# Cauda esmaece para tras, ponta na frente brilha forte
		var alpha0 := pow(t0, 1.35) * (0.20 + 0.80 * w0)
		var alpha1 := pow(t1, 1.35) * (0.20 + 0.80 * w1)
		var p_in0 := Vector3(sin(a0) * r_in0, 0.0, -cos(a0) * r_in0)
		var p_out0 := Vector3(sin(a0) * r_out0, 0.0, -cos(a0) * r_out0)
		var p_in1 := Vector3(sin(a1) * r_in1, 0.0, -cos(a1) * r_in1)
		var p_out1 := Vector3(sin(a1) * r_out1, 0.0, -cos(a1) * r_out1)
		var c_in0 := Color(1.0, 1.0, 1.0, alpha0 * 0.08)
		var c_out0 := Color(1.0, 1.0, 1.0, alpha0)
		var c_in1 := Color(1.0, 1.0, 1.0, alpha1 * 0.08)
		var c_out1 := Color(1.0, 1.0, 1.0, alpha1)

		st.set_color(c_in0)
		st.add_vertex(p_in0)
		st.set_color(c_out0)
		st.add_vertex(p_out0)
		st.set_color(c_out1)
		st.add_vertex(p_out1)

		st.set_color(c_in0)
		st.add_vertex(p_in0)
		st.set_color(c_out1)
		st.add_vertex(p_out1)
		st.set_color(c_in1)
		st.add_vertex(p_in1)
	return st.commit()


func _set_hit_overlay(col: Color, dur: float) -> void:
	if _hit_overlay_mat == null:
		return
	_hit_overlay_mat.albedo_color = col
	_hit_overlay_timer = maxf(_hit_overlay_timer, dur)
	_apply_overlay_recursive(rig_root, _hit_overlay_mat)


func _apply_overlay_recursive(node: Node, mat: Material) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_overlay = mat
	for ch in node.get_children():
		_apply_overlay_recursive(ch, mat)


func apply_lunge(dir: Vector3, speed: float) -> void:
	var d := dir
	d.y = 0.0
	if d.length() > 0.05:
		lunge_vel = d.normalized() * speed


func queue_combat_input(action: String, heavy_ratio := 0.0) -> void:
	_input_buffer_action = action
	_input_buffer_timer = 0.22
	_buffered_heavy_ratio = heavy_ratio


func reset_for_battle(pos: Vector3, p_difficulty := "padrao", bonus_stamina := 0.0, bonus_impetus := 0.0) -> void:
	difficulty_mode = p_difficulty
	base_max_hp = 145.0 if difficulty_mode == "veterano" else 170.0
	alive = true
	wounded_level = 0
	max_hp = base_max_hp
	hp = max_hp
	max_stamina = 100.0 + maxf(0.0, bonus_stamina)
	stamina = max_stamina
	stamina_regen_delay = 0.0
	guard_break_timer = 0.0
	impetus = clampf(20.0 + maxf(0.0, bonus_impetus), 0.0, max_impetus)
	skill_cooldowns = [0.0, 0.0, 0.0]
	is_blocking = false
	parry_window_timer = 0.0
	riposte_window_timer = 0.0
	riposte_target = null
	stance_dir = "top"
	lock_duel_active = false
	_stance_mouse_acc = Vector2.ZERO
	_stance_switch_cd = 0.0
	gb_cooldown = 0.0
	incoming_gb_counter_timer = 0.0
	incoming_gb_attacker = null
	last_duel_feedback = ""
	last_duel_feedback_timer = 0.0
	charging_heavy = false
	heavy_charge_time = 0.0
	heavy_charge_notified = false
	hyper_armor_timer = 0.0
	bastion_timer = 0.0
	brace_timer = 0.0
	whirlwind_timer = 0.0
	whirlwind_pulse_cd = 0.0
	maneuver_dr_timer = 0.0
	warcry_aura_timer = 0.0
	warcry_dmg_mult = 1.0
	warcry_spd_mult = 1.0
	dash_timer = 0.0
	dash_cooldown = 0.0
	invuln_timer = 0.0
	attack_cooldown = 0.0
	pending_attack_timer = 0.0
	pending_attack_payload.clear()
	move_velocity = Vector3.ZERO
	lunge_vel = Vector3.ZERO
	_input_buffer_action = ""
	_input_buffer_timer = 0.0
	_hit_overlay_timer = 0.0
	_apply_overlay_recursive(rig_root, null)
	combo_step = 0
	horse_trample_cd = 0.0
	hoof_sfx_timer = 0.0
	_anim_lock_timer = 0.0
	_cur_anim_state = ""
	_death_anim_played = false
	dismount_quietly()
	global_position = VauTerrain.clamp_to_map(pos)
	if rig_root:
		rig_root.rotation = Vector3.ZERO
		rig_root.position = Vector3.ZERO
	_play_glb_anim("idle", 0.08, 0.0, true)
	hero_damaged.emit(hp, max_hp, wounded_level)


func prepare_showcase(pos: Vector3, yaw := -0.45) -> void:
	alive = true
	is_blocking = false
	parry_window_timer = 0.0
	block_flash = 0.0
	slash_timer = 0.0
	charging_heavy = false
	bastion_timer = 0.0
	brace_timer = 0.0
	maneuver_dr_timer = 0.0
	warcry_aura_timer = 0.0
	_anim_lock_timer = 0.0
	_death_anim_played = false
	dismount_quietly()
	if slash_arc:
		slash_arc.visible = false
	if thrust_fx:
		thrust_fx.visible = false
	if parry_ring:
		parry_ring.visible = false
	if aura_ring:
		aura_ring.visible = false
	global_position = VauTerrain.clamp_to_map(pos)
	rotation = Vector3(0.0, yaw, 0.0)
	if rig_root:
		rig_root.rotation = Vector3.ZERO
		rig_root.position = Vector3.ZERO
	_play_glb_anim("idle", 0.08, 0.0, true)


func trigger_showcase_flourish() -> void:
	showcase_flourish = 1.0
	_play_glb_anim("cheer", 0.10, 0.85, true)


func step_showcase(delta: float, target_yaw: float) -> void:
	showcase_time += delta
	showcase_flourish = maxf(0.0, showcase_flourish - delta * 2.4)
	_anim_lock_timer = maxf(0.0, _anim_lock_timer - delta)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 8.0, 0.0, 1.0))

	if uses_glb:
		if rig_root:
			rig_root.rotation = Vector3.ZERO
			rig_root.position = Vector3.ZERO
		if _anim_lock_timer <= 0.0:
			_play_glb_anim("idle", 0.18)
		return

	if rig_root:
		rig_root.rotation = Vector3.ZERO
		rig_root.position.y = sin(showcase_time * 2.2) * 0.035
	if body_pivot:
		var breath := 1.0 + sin(showcase_time * 2.2) * 0.014
		body_pivot.scale = Vector3(1.0, breath, 1.0)
	if weapon_pivot:
		if showcase_flourish > 0.01:
			weapon_pivot.rotation.x = -sin(showcase_flourish * PI) * 1.15
			weapon_pivot.rotation.y = sin(showcase_flourish * PI) * 0.65
		else:
			weapon_pivot.rotation.x = lerpf(weapon_pivot.rotation.x, -0.18 + sin(showcase_time * 1.8) * 0.06, clampf(delta * 6.0, 0.0, 1.0))
			weapon_pivot.rotation.y = lerpf(weapon_pivot.rotation.y, 0.14, clampf(delta * 6.0, 0.0, 1.0))
	if shield_pivot:
		shield_pivot.position = shield_pivot.position.lerp(Vector3(-0.46, 0.98, -0.25), clampf(delta * 8.0, 0.0, 1.0))
		shield_pivot.rotation = shield_pivot.rotation.lerp(Vector3(0.0, 0.28, 0.0), clampf(delta * 8.0, 0.0, 1.0))


func revive_at_medic(pos: Vector3, new_wounded_level: int) -> void:
	alive = true
	wounded_level = new_wounded_level
	var hp_mult := maxf(0.55, 1.0 - float(wounded_level) * 0.20)
	max_hp = round(base_max_hp * hp_mult)
	hp = max_hp
	stamina = max_stamina
	guard_break_timer = 0.0
	invuln_timer = 1.6
	dash_timer = 0.0
	is_blocking = false
	charging_heavy = false
	parry_window_timer = 0.0
	riposte_window_timer = 0.0
	_anim_lock_timer = 0.0
	_death_anim_played = false
	dismount_quietly()
	global_position = VauTerrain.clamp_to_map(pos)
	if rig_root:
		rig_root.rotation = Vector3.ZERO
		rig_root.position = Vector3.ZERO
	_play_glb_anim("idle", 0.10, 0.0, true)
	hero_damaged.emit(hp, max_hp, wounded_level)


func set_stance_dir(new_dir: String) -> bool:
	if new_dir not in ["left", "top", "right"]:
		return false
	if stance_dir == new_dir:
		return false
	stance_dir = new_dir
	_stance_switch_cd = 0.09
	return true


func shift_stance_from_mouse(rel: Vector2) -> String:
	if not alive or not lock_duel_active or _stance_switch_cd > 0.0:
		return ""
	_stance_mouse_acc += rel
	var thresh := 14.0
	if _stance_mouse_acc.length() < thresh:
		return ""
	var desired := stance_dir
	# Cima exige movimento claro para cima (y negativo); esquerda/direita usa eixo X
	if _stance_mouse_acc.y < -thresh * 0.85 and absf(_stance_mouse_acc.y) >= absf(_stance_mouse_acc.x) * 0.80:
		desired = "top"
	elif _stance_mouse_acc.x < -thresh * 0.70:
		desired = "left"
	elif _stance_mouse_acc.x > thresh * 0.70:
		desired = "right"
	_stance_mouse_acc = Vector2.ZERO
	if set_stance_dir(desired):
		return desired
	return ""


func trigger_duel_feedback(msg: String, dur := 0.75) -> void:
	last_duel_feedback = msg
	last_duel_feedback_timer = dur


func can_feint() -> bool:
	if not alive or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		return false
	if charging_heavy:
		return true
	if pending_attack_timer > 0.04 and str(pending_attack_payload.get("kind", "")) == "heavy":
		return true
	return false


func try_feint() -> bool:
	if not can_feint():
		return false
	var f_dir := stance_dir
	charging_heavy = false
	heavy_charge_time = 0.0
	heavy_charge_notified = false
	pending_attack_timer = 0.0
	pending_attack_payload.clear()
	attack_cooldown = 0.12
	heavy_anim = 0.0
	slash_timer = 0.0
	spend_stamina(8.0)
	_play_glb_anim("idle", 0.06, 0.08, true)
	trigger_duel_feedback("FINTA!", 0.65)
	feint_performed.emit(f_dir, global_position + Vector3(0.0, 1.35, 0.0))
	return true


func try_directional_parry(lock_target: Node3D) -> bool:
	# Em modo duelo For Honor, apertar [E] ou [Dir] no clarao branco com a guarda na mesma direcao
	# executa Parry Direcional instantaneo (inclusive contra golpes laranja/vermelho nao bloqueaveis)!
	if not alive or not lock_duel_active or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		return false
	if not is_instance_valid(lock_target) or not (lock_target is VauUnit):
		return false
	var lu := lock_target as VauUnit
	if not lu.alive or not lu.is_in_parry_window():
		return false
	if lu.attack_dir != stance_dir:
		return false
	if global_position.distance_to(lu.global_position) > lu.attack_range + 3.8:
		return false
	# Cancela o golpe do chefe na hora e executa Parry Perfeito!
	lu._cancel_windup()
	charging_heavy = false
	heavy_charge_time = 0.0
	pending_attack_timer = 0.0
	pending_attack_payload.clear()
	parry_window_timer = 0.0
	block_flash = 0.36
	var stam_gain := 48.0 if weapon_style == "sword_shield" else 36.0
	add_stamina(stam_gain)
	add_impetus(30.0)
	add_mastery(28.0)
	riposte_window_timer = 1.35
	riposte_target = lu
	_play_glb_anim("block_hit", 0.05, 0.20, true)
	trigger_duel_feedback("PARRY!", 0.85)
	parry_succeeded.emit(lu, global_position + Vector3(0.0, 1.35, 0.0), bastion_timer > 0.0)
	return true


func try_guard_break(lock_target: Node3D = null) -> bool:
	if not alive or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		return false
	# 1) Contra-Quebra de Guarda (Counter Guard Break) se o inimigo acabou de agarrar voce!
	if incoming_gb_counter_timer > 0.0 and is_instance_valid(incoming_gb_attacker):
		var atk := incoming_gb_attacker
		incoming_gb_counter_timer = 0.0
		incoming_gb_attacker = null
		guard_break_timer = 0.0
		add_stamina(18.0)
		add_impetus(14.0)
		_play_glb_anim("block_hit", 0.05, 0.22, true)
		trigger_duel_feedback("CONTRA-QUEBRA!", 0.85)
		counter_gb_succeeded.emit(atk, global_position + Vector3(0.0, 1.35, 0.0))
		return true

	# 2) Quebra de Guarda ofensiva (empurrao que abre guarda e pune esquiva!)
	if gb_cooldown > 0.0 or attack_cooldown > 0.0 or stamina < 12.0:
		if attack_cooldown > 0.0 and attack_cooldown <= 0.22:
			queue_combat_input("guard_break")
		return false
	is_blocking = false
	charging_heavy = false
	brace_timer = 0.0
	pending_attack_timer = 0.0
	pending_attack_payload.clear()
	spend_stamina(14.0)
	_face_target(lock_target)
	gb_cooldown = 0.85
	attack_cooldown = 0.44
	apply_lunge(forward_dir, 8.2)
	_play_glb_anim("attack", 0.06, 0.30, true)
	trigger_duel_feedback("QUEBRA!", 0.55)
	guard_break_performed.emit({
		"origin": global_position,
		"forward": forward_dir,
		"target": lock_target,
		"radius": 3.5,
	})
	return true


func set_block_held(held: bool) -> void:
	if not alive or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		is_blocking = false
		return
	if held and charging_heavy:
		charging_heavy = false
		heavy_charge_time = 0.0
	if held and not is_blocking:
		var prof := get_weapon_profile()
		parry_window_timer = float(prof["parry_win"])
		block_flash = 0.24
	is_blocking = held


func begin_heavy_charge() -> void:
	if not alive or guard_break_timer > 0.0 or attack_cooldown > 0.0 or whirlwind_timer > 0.0:
		return
	is_blocking = false
	brace_timer = 0.0
	charging_heavy = true
	heavy_charge_time = 0.0
	heavy_charge_notified = false
	if weapon_style == "greatsword":
		hyper_armor_timer = maxf(hyper_armor_timer, 0.55)


func release_heavy_attack(lock_target: Node3D = null) -> bool:
	if not charging_heavy:
		return try_heavy_attack(0.0, lock_target)
	var ratio := clampf(heavy_charge_time / 0.85, 0.0, 1.0)
	charging_heavy = false
	heavy_charge_time = 0.0
	heavy_charge_notified = false
	return try_heavy_attack(ratio, lock_target)


func is_riposte_ready() -> bool:
	return alive and riposte_window_timer > 0.0


func get_heavy_charge_ratio() -> float:
	if not charging_heavy:
		return 0.0
	return clampf(heavy_charge_time / 0.85, 0.0, 1.0)


func _get_mounted_damage_mult() -> float:
	if not is_mounted:
		return 1.0
	return 1.35 if weapon_style == "halberd" else 1.22


func step_control(delta: float, input_vec: Vector2, cam_yaw: float, lock_target: Node3D = null) -> void:
	if not alive:
		if is_mounted:
			dismount_quietly()
		if uses_glb:
			if not _death_anim_played:
				_death_anim_played = true
				_play_glb_anim("death", 0.12, 99.0, true)
		elif rig_root:
			rig_root.rotation.x = lerpf(rig_root.rotation.x, PI * 0.45, clampf(delta * 6.0, 0.0, 1.0))
		return

	var prof := get_weapon_profile()
	_anim_lock_timer = maxf(0.0, _anim_lock_timer - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	invuln_timer = maxf(0.0, invuln_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	guard_break_timer = maxf(0.0, guard_break_timer - delta)
	parry_window_timer = maxf(0.0, parry_window_timer - delta)
	block_flash = maxf(0.0, block_flash - delta)
	riposte_window_timer = maxf(0.0, riposte_window_timer - delta)
	_stance_switch_cd = maxf(0.0, _stance_switch_cd - delta)
	gb_cooldown = maxf(0.0, gb_cooldown - delta)
	last_duel_feedback_timer = maxf(0.0, last_duel_feedback_timer - delta)
	if last_duel_feedback_timer <= 0.0:
		last_duel_feedback = ""
	if incoming_gb_counter_timer > 0.0:
		incoming_gb_counter_timer = maxf(0.0, incoming_gb_counter_timer - delta)
		if incoming_gb_counter_timer <= 0.0:
			incoming_gb_attacker = null
			# Nao apertou [F] a tempo -> guarda quebrada pelo inimigo!
			guard_break_timer = 0.95
			is_blocking = false
			trigger_duel_feedback("GUARDA ABERTA!", 0.85)
			guard_broken.emit(global_position + Vector3(0.0, 1.4, 0.0))
	if riposte_window_timer <= 0.0 or not is_instance_valid(riposte_target):
		riposte_target = null
	hyper_armor_timer = maxf(0.0, hyper_armor_timer - delta)
	bastion_timer = maxf(0.0, bastion_timer - delta)
	brace_timer = maxf(0.0, brace_timer - delta)
	maneuver_dr_timer = maxf(0.0, maneuver_dr_timer - delta)
	if warcry_aura_timer > 0.0:
		warcry_aura_timer = maxf(0.0, warcry_aura_timer - delta)
		if warcry_aura_timer <= 0.0:
			warcry_dmg_mult = 1.0
			warcry_spd_mult = 1.0
	horse_trample_cd = maxf(0.0, horse_trample_cd - delta)
	hoof_sfx_timer = maxf(0.0, hoof_sfx_timer - delta)
	combo_reset_timer = maxf(0.0, combo_reset_timer - delta)
	if combo_reset_timer <= 0.0:
		combo_step = 0

	for i in range(3):
		skill_cooldowns[i] = maxf(0.0, skill_cooldowns[i] - delta)

	# Regeneracao de Folego (cadenciada para valorizar ritmo, leitura e Parry)
	stamina_regen_delay = maxf(0.0, stamina_regen_delay - delta)
	if stamina_regen_delay <= 0.0 and not charging_heavy and guard_break_timer <= 0.0:
		var base_reg := 18.5 if difficulty_mode == "veterano" else 22.0
		var regen := 5.5 if is_blocking else base_reg
		stamina = minf(max_stamina, stamina + regen * delta)

	# Dispara o impacto do golpe apos o curto windup marcial (peso real na lamina!)
	if pending_attack_timer > 0.0:
		pending_attack_timer -= delta
		if pending_attack_timer <= 0.0 and not pending_attack_payload.is_empty():
			var payload := pending_attack_payload.duplicate(true)
			pending_attack_payload.clear()
			payload["origin"] = global_position
			payload["forward"] = forward_dir
			attack_performed.emit(payload)

	# Carregamento do Ataque Forte
	if charging_heavy:
		heavy_charge_time += delta
		if weapon_style == "greatsword":
			hyper_armor_timer = maxf(hyper_armor_timer, 0.30)
		if heavy_charge_time >= 0.85 and not heavy_charge_notified:
			heavy_charge_notified = true
			charge_full_reached.emit()
		if heavy_charge_time >= 1.75:
			release_heavy_attack(lock_target)

	# Skill 3 da Alabarda: Turbilhao da Vanguarda (3 pulsos giratorios avancando)
	if whirlwind_timer > 0.0:
		whirlwind_timer -= delta
		whirlwind_pulse_cd -= delta
		global_position = VauTerrain.clamp_to_map(global_position + forward_dir * 9.5 * delta)
		if rig_root:
			rig_root.rotation.y += delta * 20.0
		if whirlwind_pulse_cd <= 0.0:
			whirlwind_pulse_cd = 0.28
			var sk3: Dictionary = prof["skills"][2]
			var mastery_bonus := 1.0 + float(get_mastery_level() - 1) * 0.10
			var total_dmg := float(sk3["dmg"]) * mastery_bonus * melee_damage_mult * warcry_dmg_mult * _get_mounted_damage_mult()
			skill_performed.emit({
				"slot": 2,
				"id": "halberd_whirl_pulse",
				"weapon_style": weapon_style,
				"origin": global_position,
				"forward": forward_dir,
				"radius": float(sk3["rad"]),
				"damage": total_dmg,
				"posture": float(sk3["posture"]),
			})
		if whirlwind_timer <= 0.0 and rig_root:
			rig_root.rotation.y = 0.0
	elif rig_root:
		rig_root.rotation.y = lerp_angle(rig_root.rotation.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	swing_anim = maxf(0.0, swing_anim - delta * 5.2)
	heavy_anim = maxf(0.0, heavy_anim - delta * 3.4)
	thrust_anim = maxf(0.0, thrust_anim - delta * 4.5)
	skill_anim = maxf(0.0, skill_anim - delta * 3.1)
	hit_flash = maxf(0.0, hit_flash - delta)
	if _hit_overlay_timer > 0.0:
		_hit_overlay_timer -= delta
		if _hit_overlay_timer <= 0.0:
			_apply_overlay_recursive(rig_root, null)
		elif _hit_overlay_mat != null:
			_hit_overlay_mat.albedo_color.a = clampf(_hit_overlay_timer / 0.14, 0.0, 1.0) * 0.55

	# Processa Fila de Comandos (Input Buffer) assim que a janela abre!
	if _input_buffer_timer > 0.0:
		_input_buffer_timer = maxf(0.0, _input_buffer_timer - delta)
		if _input_buffer_timer <= 0.0:
			_input_buffer_action = ""
		elif attack_cooldown <= 0.0 and dash_timer <= 0.05 and guard_break_timer <= 0.0 and whirlwind_timer <= 0.0:
			var act := _input_buffer_action
			var h_ratio := _buffered_heavy_ratio
			_input_buffer_action = ""
			_input_buffer_timer = 0.0
			if act == "light":
				try_light_attack(lock_target)
			elif act == "heavy":
				try_heavy_attack(h_ratio, lock_target)
			elif act == "guard_break":
				try_guard_break(lock_target)

	# Efeitos visuais de corte em meia-lua afiada / estocada
	var fx_y_off := 0.85 if is_mounted else 0.0
	if slash_timer > 0.0:
		var max_dur := 0.28 if slash_kind in ["heavy", "spin"] else 0.21
		slash_timer = maxf(0.0, slash_timer - delta)
		var prog := clampf(1.0 - (slash_timer / max_dur), 0.0, 1.0)
		if slash_kind == "thrust":
			if thrust_fx:
				thrust_fx.visible = true
				thrust_fx.position = Vector3(0.0, 1.28 + fx_y_off, -1.5 - prog * 1.4)
				var ts := 0.85 + sin(prog * PI) * 0.45
				thrust_fx.scale = Vector3(1.1 - prog * 0.45, ts, 1.1 - prog * 0.45)
				if thrust_mat:
					thrust_mat.albedo_color.a = (1.0 - prog) * 0.88
			if slash_arc:
				slash_arc.visible = false
		else:
			if thrust_fx:
				thrust_fx.visible = false
			if slash_arc:
				slash_arc.visible = true
				slash_arc.position = Vector3(0.0, 1.32 + fx_y_off, -0.35)
				var eased := 1.0 - pow(1.0 - prog, 2.4)
				slash_arc.rotation.y = _slash_start_yaw + _slash_dir_sign * _slash_sweep_total * eased
				var base_r := 1.32 if slash_kind in ["heavy", "spin"] else 1.04
				if weapon_style == "halberd":
					base_r *= 1.22
				elif weapon_style == "greatsword":
					base_r *= 1.15
				var s_scale := base_r * (0.86 + eased * 0.28)
				slash_arc.scale = Vector3(s_scale, 1.0, s_scale)
				if slash_mat:
					slash_mat.albedo_color.a = sin(minf(1.0, prog * 1.25) * PI) * (0.94 if slash_kind == "heavy" else 0.82)
	else:
		if slash_arc:
			slash_arc.visible = false
		if thrust_fx:
			thrust_fx.visible = false

	# Anel de Parry / Bloqueio
	if parry_ring:
		parry_ring.visible = parry_window_timer > 0.0 or block_flash > 0.0 or riposte_window_timer > 0.0
		if parry_ring.visible:
			if riposte_window_timer > 0.0:
				parry_ring_mat.albedo_color = Color(1.0, 0.96, 0.42, 0.72)
				parry_ring_mat.emission = Color(1.0, 0.92, 0.30)
				var pulse := 1.15 + sin(Time.get_ticks_msec() * 0.025) * 0.14
				parry_ring.scale = Vector3(pulse, 1.0, pulse)
			else:
				parry_ring_mat.albedo_color = Color(1.0, 0.88, 0.30, 0.62)
				parry_ring_mat.emission = Color(1.0, 0.85, 0.25)
				var sc := 1.0 + (0.34 - parry_window_timer) * 0.55
				parry_ring.scale = Vector3(sc, 1.0, sc)

	# Aura de Carga / Hiper-Armadura / Bastilha / Lanca Fincada / Grito da Virada / Manobra
	if aura_ring:
		var show_aura := charging_heavy or bastion_timer > 0.0 or brace_timer > 0.0 or hyper_armor_timer > 0.0 or warcry_aura_timer > 0.0 or maneuver_dr_timer > 0.0
		aura_ring.visible = show_aura
		if show_aura:
			if warcry_aura_timer > 0.0:
				aura_mat.albedo_color = Color(1.0, 0.44, 0.14, 0.62)
				aura_mat.emission = Color(1.0, 0.56, 0.12)
				var wp := 1.24 + sin(Time.get_ticks_msec() * 0.018) * 0.12
				aura_ring.scale = Vector3(wp, 1.0, wp)
			elif brace_timer > 0.0:
				aura_mat.albedo_color = Color(0.32, 0.94, 0.58, 0.52)
				aura_mat.emission = Color(0.34, 0.98, 0.62)
				aura_ring.scale = Vector3(1.18, 1.0, 1.18)
			elif bastion_timer > 0.0:
				aura_mat.albedo_color = Color(0.35, 0.78, 1.0, 0.48)
				aura_mat.emission = Color(0.42, 0.86, 1.0)
				var bp := 1.12 + sin(Time.get_ticks_msec() * 0.014) * 0.08
				aura_ring.scale = Vector3(bp, 1.0, bp)
			elif maneuver_dr_timer > 0.0 and not charging_heavy:
				aura_mat.albedo_color = Color(0.38, 0.90, 0.98, 0.44)
				aura_mat.emission = Color(0.42, 0.92, 1.0)
				aura_ring.scale = Vector3(1.08, 1.0, 1.08)
			else:
				var cr := get_heavy_charge_ratio()
				aura_mat.albedo_color = Color(1.0, 0.52 + cr * 0.38, 0.12, 0.42 + cr * 0.35)
				aura_mat.emission = Color(1.0, 0.56 + cr * 0.38, 0.14)
				aura_ring.scale = Vector3(0.85 + cr * 0.55, 1.0, 0.85 + cr * 0.55)

	# Se esta com guarda quebrada, fica atordoado brevemente
	if guard_break_timer > 0.0:
		if uses_glb:
			if _anim_lock_timer <= 0.0:
				_play_glb_anim("hit", 0.10)
		elif body_pivot:
			body_pivot.rotation.x = lerpf(body_pivot.rotation.x, -0.38, clampf(delta * 10.0, 0.0, 1.0))
		return
	elif not uses_glb and body_pivot:
		body_pivot.rotation.x = lerpf(body_pivot.rotation.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))

	var cam_basis := Basis(Vector3.UP, cam_yaw)
	var cam_fwd := -cam_basis.z
	cam_fwd.y = 0.0
	cam_fwd = cam_fwd.normalized() if cam_fwd.length() > 0.01 else Vector3(0.0, 0.0, -1.0)

	var move_dir := Vector3.ZERO
	if input_vec.length() > 0.05:
		move_dir = cam_basis.x * input_vec.x + cam_basis.z * input_vec.y
		move_dir.y = 0.0
		if move_dir.length() > 0.01:
			move_dir = move_dir.normalized()

	in_mud = VauTerrain.is_in_mud(global_position.x, global_position.z)
	in_woods = VauTerrain.is_in_woods(global_position.x, global_position.z)
	var raw_terrain_mult := VauTerrain.get_speed_multiplier(global_position.x, global_position.z)
	var eff_terrain_mult := 1.0 - (1.0 - raw_terrain_mult) * terrain_slow_mult

	var has_lock: bool = is_instance_valid(lock_target) and bool(lock_target.get("alive"))
	lock_duel_active = has_lock and (not is_mounted)
	var is_moving := move_dir.length() > 0.05 and whirlwind_timer <= 0.0
	var strafe_facing := has_lock or is_blocking or charging_heavy or brace_timer > 0.0

	# Orientacao fluida:
	# - Com mira travada [Q] ou bloqueio/carga: corpo fica de frente para o inimigo/camera (strafe + backpedal tatico).
	# - Livre fora do duelo: gira naturalmente na direcao do movimento WASD (como For Honor / Ghost of Tsushima / Souls)!
	if whirlwind_timer <= 0.0:
		if has_lock:
			var to_t := lock_target.global_position - global_position
			to_t.y = 0.0
			if to_t.length() > 0.15:
				forward_dir = to_t.normalized()
				var lock_yaw := atan2(-forward_dir.x, -forward_dir.z)
				rotation.y = lerp_angle(rotation.y, lock_yaw, clampf(delta * 16.0, 0.0, 1.0))
		elif is_blocking or charging_heavy or brace_timer > 0.0:
			forward_dir = cam_fwd
			rotation.y = lerp_angle(rotation.y, cam_yaw, clampf(delta * 15.0, 0.0, 1.0))
		elif is_moving and pending_attack_timer <= 0.0 and attack_cooldown <= 0.14:
			var desired_yaw := atan2(-move_dir.x, -move_dir.z)
			rotation.y = lerp_angle(rotation.y, desired_yaw, clampf(delta * 13.5, 0.0, 1.0))
			forward_dir = Vector3(-sin(rotation.y), 0.0, -cos(rotation.y)).normalized()

	var right_dir := Vector3(-forward_dir.z, 0.0, forward_dir.x)
	var move_fwd_dot := move_dir.dot(forward_dir) if is_moving else 0.0
	var move_side_dot := move_dir.dot(right_dir) if is_moving else 0.0

	var spd := move_speed * float(prof["speed_mult"]) * move_speed_mult * warcry_spd_mult
	if is_mounted:
		if in_mud:
			spd *= lerpf(1.0, 0.54, terrain_slow_mult)
		else:
			spd *= 1.56 * eff_terrain_mult
	else:
		spd *= eff_terrain_mult

	if is_moving and strafe_facing:
		if move_fwd_dot < -0.35:
			spd *= 0.68 if is_mounted else 0.84
		elif absf(move_side_dot) > absf(move_fwd_dot) + 0.15:
			spd *= 0.88 if is_mounted else 0.94

	if active_formation == "wedge":
		spd *= 1.10
	elif active_formation == "shieldwall":
		spd *= 0.92
	elif active_formation == "pincer":
		spd *= 1.06
	if is_blocking or charging_heavy:
		spd *= 0.50
	if pending_attack_timer > 0.0:
		spd *= 0.42
	if brace_timer > 0.0:
		spd *= 0.25
	if wounded_level > 0:
		spd *= maxf(0.86, 1.0 - float(wounded_level) * 0.05)

	# Passada suave de ataque/habilidade (sem teleporte seco em 1 quadro!)
	if lunge_vel.length() > 0.08:
		global_position += lunge_vel * delta
		lunge_vel = lunge_vel.lerp(Vector3.ZERO, clampf(delta * 11.5, 0.0, 1.0))
	else:
		lunge_vel = Vector3.ZERO

	# Aceleracao e desaceleracao organicas
	if dash_timer > 0.0:
		dash_timer -= delta
		var dash_mult := 2.05 if not in_mud else 1.48
		move_velocity = dash_dir * (move_speed * dash_mult)
		global_position += move_velocity * delta
	else:
		var target_vel := move_dir * spd if is_moving else Vector3.ZERO
		var accel_k := 26.0 if is_moving else 20.0
		move_velocity = move_velocity.lerp(target_vel, clampf(delta * accel_k, 0.0, 1.0))
		if move_velocity.length() > 0.05:
			global_position += move_velocity * delta
			walk_phase += delta * move_velocity.length() * 1.35
			if not uses_glb and rig_root:
				rig_root.position.y = (1.05 if is_mounted else 0.0) + absf(sin(walk_phase)) * (0.08 if is_mounted else 0.16)
		else:
			move_velocity = Vector3.ZERO
			if not uses_glb and rig_root:
				rig_root.position.y = lerpf(rig_root.position.y, 1.05 if is_mounted else 0.0, clampf(delta * 10.0, 0.0, 1.0))

	# Comportamento do Cavalo de Guerra: balanco de galope + Atropelo de infantaria (apenas avancando!)
	if is_mounted and horse_node and is_instance_valid(horse_node):
		if is_moving and dash_timer <= 0.0:
			var gallop_s := sin(walk_phase * 1.05)
			horse_node.rotation.x = lerpf(horse_node.rotation.x, gallop_s * 0.09, clampf(delta * 12.0, 0.0, 1.0))
			horse_node.position.y = absf(gallop_s) * 0.11
			if rig_root:
				rig_root.position.y = 1.05 + absf(gallop_s) * 0.11
			if move_fwd_dot > 0.25 and input_vec.length() > 0.3 and not is_blocking and horse_trample_cd <= 0.0:
				horse_trample_cd = 0.42
				horse_trample_hit.emit(global_position, forward_dir, 24.0 * charge_damage_mult * warcry_dmg_mult)
		else:
			horse_node.rotation.x = lerpf(horse_node.rotation.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			horse_node.position.y = lerpf(horse_node.position.y, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			if uses_glb and rig_root:
				rig_root.position.y = 1.05
	elif uses_glb and rig_root:
		rig_root.position.y = 1.05 if is_mounted else 0.0

	global_position = VauTerrain.clamp_to_map(global_position)

	# Driver de Animacoes GLB (KayKit) com movimento natural, recuo tatico em duelo e inclinacao de postura!
	if uses_glb:
		if rig_root and whirlwind_timer <= 0.0:
			var target_stance_yaw := 0.0
			var target_stance_roll := 0.0
			var target_pitch := 0.0
			if lock_duel_active and _anim_lock_timer <= 0.05:
				if stance_dir == "left":
					target_stance_yaw = 0.24
					target_stance_roll = 0.08
				elif stance_dir == "right":
					target_stance_yaw = -0.24
					target_stance_roll = -0.08
			elif is_moving and not strafe_facing:
				# Leve inclinacao natural ao correr e curvar
				target_pitch = -0.06
				target_stance_roll = clampf(-move_side_dot * 0.10, -0.10, 0.10)
			rig_root.rotation.y = lerp_angle(rig_root.rotation.y, target_stance_yaw, clampf(delta * 14.0, 0.0, 1.0))
			rig_root.rotation.z = lerpf(rig_root.rotation.z, target_stance_roll, clampf(delta * 12.0, 0.0, 1.0))
			rig_root.rotation.x = lerpf(rig_root.rotation.x, target_pitch, clampf(delta * 12.0, 0.0, 1.0))
		if _anim_lock_timer <= 0.0:
			var desired_anim := "idle"
			if is_moving:
				if strafe_facing and move_fwd_dot < -0.35:
					desired_anim = "walk_back"
				elif is_blocking or charging_heavy or brace_timer > 0.0:
					desired_anim = "walk"
				elif strafe_facing and absf(move_side_dot) > absf(move_fwd_dot) + 0.15:
					desired_anim = "strafe_right" if move_side_dot > 0.0 else "strafe_left"
				else:
					desired_anim = "run"
			elif is_blocking or lock_duel_active:
				desired_anim = "block"
			_play_glb_anim(desired_anim, 0.14)
		return

	# Fallback procedural (quando uses_glb == false)
	if weapon_pivot:
		if brace_timer > 0.0:
			weapon_pivot.rotation.x = lerpf(weapon_pivot.rotation.x, -0.95, clampf(delta * 14.0, 0.0, 1.0))
			weapon_pivot.rotation.y = lerpf(weapon_pivot.rotation.y, -0.15, clampf(delta * 14.0, 0.0, 1.0))
		elif charging_heavy:
			var cr := get_heavy_charge_ratio()
			weapon_pivot.rotation.x = lerpf(weapon_pivot.rotation.x, -1.75 - cr * 0.45, clampf(delta * 10.0, 0.0, 1.0))
			weapon_pivot.rotation.y = lerpf(weapon_pivot.rotation.y, 0.72 + cr * 0.35, clampf(delta * 10.0, 0.0, 1.0))
		elif thrust_anim > 0.05:
			weapon_pivot.rotation.x = -1.25
			weapon_pivot.rotation.y = 0.0
			weapon_pivot.position.z = lerpf(weapon_pivot.position.z, -0.15 - sin(thrust_anim * PI) * 0.85, 0.65)
		elif heavy_anim > 0.05:
			weapon_pivot.position.z = lerpf(weapon_pivot.position.z, -0.15, clampf(delta * 12.0, 0.0, 1.0))
			weapon_pivot.rotation.x = -sin(heavy_anim * PI) * 2.55
			weapon_pivot.rotation.y = sin(heavy_anim * PI) * 1.45
		elif skill_anim > 0.05:
			weapon_pivot.position.z = lerpf(weapon_pivot.position.z, -0.15, clampf(delta * 12.0, 0.0, 1.0))
			weapon_pivot.rotation.x = -sin(skill_anim * PI) * 2.4
			weapon_pivot.rotation.y = sin(skill_anim * TAU) * 1.9
		elif is_blocking:
			weapon_pivot.position.z = lerpf(weapon_pivot.position.z, -0.15, clampf(delta * 12.0, 0.0, 1.0))
			weapon_pivot.rotation.x = lerpf(weapon_pivot.rotation.x, -0.65, clampf(delta * 14.0, 0.0, 1.0))
			weapon_pivot.rotation.y = lerpf(weapon_pivot.rotation.y, -0.85, clampf(delta * 14.0, 0.0, 1.0))
		else:
			weapon_pivot.position.z = lerpf(weapon_pivot.position.z, -0.15, clampf(delta * 12.0, 0.0, 1.0))
			weapon_pivot.rotation.x = -sin(swing_anim * PI) * 1.95
			weapon_pivot.rotation.y = sin(swing_anim * PI) * (1.25 if combo_step % 2 == 1 else -1.25)

	if shield_pivot:
		var target_sp := Vector3(-0.14, 1.15, -0.58) if is_blocking else Vector3(-0.46, 0.96, -0.25)
		var target_sr := Vector3(0.0, 1.25, 0.0) if is_blocking else Vector3.ZERO
		shield_pivot.position = shield_pivot.position.lerp(target_sp, clampf(delta * 14.0, 0.0, 1.0))
		shield_pivot.rotation = shield_pivot.rotation.lerp(target_sr, clampf(delta * 14.0, 0.0, 1.0))

	if body_pivot:
		var sy := 1.0 + sin(hit_flash * 26.0) * 0.12 if hit_flash > 0.0 else 1.0
		body_pivot.scale = body_pivot.scale.lerp(Vector3(1.0, sy, 1.0), clampf(delta * 12.0, 0.0, 1.0))


func _face_target(target: Node3D) -> void:
	if target and is_instance_valid(target):
		var d := target.global_position - global_position
		d.y = 0.0
		if d.length() > 0.15:
			forward_dir = d.normalized()
			rotation.y = atan2(-forward_dir.x, -forward_dir.z)


func try_light_attack(lock_target: Node3D = null) -> bool:
	if not alive or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		return false
	if attack_cooldown > 0.0:
		if attack_cooldown <= 0.24:
			queue_combat_input("light")
		return false
	is_blocking = false
	brace_timer = 0.0
	charging_heavy = false

	# CONTRA-ATAQUE LETAL (Riposte) automatico logo apos Parry Perfeito!
	if riposte_window_timer > 0.0:
		return _execute_riposte(lock_target)

	var prof := get_weapon_profile()
	spend_stamina(float(prof.get("light_stam", 8.5)))
	_face_target(lock_target)
	combo_step = (combo_step % 3) + 1
	combo_reset_timer = 1.65
	var cds: Array = prof["cd"]
	var dmgs: Array = prof["dmg"]
	attack_cooldown = float(cds[combo_step - 1])
	swing_anim = 1.0
	slash_kind = "light"
	slash_timer = 0.21
	if slash_mat:
		slash_mat.albedo_color = Color(0.96, 0.94, 0.84, 0.84) if combo_step < 3 else Color(1.0, 0.84, 0.42, 0.90)
	if slash_arc:
		if lock_duel_active:
			slash_arc.rotation_degrees.z = 82.0 if stance_dir == "top" else (24.0 if stance_dir == "left" else -24.0)
			_slash_dir_sign = -1.0 if stance_dir == "right" else 1.0
		else:
			slash_arc.rotation_degrees.z = 16.0 if combo_step % 2 == 1 else -16.0
			_slash_dir_sign = 1.0 if combo_step % 2 == 1 else -1.0
		_slash_start_yaw = -_slash_dir_sign * 1.15
		_slash_sweep_total = 2.35

	var combo_anim := "attack" if combo_step == 1 else ("attack_2" if combo_step == 2 else "attack_3")
	_play_glb_anim(combo_anim, 0.07, attack_cooldown * 0.92, true)

	var mastery_bonus := 1.0 + float(get_mastery_level() - 1) * 0.08
	var wounded_mult := maxf(0.76, 1.0 - float(wounded_level) * 0.10)
	var form_mult := 1.12 if active_formation == "wedge" else 1.0
	var dmg := float(dmgs[combo_step - 1]) * mastery_bonus * wounded_mult * form_mult * melee_damage_mult * warcry_dmg_mult * _get_mounted_damage_mult()
	var rad := float(prof["radius"]) * (1.14 if combo_step == 3 else 1.0) * (1.12 if is_mounted else 1.0)
	var arc_dot := float(prof["arc_dot"])
	var posture_dmg := 20.0 if combo_step < 3 else 34.0
	apply_lunge(forward_dir, 5.2 if combo_step < 3 else 7.2)

	pending_attack_timer = float(prof.get("windup", 0.09))
	pending_attack_payload = {
		"kind": "light",
		"combo_step": combo_step,
		"origin": global_position,
		"forward": forward_dir,
		"radius": rad,
		"arc_dot": arc_dot,
		"damage": dmg,
		"posture": posture_dmg,
		"break_guard": (weapon_style == "greatsword" and combo_step == 3),
		"knockback_mult": 1.05 if combo_step < 3 else 1.48,
		"weapon_style": weapon_style,
		"charge_ratio": 0.0,
		"is_mixed_finisher": false,
		"attack_dir": stance_dir,
		"duel_mode": lock_duel_active,
	}
	return true


func try_heavy_attack(charge_ratio := 0.0, lock_target: Node3D = null) -> bool:
	if not alive or guard_break_timer > 0.0 or whirlwind_timer > 0.0:
		return false
	if attack_cooldown > 0.0:
		if attack_cooldown <= 0.24:
			queue_combat_input("heavy", charge_ratio)
		return false
	is_blocking = false
	brace_timer = 0.0

	if riposte_window_timer > 0.0:
		return _execute_riposte(lock_target)

	var stam_cost := lerpf(18.0, 26.0, charge_ratio)
	if stamina < 10.0:
		return false
	spend_stamina(stam_cost)
	_face_target(lock_target)

	var prof := get_weapon_profile()
	var is_mixed := combo_step >= 1 # Emendou Leve -> Forte!
	var prev_combo := combo_step
	combo_step = 0
	combo_reset_timer = 0.0
	attack_cooldown = float(prof["heavy_cd"])
	heavy_anim = 1.0
	_play_glb_anim("heavy", 0.07, attack_cooldown * 0.94, true)

	# Montante sempre ganha Hiper-Armadura em golpes fortes; outras armas em carga alta
	if weapon_style == "greatsword" or charge_ratio >= 0.50:
		hyper_armor_timer = maxf(hyper_armor_timer, 0.55)

	slash_kind = "heavy"
	slash_timer = 0.28
	if slash_mat:
		slash_mat.albedo_color = Color(1.0, 0.62, 0.18, 0.94)
	if slash_arc:
		if lock_duel_active:
			slash_arc.rotation_degrees.z = 84.0 if stance_dir == "top" else (26.0 if stance_dir == "left" else -26.0)
			_slash_dir_sign = -1.0 if stance_dir == "right" else 1.0
		else:
			slash_arc.rotation_degrees.z = 78.0 if weapon_style == "greatsword" else 12.0
			_slash_dir_sign = 1.0
		_slash_start_yaw = -_slash_dir_sign * 1.45
		_slash_sweep_total = 2.95

	var mastery_bonus := 1.0 + float(get_mastery_level() - 1) * 0.09
	var wounded_mult := maxf(0.76, 1.0 - float(wounded_level) * 0.10)
	var charge_mult := 1.0 + charge_ratio * 0.65
	var mixed_mult := 1.22 if is_mixed else 1.0
	var top_overhead_mult := 1.12 if (lock_duel_active and stance_dir == "top") else 1.0
	var form_mult := (1.12 * charge_damage_mult) if active_formation == "wedge" else (1.0 + (charge_damage_mult - 1.0) * 0.5)
	var dmg := float(prof["heavy_dmg"]) * mastery_bonus * wounded_mult * charge_mult * mixed_mult * top_overhead_mult * form_mult * melee_damage_mult * warcry_dmg_mult * _get_mounted_damage_mult()
	var rad := float(prof["heavy_radius"]) * (1.12 if charge_ratio > 0.5 else 1.0) * (1.12 if is_mounted else 1.0)
	var posture_dmg := lerpf(54.0, 86.0, charge_ratio) * (1.15 if is_mixed else 1.0)
	apply_lunge(forward_dir, 8.8 + charge_ratio * 4.2)

	pending_attack_timer = float(prof.get("heavy_windup", 0.14))
	pending_attack_payload = {
		"kind": "heavy",
		"combo_step": prev_combo,
		"origin": global_position,
		"forward": forward_dir,
		"radius": rad,
		"arc_dot": -0.05 if weapon_style == "halberd" else 0.02,
		"damage": dmg,
		"posture": posture_dmg,
		"break_guard": true,
		"knockback_mult": 1.85 + charge_ratio * 0.80,
		"weapon_style": weapon_style,
		"charge_ratio": charge_ratio,
		"is_mixed_finisher": is_mixed,
		"attack_dir": stance_dir,
		"duel_mode": lock_duel_active,
	}
	return true


func _execute_riposte(lock_target: Node3D) -> bool:
	var target := riposte_target if (riposte_target and is_instance_valid(riposte_target)) else lock_target
	riposte_window_timer = 0.0
	riposte_target = null
	_face_target(target)

	var prof := get_weapon_profile()
	attack_cooldown = 0.36
	thrust_anim = 1.0
	slash_kind = "thrust"
	slash_timer = 0.24
	invuln_timer = maxf(invuln_timer, 0.38)
	_play_glb_anim("thrust", 0.05, 0.38, true)
	if thrust_mat:
		thrust_mat.albedo_color = Color(1.0, 0.96, 0.50, 0.94)

	# Avanco fluido ate o alvo aparado (sem teleporte seco)
	if target and is_instance_valid(target):
		var to_t := target.global_position - global_position
		to_t.y = 0.0
		if to_t.length() > 1.7:
			apply_lunge(to_t.normalized(), minf(16.0, (to_t.length() - 1.3) * 8.5))
	else:
		apply_lunge(forward_dir, 11.5)

	var mastery_bonus := 1.0 + float(get_mastery_level() - 1) * 0.10
	var dmg := float(prof["heavy_dmg"]) * 2.05 * mastery_bonus * melee_damage_mult * warcry_dmg_mult * _get_mounted_damage_mult()
	attack_performed.emit({
		"kind": "riposte",
		"combo_step": 0,
		"origin": global_position,
		"forward": forward_dir,
		"radius": float(prof["heavy_radius"]) + 1.1,
		"arc_dot": 0.20,
		"damage": dmg,
		"posture": 92.0,
		"break_guard": true,
		"knockback_mult": 1.75,
		"weapon_style": weapon_style,
		"charge_ratio": 1.0,
		"is_mixed_finisher": false,
		"riposte_target": target,
	})
	return true


func can_use_skill(slot: int = 0) -> bool:
	if not alive or guard_break_timer > 0.0 or slot < 0 or slot > 2:
		return false
	var skills: Array = get_weapon_profile()["skills"]
	var sk: Dictionary = skills[slot]
	return impetus >= float(sk["cost"]) and skill_cooldowns[slot] <= 0.0


func try_skill(slot: int = 0, lock_target: Node3D = null) -> bool:
	if not can_use_skill(slot):
		return false
	var prof := get_weapon_profile()
	var sk: Dictionary = prof["skills"][slot]
	var sk_id: String = str(sk["id"])

	impetus = maxf(0.0, impetus - float(sk["cost"]))
	skill_cooldowns[slot] = float(sk["cd"])
	attack_cooldown = 0.42
	is_blocking = false
	charging_heavy = false
	_face_target(lock_target)

	var mastery_bonus := 1.0 + float(get_mastery_level() - 1) * 0.10
	var dmg := float(sk["dmg"]) * mastery_bonus * melee_damage_mult * warcry_dmg_mult * _get_mounted_damage_mult()
	var rad := float(sk["rad"])
	var posture := float(sk["posture"])

	if weapon_style == "greatsword":
		hyper_armor_timer = maxf(hyper_armor_timer, 0.72)

	match sk_id:
		"sword_bastion":
			bastion_timer = 8.0
			skill_anim = 1.0
			slash_kind = "spin"
			slash_timer = 0.26
			_slash_dir_sign = 1.0
			_slash_start_yaw = -2.2
			_slash_sweep_total = 4.6
			_play_glb_anim("cheer", 0.08, 0.45, true)
		"sword_thrust":
			thrust_anim = 1.0
			slash_kind = "thrust"
			slash_timer = 0.26
			_play_glb_anim("thrust", 0.06, 0.42, true)
			apply_lunge(forward_dir, 18.5)
			if riposte_window_timer > 0.0:
				dmg *= 1.65
				riposte_window_timer = 0.0
		"halberd_brace":
			brace_timer = 2.0
			attack_cooldown = 0.25
			skill_anim = 0.8
			slash_kind = "thrust"
			slash_timer = 0.24
			_play_glb_anim("block", 0.08, 0.35, true)
		"halberd_whirl":
			whirlwind_timer = 0.92
			whirlwind_pulse_cd = 0.04
			invuln_timer = maxf(invuln_timer, 0.35)
			skill_anim = 1.0
			slash_kind = "spin"
			slash_timer = 0.36
			_slash_dir_sign = 1.0
			_slash_start_yaw = -2.5
			_slash_sweep_total = 6.2
			_play_glb_anim("spin", 0.08, 0.88, true)
		"great_storm":
			heavy_anim = 1.0
			slash_kind = "heavy"
			slash_timer = 0.30
			_slash_dir_sign = 1.0
			_slash_start_yaw = -1.8
			_slash_sweep_total = 3.8
			_play_glb_anim("spin", 0.08, 0.48, true)
			if slash_arc:
				slash_arc.rotation_degrees.z = 8.0
			apply_lunge(forward_dir, 12.5)
		"great_weight":
			heavy_anim = 1.0
			slash_kind = "spin"
			slash_timer = 0.32
			_slash_dir_sign = 1.0
			_slash_start_yaw = -2.0
			_slash_sweep_total = 4.2
			_play_glb_anim("heavy", 0.08, 0.50, true)
			apply_lunge(forward_dir, 13.5)
		_:
			skill_anim = 1.0
			slash_kind = "spin" if sk_id == "halberd_sweep" else "heavy"
			slash_timer = 0.28
			_slash_dir_sign = 1.0
			_slash_start_yaw = -1.7
			_slash_sweep_total = 3.8 if sk_id == "halberd_sweep" else 2.8
			_play_glb_anim("spin" if sk_id == "halberd_sweep" else "heavy", 0.08, 0.44, true)
			apply_lunge(forward_dir, 11.0)

	skill_performed.emit({
		"slot": slot,
		"id": sk_id,
		"name": str(sk["name"]),
		"weapon_style": weapon_style,
		"origin": global_position,
		"forward": forward_dir,
		"radius": rad,
		"damage": dmg,
		"posture": posture,
	})
	return true


func try_dash(input_vec: Vector2, cam_yaw: float, lock_target: Node3D = null) -> bool:
	if not alive or guard_break_timer > 0.0 or dash_cooldown > 0.0 or stamina < 12.0:
		return false
	is_blocking = false
	charging_heavy = false
	brace_timer = 0.0
	attack_cooldown = minf(attack_cooldown, 0.10) # Cancelamento agil de ataque por esquiva!
	_input_buffer_action = ""
	_input_buffer_timer = 0.0
	spend_stamina(16.0)

	var cam_basis := Basis(Vector3.UP, cam_yaw)
	var dir := forward_dir
	if input_vec.length() > 0.05:
		dir = cam_basis.x * input_vec.x + cam_basis.z * input_vec.y
		dir.y = 0.0
		if dir.length() > 0.05:
			dir = dir.normalized()

	if is_instance_valid(lock_target):
		_face_target(lock_target)
	else:
		forward_dir = dir
		rotation.y = atan2(-forward_dir.x, -forward_dir.z)

	var right_dir := Vector3(-forward_dir.z, 0.0, forward_dir.x)
	var d_fwd := dir.dot(forward_dir)
	var d_side := dir.dot(right_dir)
	var dodge_anim := "dodge"
	if is_instance_valid(lock_target):
		if d_fwd < -0.35:
			dodge_anim = "dodge_back"
		elif absf(d_side) > absf(d_fwd) + 0.15:
			dodge_anim = "dodge_right" if d_side > 0.0 else "dodge_left"

	pending_attack_timer = 0.0
	pending_attack_payload.clear()
	lunge_vel = Vector3.ZERO
	dash_dir = dir
	dash_timer = 0.24
	invuln_timer = 0.42
	dash_cooldown = 0.62
	_play_glb_anim(dodge_anim, 0.05, 0.26, true)
	return true


func take_damage(amount: float, from_pos: Vector3, attacker: Node3D = null, unblockable := false, is_arrow := false, is_shield_bash := false, incoming_dir := "", is_guard_break := false) -> String:
	if not alive or invuln_timer > 0.0:
		return "dodged"

	# Verifica se o inimigo acertou pelas costas (flanco)! Ignora bloqueio frontal e da +35% dano!
	var from_behind := false
	if not is_arrow:
		var to_atk := from_pos - global_position
		to_atk.y = 0.0
		if to_atk.length() > 0.15 and forward_dir.dot(to_atk.normalized()) < -0.35:
			from_behind = true

	# Quebra de Guarda inimiga (For Honor): abre janela de 0.42s para apertar [F] e fazer Contra-Quebra!
	if is_guard_break and not is_arrow and not from_behind:
		if pending_attack_timer > 0.0:
			# Ataque vence Quebra de Guarda!
			return "gb_interrupted"
		incoming_gb_counter_timer = 0.44
		incoming_gb_attacker = attacker
		trigger_duel_feedback("[F] CONTRA-QUEBRA!", 0.48)
		return "gb_window"

	# Skill 2 Alabarda: Lanca Fincada trava investidas e contra-ataca na hora!
	if brace_timer > 0.0 and not is_arrow and not from_behind and attacker != null and is_instance_valid(attacker):
		brace_timer = 0.0
		add_impetus(24.0)
		add_stamina(30.0)
		add_mastery(28.0)
		_play_glb_anim("thrust", 0.06, 0.42, true)
		var sk2: Dictionary = get_weapon_profile()["skills"][1]
		var mastery_bonus := 1.0 + float(get_mastery_level() - 1) * 0.10
		var counter_dmg := float(sk2["dmg"]) * mastery_bonus * melee_damage_mult * warcry_dmg_mult
		brace_counter_triggered.emit(attacker, global_position + Vector3(0.0, 1.3, 0.0), counter_dmg)
		return "braced"

	# Verifica se estamos em Duelo Direcional (For Honor) e se a guarda bate com a direcao do golpe!
	var is_duel_dir_hit := lock_duel_active and (not is_arrow) and (not from_behind) and (incoming_dir in ["left", "top", "right"])
	var dir_matched := (not is_duel_dir_hit) or (stance_dir == incoming_dir)

	# Aparar perfeito (Parry) — em modo duelo exige guarda alinhada (e funciona tambem contra laranja/vermelho!)
	var parry_ok := (parry_window_timer > 0.0) and (not from_behind) and dir_matched and ((not unblockable) or is_duel_dir_hit)
	if parry_ok:
		parry_window_timer = 0.0
		block_flash = 0.34
		var stam_gain := 48.0 if weapon_style == "sword_shield" else 34.0
		add_stamina(stam_gain)
		add_impetus(28.0)
		add_mastery(26.0)
		riposte_window_timer = 1.25
		riposte_target = attacker
		_play_glb_anim("block_hit", 0.05, 0.18, true)
		trigger_duel_feedback("PARRY!", 0.80)
		parry_succeeded.emit(attacker, global_position + Vector3(0.0, 1.3, 0.0), bastion_timer > 0.0)
		return "parry"

	# Modificador de flechas (Sabotagem Bento +30% def, Plano Vanguarda -8% def) + Manobra Coordenada (-25% dano)
	var base_amount := amount
	if is_arrow:
		base_amount *= clampf(1.0 - arrow_defense_mod, 0.35, 1.35)
	if maneuver_dr_timer > 0.0:
		base_amount *= 0.75

	# Bloqueio Direcional Passivo (For Honor: alinhou a guarda na direcao do ataque!) ou Bloqueio comum fora do duelo
	var passive_duel_block := is_duel_dir_hit and dir_matched and (not charging_heavy) and (pending_attack_timer <= 0.0) and (guard_break_timer <= 0.0) and (whirlwind_timer <= 0.0)
	var can_block_hit := (not unblockable) and (not from_behind) and (passive_duel_block or ((not is_duel_dir_hit) and is_blocking))
	if can_block_hit:
		var prof := get_weapon_profile()
		var stam_hit := float(prof["block_stam"]) * (0.5 if bastion_timer > 0.0 else 1.0)
		if passive_duel_block:
			stam_hit *= 0.80
		if active_formation == "shieldwall":
			stam_hit *= 0.65
		if is_shield_bash:
			stam_hit *= 2.1
		elif is_arrow:
			stam_hit *= 0.72
		if difficulty_mode == "veterano":
			stam_hit *= 1.18
		spend_stamina(stam_hit)

		if stamina <= 0.5:
			is_blocking = false
			guard_break_timer = 0.78
			hp = maxf(0.0, hp - base_amount * 0.65)
			hit_flash = 0.30
			_play_glb_anim("hit", 0.06, 0.36, true)
			trigger_duel_feedback("SEM FOLEGO!", 0.85)
			guard_broken.emit(global_position + Vector3(0.0, 1.4, 0.0))
			hero_damaged.emit(hp, max_hp, wounded_level)
			if hp <= 0.0:
				alive = false
				hero_downed.emit()
			return "guard_break"

		var mult := float(prof["block_mult"])
		if passive_duel_block:
			mult *= 0.55 # Guarda direcional correta absorve quase todo o impacto!
		if is_arrow and weapon_style == "sword_shield":
			mult = 0.12
		var reduced := base_amount * mult
		hp = maxf(0.0, hp - reduced)
		add_impetus(7.0)
		_play_glb_anim("block_hit", 0.06, 0.16, true)
		if passive_duel_block:
			trigger_duel_feedback("BLOQUEIO!", 0.50)
		block_succeeded.emit(global_position + Vector3(0.0, 1.2, 0.0))
		hero_damaged.emit(hp, max_hp, wounded_level)
		if hp <= 0.0:
			alive = false
			hero_downed.emit()
		return "blocked"

	# Dano direto (Flanco pelas costas da +35%! Guarda no lado errado da aviso claro!)
	var final_dmg := base_amount * (1.35 if from_behind else 1.0)
	if is_arrow and active_formation == "shieldwall":
		final_dmg *= 0.30
	if hyper_armor_timer > 0.0 and not unblockable and not from_behind:
		final_dmg *= 0.70
	else:
		charging_heavy = false
		heavy_charge_time = 0.0
		_play_glb_anim("hit", 0.06, 0.22, true)
	hp = maxf(0.0, hp - final_dmg)
	hit_flash = 0.28
	_set_hit_overlay(Color(1.0, 0.26, 0.18, 0.52), 0.14)
	if is_duel_dir_hit and not dir_matched and not unblockable:
		trigger_duel_feedback("LADO ERRADO!", 0.65)
	hero_damaged.emit(hp, max_hp, wounded_level)
	if hp <= 0.0:
		alive = false
		hero_downed.emit()
	if from_behind:
		return "backstab"
	if is_duel_dir_hit and not dir_matched and not unblockable:
		return "wrong_guard"
	return "hyper_hit" if hyper_armor_timer > 0.0 else "hit"

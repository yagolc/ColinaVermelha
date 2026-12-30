class_name VisualFactory
extends RefCounted

## Fabrica 3D de personagens, montarias e props taticos de COROA DO PLANALTO.
## Usa modelos CC0 .glb reais via AssetCatalog (KayKit / Quaternius) com fallback
## procedural completo caso algum arquivo .glb esteja ausente.

static var _mat_cache: Dictionary = {}

const _HERO_ROLES: Array[String] = [
	"hero",
	"hero_cabo",
	"hero_capitao",
	"hero_coronel",
	"hero_general",
]

const _KNIGHT_ROLES: Array[String] = [
	"hero",
	"hero_cabo",
	"hero_capitao",
	"hero_coronel",
	"hero_general",
	"sergeant",
	"squad_veteran",
	"ally_shield",
	"shield_enemy",
	"sector_captain",
	"captain_duarte",
	"marechal_severino",
	"baltazar_aguas",
	"dom_henrique",
	"elite_knight",
]

const _BARBARIAN_ROLES: Array[String] = [
	"alferes",
	"heavy_brute",
	"general_lourenco",
]

const _ROGUE_ROLES: Array[String] = [
	"bento",
	"recruit",
	"ally_footman",
	"footman",
	"scout",
	"dona_catarina",
]

const _STRATEGIST_ROLES: Array[String] = [
	"captain_strategist",
	"helena",
]

const _BANNER_ROLES: Array[String] = [
	"sergeant",
	"alferes",
	"hero_cabo",
	"hero_capitao",
	"hero_coronel",
	"hero_general",
	"sector_captain",
	"captain_strategist",
	"captain_duarte",
	"marechal_severino",
	"dona_catarina",
	"baltazar_aguas",
	"dom_henrique",
	"general_lourenco",
]

const _CAPE_ROLES: Array[String] = [
	"hero",
	"hero_cabo",
	"hero_capitao",
	"hero_coronel",
	"hero_general",
	"sergeant",
	"bento",
	"helena",
	"elite_knight",
	"sector_captain",
	"alferes",
	"captain_strategist",
	"captain_duarte",
	"marechal_severino",
	"dona_catarina",
	"baltazar_aguas",
	"dom_henrique",
	"general_lourenco",
]

const _HELMET_ROLES: Array[String] = [
	"hero_cabo",
	"hero_capitao",
	"hero_coronel",
	"hero_general",
	"sergeant",
	"squad_veteran",
	"ally_shield",
	"shield_enemy",
	"elite_knight",
	"sector_captain",
	"heavy_brute",
	"alferes",
	"captain_strategist",
	"captain_duarte",
	"marechal_severino",
	"baltazar_aguas",
	"dom_henrique",
	"general_lourenco",
]

const _BOSS_ROLES: Array[String] = [
	"alferes",
	"captain_strategist",
	"captain_duarte",
	"marechal_severino",
	"dona_catarina",
	"baltazar_aguas",
	"dom_henrique",
	"general_lourenco",
]


static func get_mat(key: String, col: Color, rough := 0.72, metallic := 0.1, emission_strength := 0.0) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metallic
	if emission_strength > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emission_strength
	_mat_cache[key] = m
	return m


static func _resolve_char_id(role: String, is_ally: bool) -> String:
	if _KNIGHT_ROLES.has(role):
		return "char_knight"
	if _BARBARIAN_ROLES.has(role):
		return "char_barbarian"
	if _ROGUE_ROLES.has(role):
		return "char_rogue"
	if role == "archer":
		return "char_archer"
	if _STRATEGIST_ROLES.has(role):
		return "char_strategist"
	return "char_knight" if is_ally else "char_rogue"


static func _resolve_scale(role: String) -> float:
	match role:
		"hero":
			return 1.12
		"hero_cabo":
			return 1.14
		"hero_capitao":
			return 1.15
		"hero_coronel":
			return 1.16
		"hero_general":
			return 1.18
		"sergeant":
			return 1.20
		"bento":
			return 1.06
		"helena":
			return 1.04
		"footman", "ally_footman":
			return 0.94
		"squad_veteran", "elite_knight":
			return 1.04
		"heavy_brute":
			return 1.16
		"sector_captain":
			return 1.20
		"captain_strategist", "captain_duarte", "dona_catarina":
			return 1.28
		"alferes", "marechal_severino", "baltazar_aguas", "general_lourenco":
			return 1.36
		"dom_henrique":
			return 1.42
		_:
			return 1.0


static func _resolve_faction_colors(role: String, is_ally: bool, faction_id: String) -> Dictionary:
	var primary: Color = Color(0.16, 0.44, 0.84) if is_ally else Color(0.80, 0.22, 0.16)
	var accent: Color = Color(0.95, 0.78, 0.24) if is_ally else Color(0.92, 0.60, 0.20)
	var armor: Color = Color(0.24, 0.28, 0.36) if is_ally else Color(0.26, 0.20, 0.18)

	var effective_faction := faction_id
	if effective_faction.is_empty() and not is_ally:
		match role:
			"marechal_severino":
				effective_faction = "serra_negra"
			"dona_catarina":
				effective_faction = "mata_fechada"
			"baltazar_aguas":
				effective_faction = "confederacao_aguas"
			"dom_henrique":
				effective_faction = "costa_alta"
			"alferes", "captain_strategist", "captain_duarte", "general_lourenco":
				effective_faction = "sertao_vermelho"

	if not effective_faction.is_empty():
		var cap: Dictionary = StoryData.get_capitania(effective_faction)
		primary = cap.get("color", primary)
		accent = cap.get("accent", accent)
		if effective_faction == "serra_negra":
			armor = Color(0.24, 0.26, 0.28)
		elif effective_faction == "mata_fechada":
			armor = Color(0.14, 0.18, 0.14)
		elif effective_faction == "confederacao_aguas":
			armor = Color(0.14, 0.28, 0.30)
		elif effective_faction == "costa_alta":
			armor = Color(0.28, 0.22, 0.34)
	elif is_ally:
		if _HERO_ROLES.has(role):
			primary = Color(0.16, 0.50, 0.90)
			accent = Color(0.98, 0.80, 0.24)
		elif role == "bento":
			primary = Color(0.18, 0.58, 0.68)
			accent = Color(0.92, 0.78, 0.28)
		elif role == "helena":
			primary = Color(0.22, 0.42, 0.82)
			accent = Color(0.96, 0.86, 0.46)
		elif role == "elite_knight":
			primary = Color(0.14, 0.42, 0.86)
			accent = Color(0.98, 0.82, 0.26)
			armor = Color(0.32, 0.35, 0.42)

	return {
		"primary": primary,
		"accent": accent,
		"armor": armor,
		"faction_key": effective_faction if not effective_faction.is_empty() else ("ally" if is_ally else "enemy"),
	}


static func _resolve_effective_weapon(role: String, weapon_style: String) -> String:
	if _HERO_ROLES.has(role):
		return weapon_style
	match role:
		"archer":
			return "bow"
		"alferes", "baltazar_aguas", "general_lourenco":
			return "halberd"
		"marechal_severino", "heavy_brute":
			return "greatsword"
		"dona_catarina":
			return "dagger"
		"helena":
			return "staff"
		_:
			return "sword_shield"


static func _resolve_anim_map(char_id: String, effective_weapon: String, is_ally: bool) -> Dictionary:
	if effective_weapon in ["halberd", "greatsword"]:
		return AssetCatalog.ANIM_MAP_2H
	if effective_weapon == "bow":
		return AssetCatalog.ANIM_MAP_RANGED
	if char_id == "char_rogue" and not is_ally:
		return AssetCatalog.ANIM_MAP_ROGUE
	if char_id == "char_strategist":
		return AssetCatalog.ANIM_MAP_STRATEGIST
	return AssetCatalog.ANIM_MAP_1H


static func build_warrior_rig(
	role: String,
	is_ally: bool,
	weapon_style := "sword_shield",
	faction_id := ""
) -> Dictionary:
	var root := Node3D.new()
	root.name = "VisualRig"

	var scale_mult: float = _resolve_scale(role)
	var char_id: String = _resolve_char_id(role, is_ally)
	var effective_weapon: String = _resolve_effective_weapon(role, weapon_style)
	var colors: Dictionary = _resolve_faction_colors(role, is_ally, faction_id)
	var primary: Color = colors["primary"]
	var accent: Color = colors["accent"]
	var armor: Color = colors["armor"]
	var fkey: String = str(colors["faction_key"])

	var body_pivot := Node3D.new()
	body_pivot.name = "BodyPivot"
	root.add_child(body_pivot)

	var weapon_pivot := Node3D.new()
	weapon_pivot.name = "WeaponPivot"
	weapon_pivot.position = Vector3(0.44, 1.02, -0.15)
	body_pivot.add_child(weapon_pivot)

	var shield_pivot := Node3D.new()
	shield_pivot.name = "ShieldPivot"
	shield_pivot.position = Vector3(-0.46, 0.96, -0.25)
	body_pivot.add_child(shield_pivot)

	var model_node: Node3D = AssetCatalog.instantiate(char_id)
	var anim_player: AnimationPlayer = null
	var anim_map: Dictionary = {}
	var uses_glb := false

	if model_node != null:
		uses_glb = true
		body_pivot.add_child(model_node)
		var keep_cape: bool = _CAPE_ROLES.has(role)
		var keep_helmet: bool = _HELMET_ROLES.has(role)
		AssetCatalog.configure_character_loadout(model_node, effective_weapon, is_ally, keep_cape, keep_helmet)
		AssetCatalog.apply_heraldic_tint(model_node, primary, accent, 0.34 if not is_ally else 0.28)
		anim_player = AssetCatalog.find_animation_player(model_node)
		anim_map = _resolve_anim_map(char_id, effective_weapon, is_ally)
		AssetCatalog.play_anim(anim_player, anim_map, "idle", 0.0)
	else:
		_build_procedural_warrior_body(
			body_pivot,
			weapon_pivot,
			shield_pivot,
			role,
			is_ally,
			effective_weapon,
			primary,
			accent,
			armor,
			fkey
		)

	# Estandarte de guerra nas costas (oficiais, patentes Cabo+ e chefes)
	var banner_node: Node3D = null
	if _BANNER_ROLES.has(role):
		banner_node = _build_back_banner(role, primary, accent, fkey)
		body_pivot.add_child(banner_node)

	# Anel de leitura tatica no chao
	var ring := MeshInstance3D.new()
	var rcyl := CylinderMesh.new()
	var ring_radius := 0.44
	if _HERO_ROLES.has(role):
		ring_radius = 0.62 if role != "hero_general" else 0.72
	elif _BOSS_ROLES.has(role):
		ring_radius = 0.80 if role != "dom_henrique" else 0.90
	elif role in ["sergeant", "bento", "helena", "squad_veteran", "elite_knight"]:
		ring_radius = 0.52
	rcyl.top_radius = ring_radius
	rcyl.bottom_radius = ring_radius
	rcyl.height = 0.04
	ring.mesh = rcyl

	var ring_highlight: bool = _HERO_ROLES.has(role) or _BOSS_ROLES.has(role) or role in ["sergeant", "bento", "helena", "squad_veteran", "elite_knight"]
	var ring_col: Color = accent if ring_highlight else primary
	var ring_emit := 0.78 if (_HERO_ROLES.has(role) or _BOSS_ROLES.has(role)) else 0.55
	ring.material_override = get_mat("ring_" + role + "_" + fkey, ring_col, 0.38, 0.05, ring_emit)
	ring.position.y = 0.04
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)

	root.scale = Vector3.ONE * scale_mult
	return {
		"root": root,
		"body": body_pivot,
		"weapon": weapon_pivot,
		"shield": shield_pivot,
		"banner": banner_node,
		"anim_player": anim_player,
		"anim_map": anim_map,
		"uses_glb": uses_glb,
		"model_node": model_node,
	}


static func _build_back_banner(role: String, primary: Color, accent: Color, fkey: String) -> Node3D:
	var banner_node := Node3D.new()
	banner_node.name = "Banner"
	banner_node.position = Vector3(0.0, 1.15, 0.36)

	var wood_mat := get_mat("wood", Color(0.42, 0.27, 0.14), 0.85, 0.0)
	var gold_mat := get_mat("accent_" + role + "_" + fkey, accent, 0.35, 0.65)
	var cloth_mat := get_mat("banner_" + role + "_" + fkey, primary, 0.50, 0.0, 0.35)

	var pole_h := 2.2
	var flag_size := Vector3(0.07, 0.85, 0.62)
	var use_gold_pole := false
	var use_gold_flag := false

	match role:
		"hero_cabo":
			pole_h = 1.85
			flag_size = Vector3(0.06, 0.65, 0.46)
			use_gold_pole = true
			use_gold_flag = true
		"hero_capitao":
			pole_h = 2.20
			flag_size = Vector3(0.07, 0.88, 0.60)
			use_gold_pole = true
		"hero_coronel":
			pole_h = 2.50
			flag_size = Vector3(0.07, 1.05, 0.72)
			use_gold_pole = true
		"hero_general":
			pole_h = 2.85
			flag_size = Vector3(0.08, 1.24, 0.86)
			use_gold_pole = true
			use_gold_flag = true
		"alferes", "marechal_severino", "baltazar_aguas", "general_lourenco":
			pole_h = 3.05
			flag_size = Vector3(0.08, 1.32, 0.92)
		"dom_henrique":
			pole_h = 3.35
			flag_size = Vector3(0.09, 1.48, 1.04)
			use_gold_pole = true
		"captain_strategist", "captain_duarte", "dona_catarina":
			pole_h = 2.65
			flag_size = Vector3(0.07, 1.06, 0.76)
		_:
			pole_h = 2.20
			flag_size = Vector3(0.07, 0.85, 0.62)

	var pole := MeshInstance3D.new()
	var pcyl := CylinderMesh.new()
	pcyl.top_radius = 0.032
	pcyl.bottom_radius = 0.044
	pcyl.height = pole_h
	pole.mesh = pcyl
	pole.material_override = gold_mat if use_gold_pole else wood_mat
	pole.position.y = pole_h * 0.5
	banner_node.add_child(pole)

	var flag := MeshInstance3D.new()
	var fbox := BoxMesh.new()
	fbox.size = flag_size
	flag.mesh = fbox
	flag.material_override = gold_mat if use_gold_flag else cloth_mat
	flag.position = Vector3(0.0, pole_h - flag_size.y * 0.45, flag_size.z * 0.52)
	banner_node.add_child(flag)

	# Losango/emblema dourado central no estandarte
	var crest := MeshInstance3D.new()
	var cbox := BoxMesh.new()
	cbox.size = Vector3(flag_size.x + 0.03, flag_size.y * 0.34, flag_size.z * 0.34)
	crest.mesh = cbox
	crest.material_override = cloth_mat if use_gold_flag else gold_mat
	crest.rotation_degrees.x = 45.0
	flag.add_child(crest)

	return banner_node


static func _build_procedural_warrior_body(
	body_pivot: Node3D,
	weapon_pivot: Node3D,
	shield_pivot: Node3D,
	role: String,
	is_ally: bool,
	effective_weapon: String,
	primary: Color,
	accent: Color,
	armor: Color,
	fkey: String
) -> void:
	var armor_mat := get_mat("armor_" + role + "_" + fkey, armor, 0.55, 0.35)
	var cloth_mat := get_mat("cloth_" + role + "_" + fkey, primary, 0.78, 0.0)
	var gold_mat := get_mat("accent_" + role + "_" + fkey, accent, 0.35, 0.65)
	var skin_mat := get_mat("skin", Color(0.84, 0.68, 0.54), 0.85, 0.0)
	var steel_mat := get_mat("steel", Color(0.84, 0.87, 0.92), 0.22, 0.88)
	var dark_steel := get_mat("dark_steel", Color(0.32, 0.34, 0.38), 0.35, 0.78)
	var wood_mat := get_mat("wood", Color(0.42, 0.27, 0.14), 0.85, 0.0)

	# Tronco / gibao de couro e ferro
	var torso := MeshInstance3D.new()
	var caps := CapsuleMesh.new()
	caps.radius = 0.33
	caps.height = 1.12
	torso.mesh = caps
	torso.material_override = armor_mat
	torso.position = Vector3(0.0, 0.85, 0.0)
	body_pivot.add_child(torso)

	# Tunica da Capitania
	var skirt := MeshInstance3D.new()
	var scyl := CylinderMesh.new()
	scyl.top_radius = 0.34
	scyl.bottom_radius = 0.45
	scyl.height = 0.56
	skirt.mesh = scyl
	skirt.material_override = cloth_mat
	skirt.position = Vector3(0.0, 0.45, 0.0)
	body_pivot.add_child(skirt)

	# Cabeca e elmo
	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.23
	sph.height = 0.46
	head.mesh = sph
	head.material_override = skin_mat
	head.position = Vector3(0.0, 1.54, 0.0)
	body_pivot.add_child(head)

	if _HELMET_ROLES.has(role):
		var helm := MeshInstance3D.new()
		var hcyl := CylinderMesh.new()
		hcyl.top_radius = 0.16
		hcyl.bottom_radius = 0.28
		hcyl.height = 0.23
		helm.mesh = hcyl
		helm.material_override = gold_mat if (_BOSS_ROLES.has(role) or _HERO_ROLES.has(role) or role == "sergeant") else armor_mat
		helm.position = Vector3(0.0, 1.70, 0.0)
		body_pivot.add_child(helm)

	# Ombreiras douradas para oficiais, patentes Cabo+ e chefes
	if _HERO_ROLES.has(role) or _BOSS_ROLES.has(role) or role in ["squad_veteran", "elite_knight", "sergeant"]:
		for side_x: float in [-0.38, 0.38]:
			var paul := MeshInstance3D.new()
			var pbox := BoxMesh.new()
			pbox.size = Vector3(0.20, 0.16, 0.26)
			paul.mesh = pbox
			paul.material_override = gold_mat
			paul.position = Vector3(side_x, 1.24, 0.0)
			body_pivot.add_child(paul)

	# Capa para lideres, oficiais e heroi
	if _CAPE_ROLES.has(role):
		var cape := MeshInstance3D.new()
		var cbox := BoxMesh.new()
		cbox.size = Vector3(0.64, 0.98, 0.08)
		cape.mesh = cbox
		cape.material_override = cloth_mat
		cape.position = Vector3(0.0, 0.92, 0.35)
		cape.rotation_degrees.x = 14.0
		body_pivot.add_child(cape)

	match effective_weapon:
		"bow":
			var bow := MeshInstance3D.new()
			var bbox := BoxMesh.new()
			bbox.size = Vector3(0.08, 1.15, 0.18)
			bow.mesh = bbox
			bow.material_override = wood_mat
			bow.position = Vector3(0.0, 0.0, -0.35)
			weapon_pivot.add_child(bow)
		"halberd", "staff":
			var shaft := MeshInstance3D.new()
			var shcyl := CylinderMesh.new()
			shcyl.top_radius = 0.04
			shcyl.bottom_radius = 0.045
			shcyl.height = 2.65
			shaft.mesh = shcyl
			shaft.material_override = wood_mat
			shaft.position = Vector3(0.0, 0.35, -0.58)
			shaft.rotation_degrees.x = -62.0
			weapon_pivot.add_child(shaft)

			var spear_tip := MeshInstance3D.new()
			var stbox := BoxMesh.new()
			stbox.size = Vector3(0.11, 0.62, 0.16)
			spear_tip.mesh = stbox
			spear_tip.material_override = gold_mat if effective_weapon == "staff" else steel_mat
			spear_tip.position = Vector3(0.0, 0.96, -1.62)
			spear_tip.rotation_degrees.x = -62.0
			weapon_pivot.add_child(spear_tip)

			if effective_weapon == "halberd":
				var axe_head := MeshInstance3D.new()
				var ahbox := BoxMesh.new()
				ahbox.size = Vector3(0.08, 0.38, 0.42)
				axe_head.mesh = ahbox
				axe_head.material_override = dark_steel
				axe_head.position = Vector3(0.0, 0.72, -1.28)
				axe_head.rotation_degrees.x = -62.0
				weapon_pivot.add_child(axe_head)
		"greatsword":
			var hilt := MeshInstance3D.new()
			var hbox := BoxMesh.new()
			hbox.size = Vector3(0.46, 0.10, 0.12)
			hilt.mesh = hbox
			hilt.material_override = gold_mat
			hilt.position = Vector3(0.0, 0.12, -0.18)
			hilt.rotation_degrees.x = -35.0
			weapon_pivot.add_child(hilt)

			var gblade := MeshInstance3D.new()
			var gb := BoxMesh.new()
			gb.size = Vector3(0.18, 1.95, 0.12)
			gblade.mesh = gb
			gblade.material_override = steel_mat
			gblade.position = Vector3(0.0, 0.85, -0.68)
			gblade.rotation_degrees.x = -42.0
			weapon_pivot.add_child(gblade)
		"dagger":
			var dag := MeshInstance3D.new()
			var db := BoxMesh.new()
			db.size = Vector3(0.08, 0.72, 0.11)
			dag.mesh = db
			dag.material_override = steel_mat
			dag.position = Vector3(0.0, 0.24, -0.26)
			dag.rotation_degrees.x = -48.0
			weapon_pivot.add_child(dag)
		_:
			var sword := MeshInstance3D.new()
			var smesh := BoxMesh.new()
			smesh.size = Vector3(0.11, 1.25, 0.15)
			sword.mesh = smesh
			sword.material_override = steel_mat
			sword.position = Vector3(0.0, 0.42, -0.32)
			sword.rotation_degrees.x = -38.0
			weapon_pivot.add_child(sword)

	if effective_weapon == "sword_shield":
		var sh := MeshInstance3D.new()
		var shbox := BoxMesh.new()
		shbox.size = Vector3(0.12, 0.88, 0.64) if (_HERO_ROLES.has(role) or _BOSS_ROLES.has(role) or role == "sergeant") else Vector3(0.10, 0.74, 0.52)
		sh.mesh = shbox
		sh.material_override = gold_mat if (role == "sergeant" or _BOSS_ROLES.has(role)) else (cloth_mat if is_ally else wood_mat)
		shield_pivot.add_child(sh)


static func build_warhorse(is_ally: bool, faction_id := "") -> Node3D:
	var root := Node3D.new()
	root.name = "Warhorse"

	var colors: Dictionary = _resolve_faction_colors("hero_capitao" if is_ally else "dom_henrique", is_ally, faction_id)
	var primary: Color = colors["primary"]
	var accent: Color = colors["accent"]
	var fkey: String = str(colors["faction_key"])

	var cloth_mat := get_mat("horse_caparison_" + fkey, primary, 0.72, 0.05)
	var trim_mat := get_mat("horse_trim_" + fkey, accent, 0.35, 0.65)
	var leather_mat := get_mat("horse_saddle", Color(0.28, 0.17, 0.10), 0.82, 0.05)
	var steel_mat := get_mat("steel", Color(0.84, 0.87, 0.92), 0.22, 0.88)

	var model_pivot := Node3D.new()
	model_pivot.name = "ModelPivot"
	root.add_child(model_pivot)

	var horse_glb: Node3D = AssetCatalog.instantiate("mount_horse", 1.16)
	if horse_glb != null:
		model_pivot.add_child(horse_glb)
		var ap: AnimationPlayer = AssetCatalog.find_animation_player(horse_glb)
		if ap != null:
			for cand: String in ["Idle", "Idle_2", "Idle_Headlow", "Eating", "Walk"]:
				if ap.has_animation(cand):
					var anim: Animation = ap.get_animation(cand)
					if anim != null:
						anim.loop_mode = Animation.LOOP_LINEAR
					ap.play(cand)
					break
	else:
		# Fallback procedural estilizado caso horse.glb falte
		var coat_col := Color(0.32, 0.20, 0.12) if is_ally else Color(0.16, 0.14, 0.16)
		var coat_mat := get_mat("horse_coat_" + fkey, coat_col, 0.82, 0.0)
		var mane_mat := get_mat("horse_mane", Color(0.10, 0.08, 0.07), 0.90, 0.0)

		var barrel := MeshInstance3D.new()
		var b_mesh := CapsuleMesh.new()
		b_mesh.radius = 0.44
		b_mesh.height = 1.85
		barrel.mesh = b_mesh
		barrel.material_override = coat_mat
		barrel.rotation_degrees.x = 90.0
		barrel.position = Vector3(0.0, 1.18, 0.0)
		model_pivot.add_child(barrel)

		var neck := MeshInstance3D.new()
		var n_mesh := CylinderMesh.new()
		n_mesh.top_radius = 0.18
		n_mesh.bottom_radius = 0.30
		n_mesh.height = 0.88
		neck.mesh = n_mesh
		neck.material_override = coat_mat
		neck.position = Vector3(0.0, 1.62, -0.78)
		neck.rotation_degrees.x = 28.0
		model_pivot.add_child(neck)

		var head := MeshInstance3D.new()
		var h_mesh := BoxMesh.new()
		h_mesh.size = Vector3(0.28, 0.32, 0.62)
		head.mesh = h_mesh
		head.material_override = coat_mat
		head.position = Vector3(0.0, 1.94, -1.08)
		head.rotation_degrees.x = 22.0
		model_pivot.add_child(head)

		var tail := MeshInstance3D.new()
		var t_mesh := CylinderMesh.new()
		t_mesh.top_radius = 0.07
		t_mesh.bottom_radius = 0.12
		t_mesh.height = 0.85
		tail.mesh = t_mesh
		tail.material_override = mane_mat
		tail.position = Vector3(0.0, 1.02, 0.96)
		tail.rotation_degrees.x = 20.0
		model_pivot.add_child(tail)

		for lx: float in [-0.26, 0.26]:
			for lz: float in [-0.62, 0.62]:
				var leg := MeshInstance3D.new()
				var l_mesh := CylinderMesh.new()
				l_mesh.top_radius = 0.09
				l_mesh.bottom_radius = 0.075
				l_mesh.height = 1.05
				leg.mesh = l_mesh
				leg.material_override = coat_mat
				leg.position = Vector3(lx, 0.52, lz)
				model_pivot.add_child(leg)

	# Manta heraldica / gualdrapa com borda dourada sobre o dorso do cavalo
	var caparison := MeshInstance3D.new()
	var c_mesh := BoxMesh.new()
	c_mesh.size = Vector3(0.86, 0.56, 1.12)
	caparison.mesh = c_mesh
	caparison.material_override = cloth_mat
	caparison.position = Vector3(0.0, 1.24, 0.04)
	model_pivot.add_child(caparison)

	var trim_band := MeshInstance3D.new()
	var tr_mesh := BoxMesh.new()
	tr_mesh.size = Vector3(0.90, 0.10, 1.16)
	trim_band.mesh = tr_mesh
	trim_band.material_override = trim_mat
	trim_band.position = Vector3(0.0, 0.98, 0.04)
	model_pivot.add_child(trim_band)

	var saddle := MeshInstance3D.new()
	var s_mesh := BoxMesh.new()
	s_mesh.size = Vector3(0.62, 0.14, 0.68)
	saddle.mesh = s_mesh
	saddle.material_override = leather_mat
	saddle.position = Vector3(0.0, 1.54, 0.02)
	model_pivot.add_child(saddle)

	# Peitoral heraldico de guerra na frente do cavalo
	var barding := MeshInstance3D.new()
	var bd_mesh := BoxMesh.new()
	bd_mesh.size = Vector3(0.64, 0.42, 0.16)
	barding.mesh = bd_mesh
	barding.material_override = steel_mat
	barding.position = Vector3(0.0, 1.26, -0.78)
	barding.rotation_degrees.x = -12.0
	model_pivot.add_child(barding)

	return root


static func build_arrow_wagon_model() -> Node3D:
	var root := Node3D.new()
	root.name = "ArrowWagonModel"

	var red_mat := get_mat("wagon_red_cloth", Color(0.78, 0.18, 0.14), 0.72, 0.05)
	var gold_mat := get_mat("wagon_arrow_gold", Color(0.94, 0.78, 0.30), 0.45, 0.25)
	var wood_mat := get_mat("wagon_wood_fb", Color(0.36, 0.22, 0.12), 0.90)
	var wheel_mat := get_mat("wagon_wheel_fb", Color(0.20, 0.13, 0.08), 0.92)

	var wagon_glb: Node3D = AssetCatalog.instantiate("prop_wagon")
	if wagon_glb != null:
		root.add_child(wagon_glb)
	else:
		var bed := MeshInstance3D.new()
		var bb := BoxMesh.new()
		bb.size = Vector3(2.2, 0.78, 3.4)
		bed.mesh = bb
		bed.material_override = wood_mat
		bed.position.y = 0.85
		root.add_child(bed)

		for wx: float in [-1.15, 1.15]:
			for wz: float in [-1.1, 1.1]:
				var wh := MeshInstance3D.new()
				var wc := CylinderMesh.new()
				wc.top_radius = 0.56
				wc.bottom_radius = 0.56
				wc.height = 0.18
				wh.mesh = wc
				wh.material_override = wheel_mat
				wh.rotation_degrees.z = 90.0
				wh.position = Vector3(wx, 0.56, wz)
				root.add_child(wh)

	# Lona vermelha do Sertao Vermelho + feixes de flechas douradas no topo
	var drape := MeshInstance3D.new()
	var db := BoxMesh.new()
	db.size = Vector3(1.55, 0.44, 2.25)
	drape.mesh = db
	drape.material_override = red_mat
	drape.position = Vector3(0.0, 1.38, 0.0)
	root.add_child(drape)

	for bx: float in [-0.42, 0.42]:
		var bundle := MeshInstance3D.new()
		var bc := CylinderMesh.new()
		bc.top_radius = 0.22
		bc.bottom_radius = 0.24
		bc.height = 1.85
		bundle.mesh = bc
		bundle.material_override = gold_mat
		bundle.rotation_degrees.x = 84.0
		bundle.position = Vector3(bx, 1.70, 0.08)
		root.add_child(bundle)

	return root


static func build_hill_banner_model(faction_id := "sertao_vermelho") -> Node3D:
	var root := Node3D.new()
	root.name = "HillBannerModel"

	var cap: Dictionary = StoryData.get_capitania(faction_id)
	var primary: Color = cap.get("color", Color(0.84, 0.24, 0.18))
	var accent: Color = cap.get("accent", Color(0.92, 0.68, 0.24))

	var stone_mat := get_mat("hill_banner_stone", Color(0.36, 0.32, 0.28), 0.94)
	var gold_mat := get_mat("hill_banner_gold_" + faction_id, accent, 0.32, 0.68, 0.35)
	var ring_mat := get_mat("hill_banner_ring_" + faction_id, primary, 0.35, 0.0, 1.2)
	var cloth_mat := get_mat("hill_banner_cloth_" + faction_id, primary, 0.55, 0.0, 0.25)
	var wood_mat := get_mat("wood", Color(0.42, 0.27, 0.14), 0.85, 0.0)

	# Pedestal de pedra no cume da Colina Vermelha
	var plinth := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 1.25
	pc.bottom_radius = 1.65
	pc.height = 0.58
	pc.radial_segments = 8
	plinth.mesh = pc
	plinth.material_override = stone_mat
	plinth.position.y = 0.29
	root.add_child(plinth)

	# Anel brilhante de objetivo no chao
	var glow_ring := MeshInstance3D.new()
	var grc := CylinderMesh.new()
	grc.top_radius = 2.35
	grc.bottom_radius = 2.35
	grc.height = 0.06
	glow_ring.mesh = grc
	glow_ring.material_override = ring_mat
	glow_ring.position.y = 0.05
	glow_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glow_ring)

	var banner_id := "prop_banner" if faction_id == "coroa_planalto" else "prop_banner_enemy"
	var banner_glb: Node3D = AssetCatalog.instantiate(banner_id, 1.45)
	if banner_glb != null:
		banner_glb.position.y = 0.52
		AssetCatalog.apply_heraldic_tint(banner_glb, primary, accent, 0.42)
		root.add_child(banner_glb)
	else:
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.09
		pole_mesh.bottom_radius = 0.13
		pole_mesh.height = 7.2
		pole.mesh = pole_mesh
		pole.material_override = wood_mat
		pole.position.y = 4.1
		root.add_child(pole)

		var flag := MeshInstance3D.new()
		var fbox := BoxMesh.new()
		fbox.size = Vector3(2.4, 3.1, 0.10)
		flag.mesh = fbox
		flag.material_override = cloth_mat
		flag.position = Vector3(1.25, 5.9, 0.0)
		root.add_child(flag)

	# Pinaculo dourado brilhante no topo para leitura distante da ladeira
	var finial := MeshInstance3D.new()
	var fb := SphereMesh.new()
	fb.radius = 0.28
	fb.height = 0.56
	finial.mesh = fb
	finial.material_override = gold_mat
	finial.position.y = 6.6
	root.add_child(finial)

	return root

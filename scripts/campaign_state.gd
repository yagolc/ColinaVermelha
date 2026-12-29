class_name CampaignState
extends RefCounted

## Estado persistente completo da campanha de COROA DO PLANALTO (Atos I, II e III).
## Salva automaticamente em JSON (user://coroa_do_planalto_save.json) com migracao automatica de v1 -> v2:
## - Escada de 5 Patentes: Soldado Raso -> Cabo (5) -> Capitao (100) -> Mestre de Campo (1.000) -> Grande General
## - 6 Batalhas Artesanais (1.1 ate 3.1) com desbloqueio sequencial e conclusao da campanha
## - Fama acumulada, Aura de Presenca no Front e Maestria independente das 3 armas
## - Pontos de Comando e Arvore Estrategista vs Instintivo (misturavel T1/T2 + Especializacao Suprema T3)
## - Plano Pre-Batalha (Mesa Tatica) + 3 tarefas de Delegacao para Bento (inclui sabotagem de arqueiros no posto de Capitao+)
## - Estado persistente dos oficiais (Sargento Teodoro, Bento, Cronista Helena)

const DEFAULT_SAVE_PATH := "user://coroa_do_planalto_save.json"
const SAVE_VERSION := 2

var save_path := DEFAULT_SAVE_PATH
var has_saved_progress := false

var rank_id := "recruta" # recruta, cabo, capitao, coronel, general
var fame := 0
var weapon_style := "sword_shield"
var difficulty_mode := "padrao"

var weapon_mastery: Dictionary = {
	"sword_shield": 0.0,
	"halberd": 0.0,
	"greatsword": 0.0,
}

var sergeant_status := "ativo" # ativo, salvo, caido
var bento_status := "saudavel" # saudavel, ferido
var bento_exp := 1

# Status de todas as 7 batalhas + campos legados sincronizados para compatibilidade 100%
var battle_statuses: Dictionary = {
	"1.1": "pendente",
	"1.2": "pendente",
	"1.3": "pendente",
	"2.1": "pendente",
	"2.2": "pendente",
	"2.3": "pendente",
	"3.1": "pendente",
}
var battle_1_1_status := "pendente" # pendente, basica, promovido
var battle_1_2_status := "pendente" # pendente, basica, promovido, destaque_cabo
var selected_battle := "1.1" # 1.1, 1.2, 1.3, 2.1, 2.2, 2.3, 3.1
var campaign_completed := false
var prologue_seen := false

# Arvore de Comando (Estrategista vs Instintivo) & Plano Pre-Batalha
var command_points_earned := 0
var unlocked_perks: Array[String] = []
var specialization := "" # "", strategist, instinctive
var pre_battle_plan := "vanguarda" # vanguarda, muralha, flanco_bento

var cabo_distinctions := 0
var battles_played := 0
var battles_won := 0
var total_kills := 0
var total_parries := 0
var total_ripostes := 0
var last_battle_result := ""
var last_battle_summary: Dictionary = {}

# Preparo de marcha no Acampamento (1 preparo principal + 1 delegacao para Bento quando Cabo+)
var prep_done_this_cycle := false
var active_prep := "" # "", weapon_spar, medic_kit, morale_drill
var delegation_done_this_cycle := false
var delegation_result: Dictionary = {}

# Preferencias do jogador salvas
var settings: Dictionary = {
	"volume": 0.85,
	"muted": false,
	"cam_speed": 1.0,
	"greybox": false,
}

var last_saved_text := "Nao salvo"


func _init(custom_path := DEFAULT_SAVE_PATH) -> void:
	save_path = custom_path
	reset_new_campaign(false)


func has_save_file() -> bool:
	return FileAccess.file_exists(save_path)


func reset_new_campaign(save_now := true) -> void:
	rank_id = "recruta"
	fame = 0
	weapon_style = "sword_shield"
	difficulty_mode = "padrao"
	weapon_mastery = {
		"sword_shield": 0.0,
		"halberd": 0.0,
		"greatsword": 0.0,
	}
	sergeant_status = "ativo"
	bento_status = "saudavel"
	bento_exp = 1
	battle_statuses = {
		"1.1": "pendente",
		"1.2": "pendente",
		"1.3": "pendente",
		"2.1": "pendente",
		"2.2": "pendente",
		"2.3": "pendente",
		"3.1": "pendente",
	}
	_sync_legacy_battle_fields()
	selected_battle = "1.1"
	campaign_completed = false
	prologue_seen = false
	command_points_earned = 0
	unlocked_perks = []
	specialization = ""
	pre_battle_plan = "vanguarda"
	cabo_distinctions = 0
	battles_played = 0
	battles_won = 0
	total_kills = 0
	total_parries = 0
	total_ripostes = 0
	last_battle_result = ""
	last_battle_summary = {}
	prep_done_this_cycle = false
	active_prep = ""
	delegation_done_this_cycle = false
	delegation_result = {}
	has_saved_progress = false
	if save_now:
		save_to_disk()


func _sync_legacy_battle_fields() -> void:
	battle_1_1_status = str(battle_statuses.get("1.1", "pendente"))
	battle_1_2_status = str(battle_statuses.get("1.2", "pendente"))


func _sync_command_points() -> void:
	command_points_earned = get_rank_order() + int(floor(float(fame) / 55.0))


func get_rank_order() -> int:
	return StoryData.get_rank_order(rank_id)


func get_rank_title() -> String:
	var r := StoryData.get_rank(rank_id)
	return str(r.get("title_upper", "SOLDADO RASO"))


func get_rank_short() -> String:
	var r := StoryData.get_rank(rank_id)
	return str(r.get("short", "SOLDADO RASO"))


func is_cabo_or_higher() -> bool:
	return get_rank_order() >= 1


func is_capitao_or_higher() -> bool:
	return get_rank_order() >= 2


func is_coronel_or_higher() -> bool:
	return get_rank_order() >= 3


func is_general() -> bool:
	return get_rank_order() >= 4


func has_horse() -> bool:
	return is_capitao_or_higher()


func get_battle_status(battle_id: String) -> String:
	return str(battle_statuses.get(battle_id, "pendente"))


func is_battle_won(battle_id: String) -> bool:
	return get_battle_status(battle_id) != "pendente"


func is_battle_unlocked(battle_id: String) -> bool:
	return StoryData.is_battle_unlocked_for_statuses(battle_id, battle_statuses)


func get_next_recommended_battle() -> String:
	for bid in StoryData.BATTLE_ORDER:
		if is_battle_unlocked(bid) and not is_battle_won(bid):
			return bid
	return "3.1" if is_battle_unlocked("3.1") else "1.1"


func get_current_act() -> int:
	if is_battle_unlocked("3.1"):
		return 3
	if is_battle_unlocked("2.1"):
		return 2
	return 1


func get_current_chronicle() -> Dictionary:
	return StoryData.get_act_chronicle(StoryData.get_current_chronicle_key(self))


func get_total_command_points() -> int:
	_sync_command_points()
	return command_points_earned


func get_spent_command_points() -> int:
	var spent := 0
	for pid in unlocked_perks:
		var perk := StoryData.get_command_perk(pid)
		spent += int(perk.get("cost", 1))
	return spent


func get_available_command_points() -> int:
	return maxi(0, get_total_command_points() - get_spent_command_points())


func has_perk(perk_id: String) -> bool:
	return unlocked_perks.has(perk_id)


func get_branch_perk_count(branch: String) -> int:
	var count := 0
	for pid in unlocked_perks:
		var perk := StoryData.get_command_perk(pid)
		if str(perk.get("branch", "")) == branch and not bool(perk.get("is_supreme", false)):
			count += 1
	return count


func can_unlock_perk(perk_id: String) -> Dictionary:
	if not StoryData.COMMAND_PERKS.has(perk_id):
		return {"ok": false, "reason": "Talento de comando desconhecido."}
	if has_perk(perk_id):
		return {"ok": false, "reason": "Este talento ja foi dominado."}

	var perk := StoryData.get_command_perk(perk_id)
	var cost := int(perk.get("cost", 1))
	if get_available_command_points() < cost:
		return {
			"ok": false,
			"reason": "Pontos de Comando insuficientes (precisa de %d; suba de Patente ou acumule +55 Fama)." % cost,
		}

	if bool(perk.get("is_supreme", false)):
		var branch := str(perk.get("branch", ""))
		if specialization != "" and specialization != branch:
			return {
				"ok": false,
				"reason": "Especializacao travada: voce ja selou o ramo oposto nesta campanha.",
			}
		var req_rank := str(perk.get("requires_rank", "capitao"))
		if get_rank_order() < StoryData.get_rank_order(req_rank):
			return {
				"ok": false,
				"reason": "Requer patente de CAPITAO (100) ou superior.",
			}
		var req_count := int(perk.get("requires_branch_count", 2))
		if get_branch_perk_count(branch) < req_count:
			return {
				"ok": false,
				"reason": "Requer pelo menos %d talentos no ramo %s antes da Especializacao Suprema." % [
					req_count,
					str(perk.get("branch_label", branch)),
				],
			}

	return {"ok": true, "reason": ""}


func unlock_perk(perk_id: String) -> Dictionary:
	var check := can_unlock_perk(perk_id)
	if not bool(check.get("ok", false)):
		return {
			"ok": false,
			"reason": str(check.get("reason", "Nao e possivel desbloquear este talento.")),
		}

	var perk := StoryData.get_command_perk(perk_id)
	unlocked_perks.append(perk_id)
	var msg := "Talento desbloqueado: %s!" % str(perk.get("name", perk_id))
	if bool(perk.get("is_supreme", false)):
		specialization = str(perk.get("branch", ""))
		msg = "ESPECIALIZACAO SELADA: %s! O ramo supremo oposto foi travado nesta campanha." % str(perk.get("short", perk_id))

	save_to_disk()
	return {
		"ok": true,
		"perk_id": perk_id,
		"specialization": specialization,
		"available_cp": get_available_command_points(),
		"msg": msg,
	}


func set_pre_battle_plan(plan_id: String) -> bool:
	if not StoryData.PRE_BATTLE_PLANS.has(plan_id):
		return false
	pre_battle_plan = plan_id
	save_to_disk()
	return true


func get_pre_battle_plan_label() -> String:
	var plan := StoryData.get_pre_battle_plan(pre_battle_plan)
	return str(plan.get("name", "Vanguarda de Impacto"))


func get_mastery_level(style: String) -> int:
	return 1 + int(floor(float(weapon_mastery.get(style, 0.0)) / 100.0))


func get_mastery_xp_in_level(style: String) -> int:
	return int(fmod(float(weapon_mastery.get(style, 0.0)), 100.0))


func get_mastery_snapshot() -> Dictionary:
	return {
		"sword_shield": get_mastery_level("sword_shield"),
		"halberd": get_mastery_level("halberd"),
		"greatsword": get_mastery_level("greatsword"),
	}


func get_fame_aura_morale_bonus() -> float:
	# Aura de Presenca no Front (GDD 4.2): escala com Fama acumulada e teto da Patente
	var rank_cap := 18.0
	var ro := get_rank_order()
	if ro >= 4:
		rank_cap = 38.0
	elif ro == 3:
		rank_cap = 30.0
	elif ro == 2:
		rank_cap = 24.0
	return clampf(floor(float(fame) / 15.0) * 2.0, 0.0, rank_cap)


func get_fame_aura_label() -> String:
	var m := int(get_fame_aura_morale_bonus())
	if m <= 0:
		return "Aura: 0% (ganhe 15+ Fama)"
	return "Aura de Fama: +%d%% Moral inicial" % m


func get_bento_success_chance() -> int:
	# Tenente/Cabo novato comeca com risco real (72%) e melhora com experiencia + Treino de Oficiais
	var perk_bonus := 16 if has_perk("strat_officers") else 0
	return clampi(66 + bento_exp * 6 + perk_bonus, 68, 98)


func get_active_prep_label() -> String:
	match active_prep:
		"weapon_spar":
			return "Treino no Boneco (+15 Folego Max · +25 Impeto Inicial)"
		"medic_kit":
			return "Bolsa Medica Reforcada (+1 Carga do Medico na batalha)"
		"morale_drill":
			return "Prelecao com o Pelotao (+14% Moral Inicial · Aliados +18% Vida)"
		_:
			return "Nenhum preparo feito antes desta marcha"


func perform_prep_action(prep_id: String) -> Dictionary:
	if prep_done_this_cycle:
		return {
			"ok": false,
			"msg": "Voce ja concluiu seu preparo antes desta marcha. Marche para a batalha para liberar novo preparo!",
		}

	prep_done_this_cycle = true
	active_prep = prep_id
	var msg := ""
	match prep_id:
		"weapon_spar":
			weapon_mastery[weapon_style] = float(weapon_mastery.get(weapon_style, 0.0)) + 45.0
			var lvl := get_mastery_level(weapon_style)
			msg = "Treino intenso concluido! +45 XP na arma equipada (Nv.%d) + Folego e Impeto reforcos na proxima luta." % lvl
		"medic_kit":
			var healed := false
			if bento_status == "ferido":
				bento_status = "saudavel"
				healed = true
			msg = "Bolsa medica reforca (+1 Carga do Medico na proxima batalha)%s!" % (" e Bento foi curado totalmente" if healed else "")
		"morale_drill":
			fame += 5
			_sync_command_points()
			msg = "Prelecao firme ao redor da fogueira! +5 Fama · Pelotao entra com +14% Moral e +18% Vida na proxima marcha."
		_:
			prep_done_this_cycle = false
			active_prep = ""
			return {"ok": false, "msg": "Preparo invalido."}

	save_to_disk()
	return {"ok": true, "msg": msg, "prep_id": prep_id}


func perform_bento_delegation(task_id: String, force_roll := -1.0) -> Dictionary:
	if not is_cabo_or_higher():
		return {"ok": false, "msg": "Delegar tarefas a Bento libera ao conquistar a patente de CABO (Esquadrao de 5)."}
	if task_id == "sabotage_archers" and not is_capitao_or_higher():
		return {"ok": false, "msg": "Sabotar arqueiros inimigos libera ao conquistar a patente de CAPITAO (100)."}
	if delegation_done_this_cycle:
		return {"ok": false, "msg": "Bento ja executou uma tarefa delegada antes desta marcha."}
	if bento_status == "ferido":
		return {"ok": false, "msg": "Bento esta ferido! Use 'Revisao do Medico' no preparo para trata-lo antes de delegar."}

	var chance := float(get_bento_success_chance()) / 100.0
	var roll := force_roll if force_roll >= 0.0 else randf()
	delegation_done_this_cycle = true
	bento_exp += 1

	var success := roll <= chance
	if success:
		match task_id:
			"scout_vau":
				delegation_result = {
					"status": "sucesso",
					"task_id": task_id,
					"bonus_id": "extra_impetus_morale",
					"summary": "SUCESSO: Bento mapeou as linhas inimigas (+10% Moral inicial e +15 Impeto extra).",
				}
			"sabotage_archers":
				delegation_result = {
					"status": "sucesso",
					"task_id": task_id,
					"bonus_id": "enemy_archers_sabotaged",
					"summary": "SUCESSO: Tenente Bento sabotou as flechas inimigas (-30% dano de flechas rivais e +12 Impeto inicial).",
				}
			_:
				delegation_result = {
					"status": "sucesso",
					"task_id": "supply_run",
					"bonus_id": "extra_medic_or_hp",
					"summary": "SUCESSO: Bento garantiu ataduras e ranco reforco (+1 Carga do Medico extra na proxima marcha).",
				}
	else:
		delegation_result = {
			"status": "falha",
			"task_id": task_id,
			"bonus_id": "minor_morale_penalty",
			"summary": "TROPECO NA PATRULHA: Bento se atrasou sob chuva (-5% Moral inicial), mas ganhou experiencia (Nv.%d)." % bento_exp,
		}

	save_to_disk()
	return {"ok": true, "success": success, "result": delegation_result}


func apply_battle_result(result_type: String, summary: Dictionary, hero_mastery: Dictionary) -> Dictionary:
	battles_played += 1
	last_battle_result = result_type
	last_battle_summary = summary.duplicate(true)

	# Sincroniza a Maestria ganha na batalha (sempre preservando o maior valor)
	for k in ["sword_shield", "halberd", "greatsword"]:
		weapon_mastery[k] = maxf(float(weapon_mastery.get(k, 0.0)), float(hero_mastery.get(k, 0.0)))

	total_kills += int(summary.get("kills", 0))
	total_parries += int(summary.get("parries", 0))
	total_ripostes += int(summary.get("ripostes", 0))

	var base_fame := int(summary.get("fama_ganha", 0))
	var fame_gain := base_fame
	if fame_gain > 0 and has_perk("inst_veterans"):
		fame_gain = int(round(float(fame_gain) * 1.20))
	fame += fame_gain

	var battle_id := str(summary.get("battle_id", selected_battle))
	if not battle_statuses.has(battle_id):
		battle_id = "1.1"
	var prev_act := get_current_act()
	var battle_data := StoryData.get_battle(battle_id)
	var target_rank := str(battle_data.get("promotion_target", "cabo"))
	var target_order := StoryData.get_rank_order(target_rank)
	var cur_order := get_rank_order()

	var promoted_now := false
	var is_victory := result_type in ["promoted", "cabo_distinction", "distinction", "basic_victory"]

	if result_type == "promoted":
		battles_won += 1
		battle_statuses[battle_id] = "promovido"
		# Sobe 1 degrau por vez ate o teto da batalha (nunca pula estranhamente, sempre recompensa merito)
		if cur_order < target_order:
			rank_id = StoryData.get_next_rank_id(rank_id)
			promoted_now = true
			bento_exp += 1
	elif result_type == "cabo_distinction" or result_type == "distinction":
		battles_won += 1
		cabo_distinctions += 1
		if battle_id == "1.2":
			battle_statuses[battle_id] = "destaque_cabo"
		else:
			battle_statuses[battle_id] = "promovido"
	elif result_type == "basic_victory":
		battles_won += 1
		if get_battle_status(battle_id) == "pendente":
			battle_statuses[battle_id] = "basica"

	if is_victory and battle_id == "3.1":
		campaign_completed = true

	_sync_legacy_battle_fields()

	# Seleciona automaticamente a proxima batalha desbloqueada apos vitoria
	if is_victory:
		var idx := StoryData.BATTLE_ORDER.find(battle_id)
		if idx >= 0 and idx + 1 < StoryData.BATTLE_ORDER.size():
			var next_bid := StoryData.BATTLE_ORDER[idx + 1]
			if is_battle_unlocked(next_bid):
				selected_battle = next_bid
		elif battle_id == "3.1":
			selected_battle = "3.1"

	# Consequencia real dos oficiais no acampamento (GDD 6.1)
	if result_type != "defeat" and battle_id == "1.1":
		if bool(summary.get("sergeant_alive", false)):
			sergeant_status = "salvo"
		else:
			sergeant_status = "caido"
	elif result_type != "defeat" and sergeant_status != "caido":
		if summary.has("sergeant_alive") and not bool(summary.get("sergeant_alive", true)):
			sergeant_status = "caido"
	if not bool(summary.get("bento_alive", true)):
		bento_status = "ferido"
	else:
		bento_status = "saudavel"

	# Consome os preparos usados nesta batalha e abre novo ciclo no acampamento
	prep_done_this_cycle = false
	active_prep = ""
	delegation_done_this_cycle = false
	delegation_result = {}

	_sync_command_points()
	var new_act := get_current_act()
	save_to_disk()
	return {
		"promoted_now": promoted_now,
		"new_rank_id": rank_id,
		"fame_total": fame,
		"fame_gain": fame_gain,
		"rank_title": get_rank_title(),
		"command_points_available": get_available_command_points(),
		"next_battle_id": selected_battle,
		"campaign_completed": campaign_completed,
		"unlocked_act": new_act if new_act > prev_act else 0,
	}


func get_battle_bonuses() -> Dictionary:
	var extra_medic := 0
	var bonus_morale := get_fame_aura_morale_bonus()
	var bonus_impetus := 0.0
	var bonus_stamina := 0.0
	var ally_hp_mult := 1.0
	var charge_damage_mult := 1.0
	var flank_damage_mult := 1.0
	var melee_damage_mult := 1.0
	var impetus_gain_mult := 1.0
	var arrow_defense_mod := 0.0
	var move_speed_mult := 1.0
	var enemy_archers_sabotaged := false
	var start_formation := ""
	var notes: Array[String] = []

	if get_fame_aura_morale_bonus() > 0.0:
		notes.append("Aura de Fama (+%d%% Moral)" % int(get_fame_aura_morale_bonus()))

	match active_prep:
		"weapon_spar":
			bonus_stamina += 15.0
			bonus_impetus += 25.0
			notes.append("Treino (+15 Folego · +25 Impeto)")
		"medic_kit":
			extra_medic += 1
			notes.append("Bolsa Medica (+1 Carga)")
		"morale_drill":
			bonus_morale += 14.0
			ally_hp_mult += 0.18
			notes.append("Prelecao (+14% Moral · +18% Vida Aliados)")

	if not delegation_result.is_empty():
		var bid := str(delegation_result.get("bonus_id", ""))
		if bid == "extra_impetus_morale":
			bonus_morale += 10.0
			bonus_impetus += 15.0
			notes.append("Batedor Bento (+10% Moral · +15 Impeto)")
		elif bid == "extra_medic_or_hp":
			extra_medic += 1
			notes.append("Suprimento Bento (+1 Carga Medica)")
		elif bid == "enemy_archers_sabotaged":
			enemy_archers_sabotaged = true
			arrow_defense_mod += 0.30
			bonus_impetus += 12.0
			notes.append("Sabotagem Bento (-30% Flechas · +12 Impeto)")
		elif bid == "minor_morale_penalty":
			bonus_morale -= 5.0
			notes.append("Atraso na Patrulha (-5% Moral)")

	# Talento T1/T2/T3: Estrategista & Instintivo
	if has_perk("strat_officers"):
		ally_hp_mult += 0.12
		notes.append("Treino de Oficiais (+12% Vida Esquadrao)")
	if has_perk("strat_maneuver"):
		notes.append("Manobra Coordenada (Formacao da -25% Dano 3s e +20 Folego)")
	if has_perk("strat_eye_plus"):
		notes.append("Mapas de Fronteira (+1 Carga Olhar [V] · +2.5s)")
	if has_perk("strat_supreme"):
		notes.append("SUPREMA ESTRATEGISTA: Leitura de Brecha (+28% Critico por 10s)")

	if has_perk("inst_veterans"):
		bonus_morale += 10.0
		notes.append("Ima de Veteranos (+10% Moral · +20% Fama)")
	if has_perk("inst_march"):
		notes.append("Marcha Bruta (-50% Lentidao em Lama/Rio/Mata)")
	if has_perk("inst_fury"):
		melee_damage_mult += 0.12
		impetus_gain_mult += 0.25
		notes.append("Furia do Front (+12% Dano · +25% Impeto)")
	if has_perk("inst_supreme"):
		notes.append("SUPREMA INSTINTIVA: Grito da Virada ([R] Cura +25% & Aura +28% Dano)")

	# Plano Pre-Batalha (Mesa Tatica — ativo a partir de Capitao 100)
	var plan_active := is_capitao_or_higher()
	if plan_active:
		match pre_battle_plan:
			"vanguarda":
				start_formation = "wedge"
				bonus_impetus += 18.0
				charge_damage_mult += 0.12
				arrow_defense_mod -= 0.08
				notes.append("Plano: Vanguarda (+18 Impeto · +12% Carga · -8% Flechas)")
			"muralha":
				start_formation = "shieldwall"
				ally_hp_mult += 0.22
				move_speed_mult -= 0.05
				if specialization == "strategist" or get_branch_perk_count("strategist") > 0:
					extra_medic += 1
					notes.append("Plano: Muralha (+22% Vida · +1 Carga Medica Estrategista)")
				else:
					notes.append("Plano: Muralha (+22% Vida · -5% Vel.)")
			"flanco_bento":
				start_formation = "pincer"
				flank_damage_mult += 0.25
				bonus_morale += 10.0
				notes.append("Plano: Flanco de Bento (+25% Dano Flanco · +10% Moral)")

	# Cargas e duracao do Olhar de General [V]
	var ro := get_rank_order()
	var eye_charges := 0
	if ro >= 3:
		eye_charges = 4
	elif ro == 2:
		eye_charges = 3
	elif ro == 1:
		eye_charges = 2
	if has_perk("strat_eye_plus") and eye_charges > 0:
		eye_charges += 1

	var eye_duration := 5.5
	if has_perk("strat_supreme"):
		eye_duration = 11.0
	elif has_perk("strat_eye_plus"):
		eye_duration += 2.5

	return {
		"rank_id": rank_id,
		"rank_order": ro,
		"rank_title": get_rank_title(),
		"rank_short": get_rank_short(),
		"is_capitao_or_higher": is_capitao_or_higher(),
		"is_coronel_or_higher": is_coronel_or_higher(),
		"is_general": is_general(),
		"has_horse": has_horse(),
		"elite_reinforcements": is_coronel_or_higher(),
		"fame": fame,
		"extra_medic_charges": extra_medic,
		"bonus_morale": bonus_morale,
		"bonus_impetus": bonus_impetus,
		"bonus_stamina": bonus_stamina,
		"ally_hp_mult": ally_hp_mult,
		"melee_damage_mult": melee_damage_mult,
		"impetus_gain_mult": impetus_gain_mult,
		"charge_damage_mult": charge_damage_mult,
		"flank_damage_mult": flank_damage_mult,
		"arrow_defense_mod": arrow_defense_mod,
		"enemy_archers_sabotaged": enemy_archers_sabotaged,
		"move_speed_mult": move_speed_mult,
		"terrain_slow_mult": 0.50 if has_perk("inst_march") else 1.0,
		"fame_gain_mult": 1.20 if has_perk("inst_veterans") else 1.0,
		"tactical_eye_charges": eye_charges,
		"tactical_eye_duration": eye_duration,
		"tactical_eye_reveals_all": has_perk("strat_supreme"),
		"tactical_eye_mark_crit_mult": 0.28 if has_perk("strat_supreme") else 0.0,
		"tactical_eye_mark_duration": 10.0 if has_perk("strat_supreme") else 0.0,
		"formation_swap_dr": 0.25 if has_perk("strat_maneuver") else 0.0,
		"formation_swap_dr_duration": 3.0 if has_perk("strat_maneuver") else 0.0,
		"formation_swap_stamina_refund": 20.0 if has_perk("strat_maneuver") else 0.0,
		"warcry_supreme": has_perk("inst_supreme"),
		"warcry_heal_ratio": 0.25 if has_perk("inst_supreme") else 0.0,
		"warcry_aura_dmg_mult": 0.28 if has_perk("inst_supreme") else 0.0,
		"warcry_aura_speed_mult": 0.15 if has_perk("inst_supreme") else 0.0,
		"warcry_aura_duration": 8.0 if has_perk("inst_supreme") else 0.0,
		"pre_battle_plan": pre_battle_plan,
		"pre_battle_plan_active": plan_active,
		"start_formation": start_formation,
		"specialization": specialization,
		"unlocked_perks": unlocked_perks.duplicate(),
		"bento_wounded": (bento_status == "ferido"),
		"sergeant_alive_camp": (sergeant_status != "caido"),
		"cabo_distinctions": cabo_distinctions,
		"notes": notes,
	}


func get_officer_dialogue(officer_id: String) -> Dictionary:
	return StoryData.get_officer_dialogue(officer_id, self)


func to_dict() -> Dictionary:
	_sync_legacy_battle_fields()
	_sync_command_points()
	return {
		"version": SAVE_VERSION,
		"rank_id": rank_id,
		"fame": fame,
		"weapon_style": weapon_style,
		"difficulty_mode": difficulty_mode,
		"weapon_mastery": weapon_mastery.duplicate(true),
		"sergeant_status": sergeant_status,
		"bento_status": bento_status,
		"bento_exp": bento_exp,
		"battle_statuses": battle_statuses.duplicate(true),
		"battle_1_1_status": battle_1_1_status,
		"battle_1_2_status": battle_1_2_status,
		"selected_battle": selected_battle,
		"campaign_completed": campaign_completed,
		"prologue_seen": prologue_seen,
		"command_points_earned": command_points_earned,
		"unlocked_perks": unlocked_perks.duplicate(),
		"specialization": specialization,
		"pre_battle_plan": pre_battle_plan,
		"cabo_distinctions": cabo_distinctions,
		"battles_played": battles_played,
		"battles_won": battles_won,
		"total_kills": total_kills,
		"total_parries": total_parries,
		"total_ripostes": total_ripostes,
		"last_battle_result": last_battle_result,
		"last_battle_summary": last_battle_summary.duplicate(true),
		"prep_done_this_cycle": prep_done_this_cycle,
		"active_prep": active_prep,
		"delegation_done_this_cycle": delegation_done_this_cycle,
		"delegation_result": delegation_result.duplicate(true),
		"settings": settings.duplicate(true),
	}


func save_to_disk() -> bool:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		push_warning("Nao foi possivel salvar progresso em: " + save_path)
		return false
	var payload := JSON.stringify(to_dict(), "\t")
	f.store_string(payload)
	f.close()
	has_saved_progress = true
	var t := Time.get_time_dict_from_system()
	last_saved_text = "Salvo %02d:%02d" % [int(t["hour"]), int(t["minute"])]
	return true


func load_from_disk() -> bool:
	if not FileAccess.file_exists(save_path):
		has_saved_progress = false
		return false
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return false
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed

	rank_id = str(d.get("rank_id", "recruta"))
	if rank_id not in StoryData.RANK_ORDER:
		rank_id = "recruta"
	fame = maxi(0, int(d.get("fame", 0)))
	weapon_style = str(d.get("weapon_style", "sword_shield"))
	if weapon_style not in ["sword_shield", "halberd", "greatsword"]:
		weapon_style = "sword_shield"
	difficulty_mode = str(d.get("difficulty_mode", "padrao"))
	if difficulty_mode not in ["padrao", "veterano"]:
		difficulty_mode = "padrao"

	var wm: Variant = d.get("weapon_mastery", {})
	if wm is Dictionary:
		for k in ["sword_shield", "halberd", "greatsword"]:
			weapon_mastery[k] = maxf(0.0, float(wm.get(k, 0.0)))

	sergeant_status = str(d.get("sergeant_status", "ativo"))
	bento_status = str(d.get("bento_status", "saudavel"))
	bento_exp = maxi(1, int(d.get("bento_exp", 1)))

	# Migracao suave v1 -> v2 para battle_statuses
	battle_statuses = {
		"1.1": str(d.get("battle_1_1_status", "pendente")),
		"1.2": str(d.get("battle_1_2_status", "pendente")),
		"1.3": "pendente",
		"2.1": "pendente",
		"2.2": "pendente",
		"2.3": "pendente",
		"3.1": "pendente",
	}
	var bs: Variant = d.get("battle_statuses", {})
	if bs is Dictionary:
		for bid in StoryData.BATTLE_ORDER:
			if bs.has(bid):
				battle_statuses[bid] = str(bs.get(bid, "pendente"))
	_sync_legacy_battle_fields()

	campaign_completed = bool(d.get("campaign_completed", is_battle_won("3.1")))
	prologue_seen = bool(d.get("prologue_seen", battles_played > 0))

	selected_battle = str(d.get("selected_battle", get_next_recommended_battle()))
	if selected_battle not in StoryData.BATTLE_ORDER or not is_battle_unlocked(selected_battle):
		selected_battle = get_next_recommended_battle()

	# Arvore de Comando & Plano Pre-Batalha (defaults seguros ao migrar v1)
	unlocked_perks = []
	var up: Variant = d.get("unlocked_perks", [])
	if up is Array:
		for raw_pid in up:
			var pid := str(raw_pid)
			if StoryData.COMMAND_PERKS.has(pid) and not unlocked_perks.has(pid):
				unlocked_perks.append(pid)

	specialization = str(d.get("specialization", ""))
	if specialization not in ["", "strategist", "instinctive"]:
		specialization = ""
	if unlocked_perks.has("strat_supreme"):
		specialization = "strategist"
	elif unlocked_perks.has("inst_supreme"):
		specialization = "instinctive"

	pre_battle_plan = str(d.get("pre_battle_plan", "vanguarda"))
	if not StoryData.PRE_BATTLE_PLANS.has(pre_battle_plan):
		pre_battle_plan = "vanguarda"

	cabo_distinctions = maxi(0, int(d.get("cabo_distinctions", 0)))
	battles_played = maxi(0, int(d.get("battles_played", 0)))
	battles_won = maxi(0, int(d.get("battles_won", 0)))
	total_kills = maxi(0, int(d.get("total_kills", 0)))
	total_parries = maxi(0, int(d.get("total_parries", 0)))
	total_ripostes = maxi(0, int(d.get("total_ripostes", 0)))
	last_battle_result = str(d.get("last_battle_result", ""))
	var lbs: Variant = d.get("last_battle_summary", {})
	last_battle_summary = lbs.duplicate(true) if (lbs is Dictionary) else {}

	prep_done_this_cycle = bool(d.get("prep_done_this_cycle", false))
	active_prep = str(d.get("active_prep", ""))
	delegation_done_this_cycle = bool(d.get("delegation_done_this_cycle", false))
	var dres: Variant = d.get("delegation_result", {})
	delegation_result = dres.duplicate(true) if (dres is Dictionary) else {}

	var st: Variant = d.get("settings", {})
	if st is Dictionary:
		settings["volume"] = clampf(float(st.get("volume", 0.85)), 0.0, 1.0)
		settings["muted"] = bool(st.get("muted", false))
		settings["cam_speed"] = clampf(float(st.get("cam_speed", 1.0)), 0.4, 2.5)
		settings["greybox"] = bool(st.get("greybox", false))

	_sync_command_points()
	has_saved_progress = true
	last_saved_text = "Progresso carregado"
	return true


func delete_save() -> void:
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	has_saved_progress = false

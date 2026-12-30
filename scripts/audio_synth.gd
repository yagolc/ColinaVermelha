class_name WarAudioSynth
extends Node

## Sintetizador fisico multicamadas em GDScript (AudioStreamWAV na memoria).
## Usa ruido filtrado passa-baixa/passa-banda e parciais metalicos inarmonicos reais
## (barra de aco: 1.0, 2.756, 5.404, 8.933) para cortes no ar, choques de lamina,
## estalos de madeira/escudo, abates secos e tambores organicos.

const MIX_RATE := 22050

var muted := false
var master_volume := 0.85
var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var drum_timer := 0.0
var drum_step := 0
var rain_timer := 0.0
var battle_active := false
var combat_intensity := 0.0
var rain_active := false


func _ready() -> void:
	for i in range(24):
		var p := AudioStreamPlayer.new()
		p.volume_db = -7.0
		add_child(p)
		players.append(p)
	_generate_all_sounds()


func _process(delta: float) -> void:
	if muted or not battle_active:
		return

	var intensity := clampf(combat_intensity, 0.0, 1.0)
	drum_timer -= delta
	if drum_timer <= 0.0:
		drum_step += 1
		var base_interval := lerpf(1.85, 0.88, intensity)
		var is_accent := intensity > 0.65 and (drum_step % 4 == 0)
		drum_timer = base_interval * (0.68 if is_accent else 1.0)
		var drum_vol := lerpf(-18.5, -13.0, intensity) + (1.4 if is_accent else 0.0)
		var drum_pitch := lerpf(0.98, 0.86, intensity) * randf_range(0.95, 1.05)
		play_sfx("drum", drum_vol, drum_pitch)

	if rain_active:
		rain_timer -= delta
		if rain_timer <= 0.0:
			rain_timer = randf_range(0.24, 0.36)
			play_sfx("rain_tick", -22.0, randf_range(0.88, 1.15))


func set_muted(val: bool) -> void:
	muted = val


func set_master_volume(val: float) -> void:
	master_volume = clampf(val, 0.0, 1.0)


func set_combat_intensity(val: float) -> void:
	combat_intensity = clampf(val, 0.0, 1.0)


func set_rain_active(val: bool) -> void:
	rain_active = val
	if not rain_active:
		rain_timer = 0.0


func play_sfx(sfx_name: String, vol_db := -7.0, pitch := 1.0) -> void:
	if muted or master_volume <= 0.01 or not streams.has(sfx_name) or not is_inside_tree():
		return
	var scaled_db := vol_db + linear_to_db(master_volume)
	for p in players:
		if not p.playing:
			p.stream = streams[sfx_name]
			p.volume_db = scaled_db
			p.pitch_scale = pitch
			p.play()
			return
	var fallback := players[0]
	fallback.stream = streams[sfx_name]
	fallback.volume_db = scaled_db
	fallback.pitch_scale = pitch
	fallback.play()


func _generate_all_sounds() -> void:
	# Corte leve no ar: ruido filtrado com varredura rapida + leve silvo metalico
	streams["slash"] = _make_filtered_wave(0.15, func(t: float, d: float, lp: float, bp: float, _hp: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0)) * pow(1.0 - t / d, 0.9)
		var whoosh := bp * 1.45 + lp * 0.55
		var air_tone := sin(TAU * lerpf(540.0, 210.0, t / d) * t) * 0.14
		return (whoosh + air_tone) * env * 0.85
	, 1100.0, 2600.0)

	# Corte pesado no ar: varredura grave encorpada com peso de lamina longa
	streams["heavy_slash"] = _make_filtered_wave(0.25, func(t: float, d: float, lp: float, bp: float, _hp: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0)) * pow(1.0 - t / d, 0.75)
		var whoosh := lp * 1.35 + bp * 0.95
		var sub := sin(TAU * lerpf(210.0, 68.0, t / d) * t) * 0.28
		return (whoosh + sub) * env * 0.95
	, 580.0, 1450.0)

	# Impacto seco na armadura/carne: punch sub-grave + estalo de couro + leve raspo de malha
	streams["hit"] = _make_filtered_wave(0.17, func(t: float, d: float, lp: float, bp: float, hp: float) -> float:
		var punch_env := exp(-t * 28.0)
		var punch := sin(TAU * lerpf(155.0, 44.0, clampf(t / 0.09, 0.0, 1.0)) * t) * punch_env * 0.88
		var meat_snap := (lp * 0.9 + bp * 0.75) * exp(-t * 24.0)
		var chain := _steel_bar(t, 760.0) * exp(-t * 42.0) * 0.22 + hp * exp(-t * 55.0) * 0.25
		return clampf((punch + meat_snap + chain) * (1.0 - t / d * 0.25), -1.0, 1.0)
	, 720.0, 1950.0)

	# Impacto pesado: sub-grave profundo + estalo brutal + ressonancia metalica
	streams["heavy_hit"] = _make_filtered_wave(0.28, func(t: float, _d: float, lp: float, bp: float, hp: float) -> float:
		var boom := sin(TAU * lerpf(128.0, 34.0, clampf(t / 0.14, 0.0, 1.0)) * t) * exp(-t * 15.0) * 0.96
		var crunch := (lp * 1.1 + bp * 0.95) * exp(-t * 18.0)
		var steel := _steel_bar(t, 640.0) * exp(-t * 26.0) * 0.34 + hp * exp(-t * 36.0) * 0.30
		return clampf(boom + crunch + steel, -1.0, 1.0)
	, 620.0, 1700.0)

	# Abate seco e satisfatorio (confirmacao de morte limpa)
	streams["kill_confirm"] = _make_filtered_wave(0.22, func(t: float, _d: float, lp: float, bp: float, _hp: float) -> float:
		var thud := sin(TAU * lerpf(110.0, 36.0, clampf(t / 0.11, 0.0, 1.0)) * t) * exp(-t * 19.0) * 0.85
		var slice := (bp * 1.1 + lp * 0.6) * exp(-t * 22.0)
		var glint := _steel_bar(t, 920.0) * exp(-t * 28.0) * 0.28
		return clampf(thud + slice + glint, -1.0, 1.0)
	, 540.0, 2100.0)

	# Bloqueio em escudo/aco: estalo de madeira/ferro + leve zumbido metalico curto
	streams["block"] = _make_filtered_wave(0.18, func(t: float, _d: float, lp: float, bp: float, hp: float) -> float:
		var wood := sin(TAU * lerpf(240.0, 96.0, clampf(t / 0.05, 0.0, 1.0)) * t) * exp(-t * 34.0) * 0.58
		var iron := _steel_bar(t, 580.0) * exp(-t * 24.0) * 0.52
		var spark := (bp * 0.75 + hp * 0.55) * exp(-t * 48.0)
		return clampf(wood + iron + spark + lp * exp(-t * 36.0) * 0.4, -1.0, 1.0)
	, 600.0, 2300.0)

	# PARRY PERFEITO: CLANG de aco real com parciais inarmonicos + transiente seco!
	streams["parry"] = _make_filtered_wave(0.46, func(t: float, _d: float, _lp: float, bp: float, hp: float) -> float:
		var impact := sin(TAU * lerpf(260.0, 62.0, clampf(t / 0.04, 0.0, 1.0)) * t) * exp(-t * 42.0) * 0.55
		var clang_a := _steel_bar(t, 980.0) * exp(-t * 8.5) * 0.62
		var clang_b := _steel_bar(t, 1460.0) * exp(-t * 11.5) * 0.42
		var clash := (bp * 0.9 + hp * 0.95) * exp(-t * 58.0)
		return clampf(impact + clang_a + clang_b + clash, -1.0, 1.0)
	, 800.0, 3200.0)

	# CONTRA-ATAQUE / EXECUCAO: sub-impacto de cinema + corte metalico longo!
	streams["riposte"] = _make_filtered_wave(0.44, func(t: float, _d: float, lp: float, bp: float, hp: float) -> float:
		var sub := sin(TAU * lerpf(145.0, 32.0, clampf(t / 0.16, 0.0, 1.0)) * t) * exp(-t * 11.0) * 0.92
		var steel := _steel_bar(t, 820.0) * exp(-t * 12.0) * 0.46
		var rip := (lp * 0.9 + bp * 1.1 + hp * 0.6) * exp(-t * 20.0)
		return clampf(sub + steel + rip, -1.0, 1.0)
	, 680.0, 2400.0)

	# QUEBRA DE GUARDA / ESCUDO ESTILHACANDO: estalos multiplos de madeira + choque seco!
	streams["guard_break"] = _make_filtered_wave(0.34, func(t: float, _d: float, lp: float, bp: float, hp: float) -> float:
		var thump := sin(TAU * lerpf(160.0, 42.0, clampf(t / 0.10, 0.0, 1.0)) * t) * exp(-t * 18.0) * 0.80
		var crack1 := exp(-absf(t - 0.012) * 140.0)
		var crack2 := exp(-absf(t - 0.052) * 115.0) * 0.82
		var crack3 := exp(-absf(t - 0.098) * 105.0) * 0.65
		var splinters := (bp * 1.25 + hp * 0.75) * (crack1 + crack2 + crack3)
		var body := lp * exp(-t * 16.0) * 0.75
		return clampf(thump + splinters + body, -1.0, 1.0)
	, 520.0, 1550.0)

	streams["charge_ready"] = _make_filtered_wave(0.20, func(t: float, d: float, _lp: float, _bp: float, _hp: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0))
		return _steel_bar(t, 720.0) * env * 0.42
	, 900.0, 2200.0)

	streams["skill"] = _make_filtered_wave(0.36, func(t: float, _d: float, lp: float, bp: float, hp: float) -> float:
		var boom := sin(TAU * lerpf(170.0, 40.0, clampf(t / 0.18, 0.0, 1.0)) * t) * exp(-t * 12.0) * 0.85
		var sweep := (lp * 1.0 + bp * 1.15) * exp(-t * 14.0)
		var edge := _steel_bar(t, 680.0) * exp(-t * 16.0) * 0.36 + hp * exp(-t * 32.0) * 0.25
		return clampf(boom + sweep + edge, -1.0, 1.0)
	, 620.0, 1900.0)

	streams["horn"] = _make_wave(0.52, func(t: float, d: float) -> float:
		var att := clampf(t / 0.06, 0.0, 1.0)
		var rel := clampf((d - t) / 0.16, 0.0, 1.0)
		var f := 196.0 if t < 0.18 else 261.63
		var vib := sin(TAU * 4.5 * t) * 1.2
		var b := sin(TAU * (f + vib) * t) * 0.48 + sin(TAU * (f + vib) * 2.0 * t) * 0.28 + sin(TAU * (f + vib) * 3.0 * t) * 0.16
		return b * att * rel * 0.68
	)

	streams["duel_horn"] = _make_wave(0.76, func(t: float, d: float) -> float:
		var att := clampf(t / 0.07, 0.0, 1.0)
		var rel := clampf((d - t) / 0.24, 0.0, 1.0)
		var f := 164.81 if t < 0.28 else 220.0
		var vib := sin(TAU * 4.8 * t) * 1.1
		var b := sin(TAU * (f + vib) * t) * 0.50 + sin(TAU * (f + vib) * 2.0 * t) * 0.28 + sin(TAU * (f + vib) * 3.0 * t) * 0.16
		return b * att * rel * 0.78
	)

	streams["arrows"] = _make_filtered_wave(0.32, func(t: float, d: float, _lp: float, bp: float, hp: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0))
		var zip := sin(TAU * lerpf(1150.0, 420.0, t / d) * t) * 0.16
		return (bp * 0.85 + hp * 0.45 + zip) * env * 0.62
	, 900.0, 2900.0)

	# Tambor de pele grave e organico (menos seco/eletronico)
	streams["drum"] = _make_filtered_wave(0.36, func(t: float, _d: float, lp: float, _bp: float, _hp: float) -> float:
		var f := lerpf(88.0, 42.0, clampf(t / 0.16, 0.0, 1.0))
		var skin := sin(TAU * f * t) * exp(-t * 9.5) * 0.82
		var beater := lp * exp(-t * 44.0) * 0.45
		return clampf(skin + beater, -1.0, 1.0)
	, 240.0, 750.0)

	streams["medic"] = _make_wave(0.42, func(t: float, d: float) -> float:
		var env := sin(PI * t / d)
		var note := 329.63 if t < 0.20 else 440.0
		return (sin(TAU * note * t) * 0.50 + sin(TAU * note * 1.5 * t) * 0.26) * env * 0.56
	)

	streams["morale"] = _make_wave(0.58, func(t: float, d: float) -> float:
		var att := clampf(t / 0.04, 0.0, 1.0)
		var rel := clampf((d - t) / 0.22, 0.0, 1.0)
		var note := 261.63
		if t > 0.32:
			note = 392.0
		elif t > 0.16:
			note = 329.63
		return (sin(TAU * note * t) * 0.48 + sin(TAU * note * 2.0 * t) * 0.26 + sin(TAU * note * 1.5 * t) * 0.16) * att * rel * 0.65
	)

	streams["dash"] = _make_filtered_wave(0.16, func(t: float, d: float, lp: float, bp: float, _hp: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0)) * pow(1.0 - t / d, 0.8)
		return (lp * 0.95 + bp * 0.85) * env * 0.72
	, 520.0, 1400.0)

	streams["ui_click"] = _make_filtered_wave(0.06, func(t: float, _d: float, _lp: float, bp: float, _hp: float) -> float:
		return (sin(TAU * 460.0 * t) * 0.36 + bp * 0.55) * exp(-t * 58.0) * 0.55
	, 700.0, 2100.0)

	streams["ui_equip"] = _make_filtered_wave(0.22, func(t: float, _d: float, _lp: float, bp: float, _hp: float) -> float:
		var ring := _steel_bar(t, 860.0) * exp(-t * 16.0) * 0.52
		var sheath := bp * exp(-t * 24.0) * 0.48
		return clampf(ring + sheath, -1.0, 1.0)
	, 800.0, 2400.0)

	streams["horse_mount"] = _make_wave(0.48, func(t: float, d: float) -> float:
		var out := 0.0
		if t < 0.16:
			var thump_env := pow(1.0 - t / 0.16, 2.0)
			var thump_f := lerpf(145.0, 50.0, t / 0.16)
			out += (sin(TAU * thump_f * t) * 0.65 + randf_range(-0.35, 0.35) * 0.30) * thump_env * 0.78
		if t >= 0.07 and t < 0.26:
			var lt := t - 0.07
			out += _steel_bar(lt, 1280.0) * exp(-lt * 24.0) * 0.55
		if t >= 0.16:
			var nt := t - 0.16
			var nd := d - 0.16
			var n_env := sin(PI * clampf(nt / nd, 0.0, 1.0)) * pow(1.0 - nt / nd, 0.7)
			var nf := lerpf(540.0, 320.0, nt / nd) + sin(TAU * 22.0 * nt) * 30.0
			var neigh := sin(TAU * nf * nt) * 0.32 + sin(TAU * nf * 2.02 * nt) * 0.16 + randf_range(-0.3, 0.3) * 0.24
			out += neigh * n_env * 0.65
		return out
	)

	streams["horse_hoof"] = _make_filtered_wave(0.18, func(t: float, _d: float, lp: float, bp: float, _hp: float) -> float:
		var b1 := exp(-t * 42.0) * (sin(TAU * lerpf(170.0, 62.0, clampf(t / 0.07, 0.0, 1.0)) * t) * 0.65 + lp * 0.55 + bp * 0.30)
		var b2 := 0.0
		if t >= 0.075:
			var t2 := t - 0.075
			b2 = exp(-t2 * 45.0) * (sin(TAU * lerpf(195.0, 72.0, clampf(t2 / 0.06, 0.0, 1.0)) * t2) * 0.52 + lp * 0.45) * 0.72
		return clampf((b1 + b2) * 0.80, -1.0, 1.0)
	, 480.0, 1400.0)

	streams["fort_horn"] = _make_wave(1.05, func(t: float, d: float) -> float:
		var att := clampf(t / 0.11, 0.0, 1.0)
		var rel := clampf((d - t) / 0.30, 0.0, 1.0)
		var base_f := 110.0 if t < 0.34 else 146.83
		var vib := sin(TAU * 5.2 * t) * 1.4
		var f := base_f + vib
		var brass := (
			sin(TAU * f * t) * 0.46
			+ sin(TAU * f * 2.0 * t) * 0.28
			+ sin(TAU * f * 3.0 * t) * 0.16
			+ sin(TAU * f * 4.0 * t) * 0.08
		)
		return brass * att * rel * 0.86
	)

	streams["victory_fanfare"] = _make_wave(1.25, func(t: float, d: float) -> float:
		var att := clampf(t / 0.04, 0.0, 1.0)
		var rel := clampf((d - t) / 0.28, 0.0, 1.0)
		var sig := 0.0
		if t < 0.21:
			var f1 := 293.66
			sig = sin(TAU * f1 * t) * 0.55 + sin(TAU * f1 * 2.0 * t) * 0.28 + sin(TAU * f1 * 3.0 * t) * 0.12
		elif t < 0.42:
			var f2 := 369.99
			sig = sin(TAU * f2 * t) * 0.55 + sin(TAU * f2 * 2.0 * t) * 0.28 + sin(TAU * f2 * 3.0 * t) * 0.12
		elif t < 0.64:
			var f3 := 440.0
			sig = sin(TAU * f3 * t) * 0.55 + sin(TAU * f3 * 2.0 * t) * 0.28 + sin(TAU * f3 * 3.0 * t) * 0.12
		else:
			var c_att := clampf((t - 0.64) / 0.05, 0.0, 1.0)
			sig = (
				sin(TAU * 293.66 * t) * 0.30
				+ sin(TAU * 369.99 * t) * 0.24
				+ sin(TAU * 440.0 * t) * 0.26
				+ sin(TAU * 587.33 * t) * 0.28
				+ sin(TAU * 880.0 * t) * 0.10
			) * c_att
		return sig * att * rel * 0.78
	)

	streams["warcry_supreme"] = _make_filtered_wave(0.92, func(t: float, d: float, lp: float, bp: float, _hp: float) -> float:
		var boom := sin(TAU * lerpf(118.0, 36.0, clampf(t / 0.42, 0.0, 1.0)) * t) * exp(-t * 7.5) * 0.72
		var att := clampf(t / 0.08, 0.0, 1.0)
		var rel := clampf((d - t) / 0.26, 0.0, 1.0)
		var growl := 0.78 + 0.22 * sin(TAU * 28.0 * t)
		var sf := lerpf(210.0, 138.0, t / d)
		var roar := (sin(TAU * sf * t) * 0.42 + sin(TAU * sf * 2.0 * t) * 0.24 + lp * 0.42 + bp * 0.32) * growl * att * rel * 0.76
		return clampf(boom + roar, -1.0, 1.0)
	, 480.0, 1500.0)

	streams["shield_wall"] = _make_filtered_wave(0.34, func(t: float, _d: float, lp: float, bp: float, _hp: float) -> float:
		var out := 0.0
		var hits := [0.0, 0.065, 0.135]
		var pitches := [1.0, 1.12, 0.92]
		for i in range(hits.size()):
			var ht := t - float(hits[i])
			if ht >= 0.0:
				var p := float(pitches[i])
				var wood := sin(TAU * 245.0 * p * ht) * exp(-ht * 32.0) * 0.48
				var iron := _steel_bar(ht, 720.0 * p) * exp(-ht * 26.0) * 0.38
				var clack := (lp * 0.45 + bp * 0.65) * exp(-ht * 48.0)
				out += (wood + iron + clack) * (0.85 if i == 0 else 0.72)
		return clampf(out * 0.85, -1.0, 1.0)
	, 580.0, 1850.0)

	streams["wagon_burn"] = _make_filtered_wave(0.68, func(t: float, d: float, lp: float, bp: float, hp: float) -> float:
		var env := clampf(t / 0.06, 0.0, 1.0) * pow(1.0 - t / d, 1.15)
		var roar := (sin(TAU * lerpf(92.0, 56.0, t / d) * t) * 0.36 + lp * 0.85) * env
		var crackle := 0.0
		var snaps := [0.05, 0.14, 0.23, 0.35, 0.48, 0.56]
		for snap_t in snaps:
			var dt := absf(t - float(snap_t))
			if dt < 0.025:
				crackle += (bp + hp) * exp(-dt * 120.0) * 0.65
		return clampf((roar + crackle) * 0.88, -1.0, 1.0)
	, 420.0, 1750.0)

	streams["rain_tick"] = _make_filtered_wave(0.32, func(t: float, d: float, _lp: float, bp: float, hp: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0))
		return (bp * 0.45 + hp * 0.45) * env * 0.45
	, 900.0, 3400.0)

	streams["boss_sting"] = _make_wave(1.35, func(t: float, d: float) -> float:
		var boom_env := pow(maxf(0.0, 1.0 - t / 0.62), 2.1)
		var boom_f := lerpf(92.0, 34.0, clampf(t / 0.62, 0.0, 1.0))
		var boom := sin(TAU * boom_f * t) * boom_env * 0.82
		var att := clampf(t / 0.09, 0.0, 1.0)
		var rel := clampf((d - t) / 0.42, 0.0, 1.0)
		var brass := (
			sin(TAU * 98.0 * t) * 0.40
			+ sin(TAU * 146.83 * t) * 0.30
			+ sin(TAU * 196.0 * t) * 0.22
			+ sin(TAU * 233.08 * t) * 0.14
		) * att * rel * 0.72
		var steel := _steel_bar(t, 1120.0) * exp(-t * 10.0) * 0.34 if t < 0.45 else 0.0
		return clampf(boom + brass + steel, -1.0, 1.0)
	)


func _steel_bar(t: float, f0: float) -> float:
	# Modos inarmonicos fisicos de barra de aco real (sem soar como apito puro)
	return (
		sin(TAU * f0 * t) * 0.42
		+ sin(TAU * f0 * 2.756 * t) * 0.28 * exp(-t * 4.5)
		+ sin(TAU * f0 * 5.404 * t) * 0.18 * exp(-t * 9.0)
		+ sin(TAU * f0 * 8.933 * t) * 0.12 * exp(-t * 15.0)
	)


func _make_filtered_wave(duration: float, sample_fn: Callable, lp_hz: float, bp_hz: float) -> AudioStreamWAV:
	var count := int(duration * float(MIX_RATE))
	var data := PackedByteArray()
	data.resize(count * 2)
	var dt := 1.0 / float(MIX_RATE)
	var a_lp := clampf((TAU * lp_hz * dt) / (1.0 + TAU * lp_hz * dt), 0.01, 0.98)
	var a_bp := clampf((TAU * bp_hz * dt) / (1.0 + TAU * bp_hz * dt), 0.01, 0.98)
	var y_lp := 0.0
	var y_bp_hi := 0.0
	var y_bp_lo := 0.0
	for i in range(count):
		var t := float(i) * dt
		var n := randf_range(-1.0, 1.0)
		y_lp += a_lp * (n - y_lp)
		y_bp_hi += a_bp * (n - y_bp_hi)
		y_bp_lo += a_lp * (y_bp_hi - y_bp_lo)
		var bp := y_bp_hi - y_bp_lo
		var hp := n - y_bp_hi
		var s := clampf(float(sample_fn.call(t, duration, y_lp, bp, hp)), -1.0, 1.0)
		var v := int(round(s * 32767.0))
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_wave(duration: float, sample_fn: Callable) -> AudioStreamWAV:
	var count := int(duration * float(MIX_RATE))
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(MIX_RATE)
		var s := clampf(float(sample_fn.call(t, duration)), -1.0, 1.0)
		var v := int(round(s * 32767.0))
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav

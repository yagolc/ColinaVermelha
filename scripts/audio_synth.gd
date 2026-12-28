class_name WarAudioSynth
extends Node

## Sintetizador procedural leve em GDScript (AudioStreamWAV na memoria).
## Inclui sons metalicos de Parry perfeito, Riposte, Ataque Forte, Quebra de Postura/Escudo,
## Skills, Tambores dinamicos de guerra, Trombetas, Cavalaria, Muralha de Escudos,
## Fanfarra de Vitoria, Grito Supremo, Fogo em Carrocas e chuva ambiente opcional.

const MIX_RATE := 22050

var muted := false
var master_volume := 0.85
var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var drum_timer := 0.0
var drum_step := 0
var rain_timer := 0.0
var battle_active := false
var combat_intensity := 0.0 # 0.0 (marcha) ate 1.0 (duelo / choque climatico)
var rain_active := false


func _ready() -> void:
	for i in range(20):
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
		var base_interval := lerpf(1.56, 0.74, intensity)
		# Acentuacao ritmica em combates intensos (batida dupla de guerra)
		var is_accent := intensity > 0.62 and (drum_step % 4 == 0)
		drum_timer = base_interval * (0.62 if is_accent else 1.0)
		var drum_vol := lerpf(-15.0, -9.5, intensity) + (1.5 if is_accent else 0.0)
		var drum_pitch := lerpf(1.0, 0.88, intensity) * randf_range(0.94, 1.06)
		play_sfx("drum", drum_vol, drum_pitch)

	if rain_active:
		rain_timer -= delta
		if rain_timer <= 0.0:
			rain_timer = randf_range(0.24, 0.36)
			play_sfx("rain_tick", -21.0, randf_range(0.88, 1.15))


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
	streams["slash"] = _make_wave(0.14, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 2.0)
		var freq := lerpf(620.0, 160.0, t / d)
		return (sin(TAU * freq * t) * 0.45 + randf_range(-0.6, 0.6) * 0.55) * env * 0.7
	)
	streams["heavy_slash"] = _make_wave(0.24, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.7)
		var freq := lerpf(320.0, 74.0, t / d)
		return (sin(TAU * freq * t) * 0.62 + sin(TAU * freq * 1.5 * t) * 0.25 + randf_range(-0.6, 0.6) * 0.45) * env * 0.88
	)
	streams["hit"] = _make_wave(0.16, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 2.3)
		var freq := lerpf(210.0, 58.0, t / d)
		return (sin(TAU * freq * t) * 0.75 + randf_range(-0.4, 0.4) * 0.35) * env * 0.85
	)
	streams["heavy_hit"] = _make_wave(0.26, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.8)
		var freq := lerpf(165.0, 42.0, t / d)
		var crunch := randf_range(-0.6, 0.6) * exp(-t * 18.0)
		return (sin(TAU * freq * t) * 0.78 + crunch * 0.55) * env * 0.95
	)
	streams["block"] = _make_wave(0.16, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 2.0)
		return (sin(TAU * 360.0 * t) * 0.55 + sin(TAU * 540.0 * t) * 0.35) * env * 0.65
	)
	streams["parry"] = _make_wave(0.36, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.45)
		var ring := sin(TAU * 1320.0 * t) * 0.45 + sin(TAU * 1980.0 * t) * 0.32 + sin(TAU * 2640.0 * t) * 0.22
		var clang := randf_range(-0.55, 0.55) * exp(-t * 28.0)
		return (ring + clang) * env * 0.90
	)
	streams["riposte"] = _make_wave(0.38, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.4)
		var f := lerpf(920.0, 140.0, t / d)
		var ring := sin(TAU * 1560.0 * t) * 0.32 * exp(-t * 9.0)
		var punch := sin(TAU * f * t) * 0.60 + randf_range(-0.5, 0.5) * exp(-t * 22.0) * 0.45
		return (ring + punch) * env * 0.94
	)
	streams["guard_break"] = _make_wave(0.30, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.6)
		var f := lerpf(480.0, 88.0, t / d)
		var shatter := randf_range(-0.8, 0.8) * exp(-t * 14.0)
		return (sin(TAU * f * t) * 0.55 + shatter * 0.65) * env * 0.90
	)
	streams["charge_ready"] = _make_wave(0.18, func(t: float, d: float) -> float:
		var env := sin(PI * t / d)
		var f := lerpf(480.0, 740.0, t / d)
		return (sin(TAU * f * t) * 0.5 + sin(TAU * f * 1.5 * t) * 0.28) * env * 0.55
	)
	streams["skill"] = _make_wave(0.34, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.7)
		var f := lerpf(420.0, 90.0, t / d)
		return (sin(TAU * f * t) * 0.65 + sin(TAU * f * 2.0 * t) * 0.25 + randf_range(-0.5, 0.5) * 0.35) * env * 0.9
	)
	streams["horn"] = _make_wave(0.48, func(t: float, d: float) -> float:
		var att := clampf(t / 0.05, 0.0, 1.0)
		var rel := clampf((d - t) / 0.14, 0.0, 1.0)
		var f := 220.0 if t < 0.17 else 293.66
		return (sin(TAU * f * t) * 0.55 + sin(TAU * f * 2.0 * t) * 0.28 + sin(TAU * f * 3.0 * t) * 0.14) * att * rel * 0.68
	)
	streams["duel_horn"] = _make_wave(0.72, func(t: float, d: float) -> float:
		var att := clampf(t / 0.06, 0.0, 1.0)
		var rel := clampf((d - t) / 0.22, 0.0, 1.0)
		var f := 185.0 if t < 0.26 else 246.94
		return (sin(TAU * f * t) * 0.58 + sin(TAU * f * 2.0 * t) * 0.26 + sin(TAU * f * 3.0 * t) * 0.16) * att * rel * 0.78
	)
	streams["arrows"] = _make_wave(0.35, func(t: float, d: float) -> float:
		var env := sin(PI * t / d)
		var whistle := sin(TAU * lerpf(980.0, 400.0, t / d) * t) * 0.22
		return (randf_range(-0.7, 0.7) * 0.45 + whistle) * env * 0.55
	)
	streams["drum"] = _make_wave(0.32, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 2.5)
		var f := lerpf(96.0, 44.0, t / d)
		return sin(TAU * f * t) * env * 0.85
	)
	streams["medic"] = _make_wave(0.45, func(t: float, d: float) -> float:
		var env := sin(PI * t / d)
		var note := 330.0 if t < 0.22 else 440.0
		return (sin(TAU * note * t) * 0.55 + sin(TAU * note * 1.5 * t) * 0.3) * env * 0.6
	)
	streams["morale"] = _make_wave(0.58, func(t: float, d: float) -> float:
		var att := clampf(t / 0.04, 0.0, 1.0)
		var rel := clampf((d - t) / 0.2, 0.0, 1.0)
		var note := 261.63
		if t > 0.32:
			note = 392.0
		elif t > 0.16:
			note = 329.63
		return (sin(TAU * note * t) * 0.5 + sin(TAU * note * 2.0 * t) * 0.3 + sin(TAU * note * 1.5 * t) * 0.18) * att * rel * 0.68
	)
	streams["dash"] = _make_wave(0.14, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.6)
		return (randf_range(-0.6, 0.6) * 0.6 + sin(TAU * lerpf(320.0, 120.0, t / d) * t) * 0.35) * env * 0.6
	)
	streams["ui_click"] = _make_wave(0.08, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 2.2)
		return (sin(TAU * 520.0 * t) * 0.5 + sin(TAU * 780.0 * t) * 0.3) * env * 0.45
	)
	streams["ui_equip"] = _make_wave(0.22, func(t: float, d: float) -> float:
		var env := pow(1.0 - t / d, 1.7)
		var ring := sin(TAU * 880.0 * t) * 0.42 + sin(TAU * 1320.0 * t) * 0.28 + randf_range(-0.3, 0.3) * exp(-t * 22.0)
		return ring * env * 0.58
	)

	# --- Novos sons medievais expandidos (Atos I-III, Cavalaria, Especializacoes) ---
	streams["horse_mount"] = _make_wave(0.48, func(t: float, d: float) -> float:
		var out := 0.0
		# Impacto de couro da sela (0.00 - 0.15s)
		if t < 0.16:
			var thump_env := pow(1.0 - t / 0.16, 2.0)
			var thump_f := lerpf(150.0, 52.0, t / 0.16)
			out += (sin(TAU * thump_f * t) * 0.68 + randf_range(-0.35, 0.35) * 0.32) * thump_env * 0.78
		# Tinido metalico do estribo (0.07 - 0.24s)
		if t >= 0.07 and t < 0.26:
			var lt := t - 0.07
			var clink_env := exp(-lt * 24.0)
			out += (sin(TAU * 1480.0 * lt) * 0.42 + sin(TAU * 2240.0 * lt) * 0.28) * clink_env * 0.65
		# Bufo/relincho breve do cavalo de guerra (0.16 - 0.48s)
		if t >= 0.16:
			var nt := t - 0.16
			var nd := d - 0.16
			var n_env := sin(PI * clampf(nt / nd, 0.0, 1.0)) * pow(1.0 - nt / nd, 0.7)
			var nf := lerpf(560.0, 340.0, nt / nd) + sin(TAU * 22.0 * nt) * 32.0
			var neigh := sin(TAU * nf * nt) * 0.34 + sin(TAU * nf * 2.02 * nt) * 0.18 + randf_range(-0.35, 0.35) * 0.28
			out += neigh * n_env * 0.68
		return out
	)

	streams["horse_hoof"] = _make_wave(0.18, func(t: float, _d: float) -> float:
		var beat1 := exp(-t * 36.0) * (sin(TAU * lerpf(185.0, 68.0, clampf(t / 0.08, 0.0, 1.0)) * t) * 0.7 + randf_range(-0.5, 0.5) * 0.35)
		var beat2 := 0.0
		if t >= 0.075:
			var t2 := t - 0.075
			beat2 = exp(-t2 * 40.0) * (sin(TAU * lerpf(210.0, 76.0, clampf(t2 / 0.07, 0.0, 1.0)) * t2) * 0.55 + randf_range(-0.45, 0.45) * 0.3) * 0.72
		return (beat1 + beat2) * 0.80
	)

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
		return brass * att * rel * 0.88
	)

	streams["victory_fanfare"] = _make_wave(1.25, func(t: float, d: float) -> float:
		var att := clampf(t / 0.04, 0.0, 1.0)
		var rel := clampf((d - t) / 0.28, 0.0, 1.0)
		var sig := 0.0
		if t < 0.21:
			var f1 := 293.66 # D4
			sig = sin(TAU * f1 * t) * 0.55 + sin(TAU * f1 * 2.0 * t) * 0.28 + sin(TAU * f1 * 3.0 * t) * 0.12
		elif t < 0.42:
			var f2 := 369.99 # F#4
			sig = sin(TAU * f2 * t) * 0.55 + sin(TAU * f2 * 2.0 * t) * 0.28 + sin(TAU * f2 * 3.0 * t) * 0.12
		elif t < 0.64:
			var f3 := 440.0 # A4
			sig = sin(TAU * f3 * t) * 0.55 + sin(TAU * f3 * 2.0 * t) * 0.28 + sin(TAU * f3 * 3.0 * t) * 0.12
		else:
			# Acorde triunfante em Re Maior (D4 + F#4 + A4 + D5)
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

	streams["warcry_supreme"] = _make_wave(0.92, func(t: float, d: float) -> float:
		var drum_env := pow(maxf(0.0, 1.0 - t / 0.42), 2.2)
		var drum_f := lerpf(118.0, 38.0, clampf(t / 0.42, 0.0, 1.0))
		var boom := sin(TAU * drum_f * t) * drum_env * 0.72

		var att := clampf(t / 0.08, 0.0, 1.0)
		var rel := clampf((d - t) / 0.26, 0.0, 1.0)
		var growl := 0.78 + 0.22 * sin(TAU * 28.0 * t)
		var shout_f := lerpf(215.0, 142.0, t / d)
		var roar := (
			sin(TAU * shout_f * t) * 0.44
			+ sin(TAU * shout_f * 2.0 * t) * 0.26
			+ sin(TAU * shout_f * 3.08 * t) * 0.15
			+ randf_range(-0.55, 0.55) * 0.26
		) * growl * att * rel * 0.76
		return clampf(boom + roar, -1.0, 1.0)
	)

	streams["shield_wall"] = _make_wave(0.34, func(t: float, _d: float) -> float:
		var out := 0.0
		var hits := [0.0, 0.065, 0.135]
		var pitches := [1.0, 1.12, 0.92]
		for i in range(hits.size()):
			var ht := t - float(hits[i])
			if ht >= 0.0:
				var p := float(pitches[i])
				var wood := sin(TAU * 265.0 * p * ht) * exp(-ht * 32.0) * 0.52
				var iron := (sin(TAU * 940.0 * p * ht) * 0.30 + sin(TAU * 1410.0 * p * ht) * 0.18) * exp(-ht * 24.0)
				var clack := randf_range(-0.65, 0.65) * exp(-ht * 48.0) * 0.42
				out += (wood + iron + clack) * (0.85 if i == 0 else 0.72)
		return clampf(out * 0.85, -1.0, 1.0)
	)

	streams["wagon_burn"] = _make_wave(0.68, func(t: float, d: float) -> float:
		var env := clampf(t / 0.06, 0.0, 1.0) * pow(1.0 - t / d, 1.15)
		var roar := (sin(TAU * lerpf(92.0, 56.0, t / d) * t) * 0.42 + randf_range(-0.65, 0.65) * 0.46) * env
		var crackle := 0.0
		var snaps := [0.05, 0.14, 0.23, 0.35, 0.48, 0.56]
		for snap_t in snaps:
			var dt := absf(t - float(snap_t))
			if dt < 0.025:
				crackle += randf_range(-0.9, 0.9) * exp(-dt * 120.0) * 0.58
		return clampf((roar + crackle) * 0.88, -1.0, 1.0)
	)

	streams["rain_tick"] = _make_wave(0.32, func(t: float, d: float) -> float:
		var env := sin(PI * clampf(t / d, 0.0, 1.0))
		var hiss := randf_range(-0.45, 0.45) * 0.55
		var drop := sin(TAU * 1680.0 * t) * exp(-absf(t - 0.12) * 85.0) * 0.18
		return (hiss + drop) * env * 0.42
	)

	# Impacto cinematografico grave + metais de entrada de chefe!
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
		var steel := 0.0
		if t < 0.32:
			steel = (sin(TAU * 1640.0 * t) * 0.26 + sin(TAU * 2460.0 * t) * 0.16) * exp(-t * 14.0)
		return clampf(boom + brass + steel, -1.0, 1.0)
	)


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

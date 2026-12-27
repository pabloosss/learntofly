extends RefCounted

## Wygenerowane próbki są wspólne dla wszystkich ekranów. Pętle dźwiękowe
## żyją tylko podczas lotu, krótkie efekty kończą się samodzielnie.
const MOTOR_PITCH = [1.0, .88, 1.48, 1.13]
var noises = {}
var air_noise: AudioStreamPlayer
var motor_noise: AudioStreamPlayer

func start_loops(parent: Node, has_motor: bool) -> void:
	air_noise = _flight_loop(parent, "wind")
	if has_motor:
		motor_noise = _flight_loop(parent, "motor")

func pause_loops(paused: bool) -> void:
	for loop in [air_noise, motor_noise]:
		if is_instance_valid(loop):
			loop.stream_paused = paused

func stop_loops() -> void:
	for loop in [air_noise,motor_noise]:
		if is_instance_valid(loop):
			loop.stop()
			loop.queue_free()
	air_noise=null
	motor_noise=null

func update_loops(sim, dt: float) -> void:
	if is_instance_valid(air_noise):
		var airspeed=Vector2(sim.f.vx,sim.f.vy).length()
		# Wiatr buduje się już na papierze. Przy rosnącym kącie natarcia
		# dochodzi krótki szum, który gaśnie wraz z odzyskaniem prędkości.
		var gust=clampf((airspeed-2.0)/74.0,0.0,1.0)
		var dive=smoothstep(1.2,25,-sim.f.vy)
		var slip=angle_difference(sim.f.angle,atan2(sim.f.vy,sim.f.vx))
		var buffet=smoothstep(.19,1.1,absf(slip))*smoothstep(3,14,airspeed) if sim.f.ramp>=1 else 0.0
		var db=lerpf(-37.0,-14.5,pow(gust,.37))+2.6*dive+3.0*buffet
		if sim.f.over or sim.sliding or sim.submerged:db=-63.0
		var pitch=.68+.78*sqrt(gust)+.13*dive-.10*buffet
		air_noise.volume_db = lerpf(air_noise.volume_db,db,1.0-exp(-dt*6.0))
		air_noise.pitch_scale = lerpf(air_noise.pitch_scale,pitch,1.0-exp(-dt*7))
		if is_instance_valid(motor_noise):
			var active=sim.f.boost and not sim.f.over and not sim.submerged
			var base=MOTOR_PITCH[sim.f.mode]
			motor_noise.pitch_scale=base+.23*gust
			motor_noise.volume_db=lerpf(motor_noise.volume_db,-12.0 if active else -70.0,1.0-exp(-dt*(49 if active else 68)))

# Podmuch o zmiennej głośności i wysokości, bez próbek zewnętrznych.
func _flight_loop(parent: Node, kind: String) -> AudioStreamPlayer:
	if not noises.has(kind):
		var wave=AudioStreamWAV.new()
		wave.mix_rate=16000
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wave.loop_end=32000
		var samples=PackedByteArray()
		samples.resize(wave.loop_end*2)
		var rng=RandomNumberGenerator.new()
		rng.seed=177 if kind=="wind" else 927
		var low=0.0
		var band=0.0
		for i in range(wave.loop_end):
			band=lerpf(band,rng.randf_range(-1,1),0.17)
			low=lerpf(low,band,0.034)
			var value=band-low
			if kind=="motor":
				# Równy szum dyszy, bez cyklicznego włączania nowej próbki.
				var t=float(i)/wave.mix_rate
				var rotor=sin(TAU*74*t+.20*sin(TAU*7*t))
				value=.87*band+.63*low+.13*rotor+.037*sin(TAU*147*t)
			samples.encode_s16(i*2,clampi(int(23100*value),-32767,32767))
		# Złączenie końca i początku szumu bez okresowego zaniku.
		var overlap=322
		for i in overlap:
			var j=wave.loop_end-overlap+i
			var blend=smoothstep(0,overlap-1,i)
			samples.encode_s16(2*j,roundi(lerpf(samples.decode_s16(2*j),samples.decode_s16(2*i),blend)))
		wave.loop_begin=overlap
		wave.data=samples
		noises[kind]=wave
	var loop=AudioStreamPlayer.new()
	loop.bus=&"Flight"
	loop.stream=noises[kind]
	loop.volume_db=-70
	parent.add_child(loop)
	loop.play()
	return loop

func play(parent: Node, kind: String) -> void:
	if not noises.has(kind):
		var params={"click":[0.055,660,0.11],"land":[0.30,102,0.34],"water":[0.42,210,0.84],"smack":[0.33,86,0.63],"win":[0.48,340,0.03],"start":[0.19,184,0.14],"buy":[0.12,825,0.07]}[kind]
		var clip=AudioStreamWAV.new()
		clip.mix_rate=22050
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		var samples=int(params[0]*22050)
		var bytes=PackedByteArray()
		bytes.resize(samples*2)
		var rand=RandomNumberGenerator.new()
		rand.seed=48
		var phase=0.0
		for i in range(samples):
			var t=float(i)/samples
			phase+=TAU*params[1]*(1+1.5*t if kind in ["win","buy","start"] else 1-0.8*t)/22050.0
			var wave=lerpf(sin(phase),rand.randf_range(-1,1),params[2])
			bytes.encode_s16(i*2,int(11600*wave*pow(1.0-t,1.9)*minf(1.0,i/60.0)))
		clip.data=bytes
		noises[kind]=clip
	var a=AudioStreamPlayer.new()
	parent.add_child(a)
	a.bus=&"Effects"
	a.stream=noises[kind]
	a.finished.connect(a.queue_free)
	a.play()

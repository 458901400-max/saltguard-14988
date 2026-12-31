extends Node
## Offline game effects. All samples are generated here from a fixed local
## noise source and decaying impact models. No recorded audio or music.
signal played(kind: String, clip: AudioStreamWAV)
const RATE := 24000
const LENGTHS := {
    "switch":0.065, "reject":0.135, "raise":0.25, "lower":0.15,
    "shield":0.30, "strike":0.23, "seal":0.31, "spring":0.36,
    "cell":0.30, "ore":0.20, "shop":0.23, "gate":0.47,
    "won":0.60, "lost":0.47, "sealed":0.37
}
var muted := false
var audible := DisplayServer.get_name()!="headless"
var bank := {}
var channels: Array[AudioStreamPlayer] = []
var cursor := 0
var last := ""
var count := 0

func _ready():
    for i in range(4):
        var player := AudioStreamPlayer.new()
        player.volume_db = -4.0
        add_child(player)
        channels.append(player)
    for k in LENGTHS:
        bank[k] = make_clip(k)

func set_mute(value: bool):
    muted=value
    if value:
        for player in channels: player.stop()

func play_fx(kind: String):
    if muted or not bank.has(kind): return
    var clip: AudioStreamWAV = bank[kind]
    # Headless evaluators can validate samples and cues without queuing
    # playback objects on a dummy mixer that might exit in the same frame.
    if audible:
        var player: AudioStreamPlayer = channels[cursor]
        cursor=(cursor+1)%channels.size()
        player.stop()
        player.stream=clip
        player.play()
    last=kind
    count+=1
    played.emit(kind,clip)

func _exit_tree():
    for channel in channels:
        channel.stop()
        channel.stream=null

static func impact(t: float,f: float,damping: float,sweep: float=0.0) -> float:
    if t<0: return 0.0
    return sin(TAU*t*(f+sweep*t*.5))*exp(-damping*t)*minf(1.0,t*1350)

static func make_clip(kind: String) -> AudioStreamWAV:
    var rng := RandomNumberGenerator.new()
    rng.seed=81083+LENGTHS.keys().find(kind)*311
    var samples := roundi(RATE*LENGTHS[kind])
    var data := PackedByteArray()
    data.resize(2*samples)
    var soft := 0.0
    var bass := 0.0
    var sweep := 0.0
    for i in range(samples):
        var t := float(i)/RATE
        var noise := rng.randf_range(-1.0,1.0)
        soft+=.41*(noise-soft)
        bass+=.074*(noise-bass)
        var grit := soft-bass
        var v := 0.0
        match kind:
            "switch": v=.32*impact(t,518,82,-2100)+.58*grit*exp(-112*t)
            "reject": v=.6*impact(t,144,30,-345)+.47*impact(t-.045,113,42)+.30*grit*exp(-52*t)
            "raise","lower":
                var u := t/float(LENGTHS[kind])
                var p := u if kind=="raise" else 1.0-u
                sweep+=TAU*(260+1040*p*p)/RATE
                v=sin(PI*u)*(.54*grit+.14*sin(sweep)+.38*bass)
                v+=.19*impact(t,2042,22)
            "shield":
                v=.70*impact(t,236,24,-195)+.30*impact(t,1223,15)+.15*impact(t,2792,22)
                v+=.98*grit*exp(-32*t)
            "strike":
                v=.8*grit*exp(-26*t)+1.05*bass*exp(-21*t)+.88*impact(t-.018,154,23,-445)
                v+=.35*impact(t-.022,297,50,-812)
            "seal":
                v=.52*impact(t,270,22,-133)+.24*impact(t,1693,14)+.13*impact(t,2485,23)
                v+=.6*grit*exp(-48*t)
            "cell","spring":
                var f := 470.0 if kind=="cell" else 337.0
                v=.33*impact(t,f,22,2580)+.24*impact(t-.053,f*1.41,34,4530)
                v+=.55*bass*sin(PI*t/LENGTHS[kind])+.14*impact(t-.119,f*.81,21,1270)
            "ore","shop":
                v=.46*impact(t,788,40,-172)+.20*impact(t,1931,36)+.60*grit*exp(-50*t)
                if kind=="shop": v+=.30*impact(t-.062,1217,37)+.18*impact(t-.062,2263,29)
            "gate","won","lost","sealed":
                v=1.8*bass*exp(-8*t)+.88*impact(t,116,10,-136)+.57*grit*exp(-28*t)
                if kind=="won":
                    v+=.27*impact(t-.06,1039,9)+.12*impact(t-.064,2536,10)
                    v+=.43*grit*exp(-46*absf(t-.12))+.28*grit*exp(-64*absf(t-.22))
                elif kind=="lost": v+=.47*impact(t-.107,94,11,-140)
                elif kind=="sealed": v+=.79*impact(t-.079,193,20,-393)+.6*bass*exp(-25*absf(t-.08))
                else: v+=.58*impact(t-.084,176,17,-198)
        # Taper both ends. Four voices mixed together still have headroom.
        var ramp := minf(1.0,minf(float(i)/32.0,(samples-1-i)/480.0))
        data.encode_s16(2*i,roundi(tanh(v*1.32)*10500.0*ramp))
    var sample := AudioStreamWAV.new()
    sample.format=AudioStreamWAV.FORMAT_16_BITS
    sample.mix_rate=RATE
    sample.stereo=false
    sample.data=data
    return sample

extends "res://verify.gd"
## Regression tests for optional features of the reference project only.
## Other answers should be judged using the interface in brief.md.
var entered := 0

func _initialize():
    exercise.call_deferred()

func tap(code):
    for down in [true,false]:
        var event := InputEventKey.new()
        event.keycode=code
        event.pressed=down
        root.push_input(event,true)

func point(x: int,y: int):
    var motion := InputEventMouseMotion.new()
    motion.position=Vector2(x,y)
    root.push_input(motion,true)

func click(x: int,y: int):
    point(x,y)
    for down in [true,false]:
        var button := InputEventMouseButton.new()
        button.position=Vector2(x,y)
        button.button_index=MOUSE_BUTTON_LEFT
        button.pressed=down
        root.push_input(button,true)

func practice():
    stage.clear_run(17)
    tap(KEY_1)
    tap(KEY_SPACE)
    var snapshot:=pack_run(stage.s)
    var planned: bool=stage.ward
    var origin: Array=stage.s.grid.duplicate(true)
    var before: int=stage.trail.size()
    tap(KEY_G)
    var sandbox=stage.lesson
    check(sandbox!=null and sandbox.sample!=stage.s and sandbox.step==0,"G opens a separate practice run")
    tap(KEY_2)
    check(sandbox.step==0 and sandbox.sample.col==0 and sandbox.feedback=="shield","Practice cannot advance out of order")
    tap(KEY_SPACE)
    tap(KEY_1)
    check(sandbox.sample.hp==10 and sandbox.sample.power==0 and sandbox.sample.marks==1,"Practice uses the live ward and seal rules")
    tap(KEY_3)
    check(sandbox.feedback=="lane" and sandbox.sample.col==1,"Practice explains invalid jumps")
    tap(KEY_2)
    check(sandbox.sample.gems==2 and sandbox.sample.hp==7,"Practice trades health for ore")
    tap(KEY_2)
    check(sandbox.step==4 and sandbox.sample.history=="1*22" and sandbox.sample.hp==10 and sandbox.sample.gems==0,"Practice ends at the shop")
    tap(KEY_ENTER)
    check(stage.lesson==null and pack_run(stage.s)==snapshot and stage.s.grid==origin and stage.ward==planned and stage.trail.size()==before,"Closing practice restores the ongoing run including its ward")
    tap(KEY_R)
    click(131,847)
    for i in range(4): click(920,695)
    check(stage.lesson!=null and stage.lesson.step==4 and stage.s.col==0,"All four practice steps work by mouse")
    click(573,696)
    check(stage.lesson.step==0 and stage.lesson.sample.col==0,"Retry affects practice only")
    click(1160,149)
    check(stage.lesson==null and stage.s.col==0,"Close button exits practice")
    tap(KEY_H)
    click(380,748)
    check(not stage.tips and stage.lesson!=null,"Field guide links to practice")
    tap(KEY_ESCAPE)
    tap(KEY_R)

func sound_and_motion():
    var ok := true
    var highest := 0
    var sampled := 0
    var fingerprints := {}
    for name in stage.sound.bank:
        var clip: AudioStreamWAV=stage.sound.bank[name]
        var b := clip.data
        var peak:=0
        for i in range(0,b.size(),2): peak=maxi(peak,absi(b.decode_s16(i)))
        highest=maxi(highest,peak)
        sampled+=int(b.size()/2.0)
        fingerprints[hash(b)]=true
        ok=ok and b.size()>100 and b.decode_s16(0)==0 and b.decode_s16(b.size()-2)==0 and peak>100 and peak<=10500
        ok=ok and clip.mix_rate==24000 and not clip.stereo and clip.format==AudioStreamWAV.FORMAT_16_BITS
    print("PCM cues=",fingerprints.size()," samples=",sampled," peak=",highest)
    check(ok and fingerprints.size()==15,"15 non-silent distinct mono effects with tapered endpoints")
    tap(KEY_M)
    var before: int=stage.sound.count
    tap(KEY_2)
    tap(KEY_R)
    check(stage.sound.muted and stage.sound.count==before,"Mute suppresses cues on moves and retry")
    click(1140,44)
    check(not stage.sound.muted and stage.sound.last=="switch","Speaker button unmutes")
    tap(KEY_SPACE)
    tap(KEY_3)
    check(stage.sound.last=="reject" and stage.ward,"Invalid choice leaves ward intact and signals rejection")
    tap(KEY_1)
    check(stage.sound.last=="shield" and stage.encounter.shielded,"Ward produces shield feedback")
    tap(KEY_R)
    tap(KEY_2)
    check(stage.sound.last=="strike" and stage.encounter.hp_change==-2,"Unguarded hit is distinct")
    tap(KEY_H)
    click(940,745)
    check(not stage.motion and stage.tips,"Reduced motion from guide")
    tap(KEY_ESCAPE)
    tap(KEY_R)
    tap(KEY_2)
    check(not stage.motion and stage.s.hp==8 and stage.s.gems==1,"Reduced motion preserves rules")
    tap(KEY_V)
    tap(KEY_R)
    check(stage.motion and not stage.sound.muted,"Preferences survive retry")

func keyboard():
    stage.clear_run(17)
    tap(KEY_UP)
    check(stage.pointed_lane()==0 and stage.s.col==0,"Arrow can preview without moving")
    tap(KEY_ENTER)
    check(stage.s.history=="1" and stage.focus_lane==-1,"Enter accepts one focused room")
    tap(KEY_ENTER)
    check(stage.s.col==1,"Second Enter is inert after a move")
    tap(KEY_UP)
    tap(KEY_ENTER)
    check(stage.s.col==1 and stage.warning=="lane","Focused skip is rejected")
    tap(KEY_ESCAPE)
    check(stage.focus_lane==-1 and stage.warning=="","Escape cancels the focus")
    tap(KEY_R)
    point(200,602)
    check(stage.pointed_lane()==2,"Mouse can take over keyboard preview")
    tap(KEY_R)
    tap(KEY_KP_2)
    check(stage.s.history=="2","Numeric keypad remains available")

func play_witness(k: int,answer,mouse: bool) -> bool:
    var expected=Mine.new(k)
    var sequence: String=answer.history
    var i := 0
    for turn in range(15):
        var lane:=int(sequence[i])-1
        i+=1
        var use_ward: bool=i<sequence.length() and sequence[i]=="*"
        if use_ward:
            i+=1
            if mouse: click(138,742)
            else: tap(KEY_SPACE)
        if mouse: click(222+263*(turn%5),421+94*lane)
        else: tap(KEY_1+lane)
        expected.commit(lane,use_ward)
        entered+=1
        if pack_run(stage.s)!=pack_run(expected) or stage.trail.size()!=turn+2:
            print("INPUT DIVERGENCE seed=",k," step=",turn+1," mouse=",mouse," choice=",lane+1," ward=",use_ward," observed=",pack_run(stage.s))
            return false
    return stage.s.status=="won" and pack_run(answer)==pack_run(stage.s)

func matrix():
    # The driver selects seed 1 once. Subsequent runs use N and R via input events.
    stage.clear_run(1)
    if not stage.sound.muted: tap(KEY_M)
    var typed := 0
    var clicked := 0
    var all_views := true
    for k in range(1,65):
        visited.clear()
        var solution=solve(Mine.new(k))
        if solution==null or stage.s.run_seed!=k: break
        if play_witness(k,solution,false): typed+=1
        else: break
        tap(KEY_T)
        for j in range(15,-1,-1):
            var snap=stage.shown()
            if snap.col!=j or stage.depth(snap)!=int(maxi(0,j-1)/5.0): all_views=false
            tap(KEY_LEFT)
        tap(KEY_T)
        tap(KEY_R)
        if play_witness(k,solution,true): clicked+=1
        else: break
        if k<64: tap(KEY_N)
        if k%8==0: await process_frame
    print("Seeds 1-64 / keyboard=",typed," / mouse=",clicked," / step comparisons=",entered)
    check(typed==64 and clicked==64 and entered==1920,"64 keyboard and 64 mouse wins match per-action state")
    check(all_views and typed==64,"64 runs x 16 replay positions use the right floor")
    tap(KEY_T)
    tap(KEY_LEFT)
    tap(KEY_G)
    tap(KEY_SPACE)
    tap(KEY_1)
    tap(KEY_ESCAPE)
    check(stage.review==14 and stage.s.status=="won" and stage.shown().col==14,"Practice preserves terminal replay position")

func exercise():
    stage=load("res://main.tscn").instantiate()
    root.add_child(stage)
    await process_frame
    stage.sound.audible=false
    practice()
    sound_and_motion()
    keyboard()
    await matrix()
    print("EXPERIENCE_FAILURES=",failures)
    quit(0 if failures==0 else 1)

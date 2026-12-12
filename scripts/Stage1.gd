extends Control

@onready var endbuffer: Timer = $endbuffer
@onready var lowhud: Sprite2D = $lowhud
@onready var question_box: TextureRect = $demon/Demons/QuestionBox
@onready var paper: TextureButton = $AnswerBox/Paper
@onready var scissors: TextureButton = $AnswerBox/Scissors
@onready var scorelabel: Label = $Label
@onready var ok: AudioStreamPlayer = $Ok
@onready var good: AudioStreamPlayer = $Good
@onready var bad: AudioStreamPlayer = $Bad
@onready var bar: TextureProgressBar = $HP
@onready var combo_timer: Timer = $ComboTimer
@onready var combo_label: Label = $ComboLabel
@onready var combobar: TextureProgressBar = $ComboLabel/combobar
@onready var heartanim: AnimationPlayer = $heartroot/Heart/heartanim
@onready var hpbaranim: AnimationPlayer = $HP/hpbaranim
@onready var animation_player: AnimationPlayer = $AudioStreamPlayer/AnimationPlayer
@onready var scoreanim: AnimationPlayer = $Label/scoreanim
@onready var comboanim: AnimationPlayer = $ComboLabel/comboanim
@onready var heartrootanim: AnimationPlayer = $heartroot/heartrootanim
@onready var demonanim: AnimationPlayer = $demon/demonanim
@onready var demon: AnimatedSprite2D = $demon
@onready var triangle: Sprite2D = $Triangle
@onready var dialogue: Label = $dialogue
@onready var demontalk: AudioStreamPlayer = $demon/demontalk
@onready var chartanim: AnimationPlayer = $chart/chartanim
@onready var answersanim: AnimationPlayer = $NinePatchRect/answersanim
@onready var music: AudioStreamPlayer = $music
@onready var musicanim: AnimationPlayer = $music/musicanim
@onready var playmusicanim: AnimationPlayer = $playmusic/playmusicanim
@onready var heartroot: Node2D = $heartroot


var question
var score = 0
var hp = 100
var combo_window = true
var pitch = 1
var combo = 0
var low = false
var started = false
var dialnum = 1
var dialdone = false
var lastframechar = 0
var diamult = 1
var movein = true
var dialfin = false

func _ready() -> void:
	musicanim.play("fadein")
	lowhud.modulate = Color(1,1,1,0)
	lowhud.visible = false
	heartroot.visible = false
	bar.visible = false
	demon.play("default")
	demonanim.play("demonidle")
	hpbaranim.play("bar jiggle")
	scoreanim.play("score bob")
	hpbaranim.stop()
	scoreanim.stop()
	combo_timer.start()
	reroll()
	
func _process(delta: float) -> void:
	print(endbuffer.time_left)
	var currentchar = dialogue.visible_characters
	if dialfin == false:
		if currentchar > lastframechar:
			demontalk.pitch_scale = randf_range(1,2)
			demontalk.playing = false
			demontalk.playing = true
	dialogue.visible_ratio += 0.5 * diamult * delta
	if dialfin == false:
		if dialogue.visible_ratio == 1:
			dialdone = true
			triangle.visible = true
		else:
			dialdone = false
			triangle.visible = false
	if Input.is_action_just_pressed("click"):
		if dialdone:
			dialnum += 1
			dialogue.visible_ratio = 0
		if dialdone == false:
			dialdone = true
			dialogue.visible_ratio = 1
	if dialnum == 1:
		dialogue.text = ("Win, and i shall free you.")
	elif dialnum ==2:
		dialogue.text = ("Fail, and remain here for eternity.")
	elif dialnum ==3:
		
		dialogue.text = ("I'll hold out an item")
	elif dialnum ==4:
		dialogue.text = ("And you will have to respond")
	elif dialnum ==5:
		dialogue.text = ("Rock beats Scissors...")
	elif dialnum ==6:
		dialogue.text = ("Paper beats Rock...")
	elif dialnum ==7:
		dialogue.text = ("...and Scissors beats Paper.")
	elif dialnum ==8:
		dialogue.text = ("Watch.")
	elif dialnum ==9:
		diamult = 10
		dialogue.text = ("")
		if movein == true:
			chartanim.play("movein")
			movein = false
	elif dialnum ==10:
		diamult = 1
		if movein == false:
			chartanim.play("moveout")
			movein = true
		dialogue.text = ("Answer faster and be rewarded.")
	elif dialnum ==11:
		dialogue.text = ("Score 3000 points to move on.")
	elif dialnum ==12:
		dialogue.text = ("...")
		if movein == true:
			musicanim.play("fadeout")
			movein = false
	elif dialnum ==13:
		movein = true
		diamult = 4
		dialogue.text = ("Begin.")
	elif dialnum ==14:
		start()
	combobar.value = combo_timer.time_left
	combo_label.text = "x"+str(combo)
	good.pitch_scale = pitch
	if combo < 2:
		combo_label.visible = false
	else: 
		combo_label.visible = true
	if pitch > 2:
		pitch = 2
	if hp > 100:
		hp = 100
	if hp <= 0:
		hp = 0
		lose()
	if hp <= 40:
		if low == false:
			low = true
			lowhp()
		lowhud.modulate = Color(1,1,1,(40-hp)/40)
		heartrootanim.speed_scale = (40-hp)/40
	else:
		low = false
		heartrootanim.stop()
		heartrootanim.play("RESET")
		lowhud.modulate = Color(1,1,1,0)
	bar.value = hp
	if started == true and bar.visible == true:
		hp -= 7.5 * delta
	lastframechar = currentchar
	if score >= 3000:
		roundend()
func reroll():
	scorelabel.text = str(score)
	var atlas_tex = question_box.texture as AtlasTexture
	question = randi_range(1,3)
	if question == 1:
		atlas_tex.region = Rect2(384,0,128,128)
	if question == 2:
		atlas_tex.region = Rect2(128,0,128,128)
	if question == 3:
		atlas_tex.region = Rect2(256,0,128,128)

func success():
	combo += 1
	hp += 20
	pitch += 0.05
	if combo_window == false:
		ok.play()
		score += 100
		hp += 10
	else:
		good.play()
		comboanim.stop()
		comboanim.play("combo up")
		if combo == 10:
			animation_player.play("fire fade in")
		if combo >= 10:
			combo_label.self_modulate = Color(1.0, 0.486, 0.22, 1.0)
			score += 300
		else:
			score += 200

	combo_timer.start()
	combo_window = true
	heartanim.speed_scale = 1
	heartanim.stop()
	hpbaranim.stop()
	scoreanim.stop()
	scoreanim.play("score bob")
	heartanim.play("Heart pump")
	hpbaranim.play("bar jiggle")
	
func fail():
	if combo >= 10:
		animation_player.play("fire fade out")
	combo_label.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	bad.play()
	score /= 2
	hp -= 25
	combo = 0
	pitch = 1
	combo_timer.start()

func _on_rock_pressed() -> void:
	if question == 3:
		success()
	else:
		fail()
	reroll()

func _on_paper_pressed() -> void:
	if question == 1:
		success()
	else:
		fail()
	reroll()
func _on_scissors_pressed() -> void:
	if question == 2:
		success()
	else:
		fail()
	reroll()
func lose():
	pass


func _on_combo_timer_timeout() -> void:
	if combo >= 10:
		animation_player.stop()
		animation_player.play("fire fade out")
	combo_label.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	combo_window = false
	pitch = 1
	combo = 0
	
func lowhp():
	if low == true:
		heartrootanim.stop()
		heartrootanim.play("lowhp")
		
func start():
	triangle.visible = false
	question_box.visible = true
	dialogue.text = ""
	dialfin = true
	started = true
	if movein == true:
		movein = false
		playmusicanim.play("fadein")
		answersanim.play("start")

func roundend():
	if movein == false:
		movein = true
		question_box.visible = false
		combo = 0
		animation_player.play("fire fade out")
		answersanim.play("end")
		playmusicanim.play("fadeout")
		endbuffer.start()


func _on_endbuffer_timeout() -> void:
	get_tree().change_scene_to_file("res://scenes/stage 3.tscn")

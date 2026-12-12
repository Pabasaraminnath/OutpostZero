extends Node2D

@export var enemyTemplate: PackedScene

var spawnTimer = 0.0
var spawnRate = 3.0

var spawnedCount = 0
var waveNum = 1
var isGameOver = false
var soundPlayed = false

var scoreVal = 0
var announceTimer = 0.0

@onready var p = $player
@onready var hpBar = $CanvasLayer/Healthbar
@onready var goScreen = $CanvasLayer/Gameover
@onready var waveLabel = $CanvasLayer/Wavelabel1
@onready var waveAnnounce = $CanvasLayer/WaveAnnounce
@onready var gameOverSound = $gameover
@onready var scoreDisplay = $CanvasLayer/ScoreLabel


func _ready():
	randomize()
	
	goScreen.visible = false
	waveLabel.text = "WAVE 1"
	waveAnnounce.visible = false
	scoreDisplay.text = "SCORE: 0"
	
	updateHealth()
	
	$CanvasLayer/Gameover/RestartButton.pressed.connect(restartGame)


func _process(delta):
	if isGameOver:
		goScreen.visible = true
		waveAnnounce.visible = false
		
		if not soundPlayed:
			gameOverSound.play()
			soundPlayed = true
			
		return
	
	if announceTimer >0:
		announceTimer -= delta
		if announceTimer <= 0:
			waveAnnounce.visible = false
	
	spawnTimer += delta
	
	if spawnTimer >=spawnRate:
		spawnEnemy ()
		spawnTimer = 0.0
		spawnedCount += 1
		
		if spawnedCount % 5 == 0:
			waveNum += 1
			print("WAVE ", waveNum)
			
			waveLabel.text = "WAVE " + str(waveNum)
			waveAnnounce.text = "WAVE " + str(waveNum)+ " INCOMING!"
			waveAnnounce.visible= true
			announceTimer = 2.0
		
		if spawnRate > 0.8:
			spawnRate -= 0.1
	
	updateHealth()


func updateHealth():
	hpBar.value = p.hp


func spawnEnemy():
	if enemyTemplate == null:
		return
	
	var enemy =enemyTemplate.instantiate()
	var vpSize = get_viewport_rect().size
	var spawnPos= Vector2.ZERO
	
	var side = randi_range(0, 3)
	
	if side == 0:
		spawnPos.x = randf_range(0, vpSize.x)
		spawnPos.y= -40
	elif side == 1:
		spawnPos.x = randf_range(0, vpSize.x)
		spawnPos.y = vpSize.y + 40
	elif side == 2:
		spawnPos.x = -40
		spawnPos.y = randf_range(0, vpSize.y)
	else:
		spawnPos.x= vpSize.x + 40
		spawnPos.y = randf_range(0, vpSize.y)
	
	add_child(enemy)
	enemy.global_position = spawnPos


func restartGame():
	get_tree().reload_current_scene()


func addScore(points):
	scoreVal += points
	scoreDisplay.text = "SCORE: " + str(scoreVal)

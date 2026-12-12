extends CharacterBody2D

const SPEED = 300.0

var last_dir = Vector2.RIGHT
var shooting_now = false
var isDead = false

var hp = 100
var dmg_cooldown =true

@export var bulletScene: PackedScene

@onready var animatedSprite = $AnimatedSprite2D
@onready var shootSound = $shoot

func _ready():
	add_to_group("player")
	$Hitbox.area_entered.connect(_on_hitbox_area_entered)
	if not shootSound:
		print("no sound node lol")
func _physics_process(delta):
	if isDead:
		return
	processMovement()
	if Input.is_action_just_pressed("shoot"):
		shoot()
		
	move_and_slide()

func processMovement():
	var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED
	if dir != Vector2.ZERO:
		if abs(dir.x) >abs(dir.y):
			if dir.x > 0: last_dir = Vector2.RIGHT
			else: last_dir = Vector2.LEFT
		else:
			if dir.y > 0: last_dir = Vector2.DOWN
			else: last_dir= Vector2.UP
	if not shooting_now:
		processAnimation()

func die():
	if isDead:
		return
	isDead = true
	velocity = Vector2.ZERO
	get_tree().current_scene.isGameOver= true
	animatedSprite.play("die")

func processAnimation():
	if velocity != Vector2.ZERO:
		playAnimation("run", last_dir)
	else:
		playAnimation("idle", last_dir)

func playAnimation(anim_type, d):
	var animName = ""
	if d == Vector2.RIGHT:
		animName = anim_type + "_right"
	elif d == Vector2.LEFT:
		animName = anim_type + "_left"
	elif d ==Vector2.UP:
		animName = anim_type + "_up"
	elif d == Vector2.DOWN:
		animName = anim_type + "_down"
	
	if animatedSprite.animation != animName:
		animatedSprite.play(animName)

func shoot():
	if shooting_now:
		return
	if bulletScene == null:
		return
	shooting_now = true
	var b = bulletScene.instantiate()
	get_tree().current_scene.add_child(b)
	b.global_position = animatedSprite.global_position + last_dir * 22
	b.direction = last_dir
	if shootSound != null:
		shootSound.play()
	playAnimation("shoot", last_dir)
	await get_tree().create_timer(0.2).timeout
	shooting_now= false
	if not isDead:
		processAnimation()

func takeDamage():
	if not dmg_cooldown:
		return
	if isDead:
		return
	hp -= 20
	print("Health: ", hp)
	dmg_cooldown = false
	if hp <= 0:
		die()
		return
	await get_tree().create_timer(1.0).timeout
	dmg_cooldown = true

func _on_hitbox_area_entered(area):
	if area.get_parent().is_in_group("enemy"):
		takeDamage()

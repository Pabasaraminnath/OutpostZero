extends CharacterBody2D

const SPEED = 100.0

var player =null
var isDead = false
var lastDirection = Vector2.DOWN

@onready var animatedSprite = $AnimatedSprite2D


func die():
	if isDead: return 
	isDead = true
	velocity =Vector2.ZERO
	get_tree().current_scene.addScore(10)
	animatedSprite.play("enemy_die")
	await animatedSprite.animation_finished
	queue_free()

func _ready():
	add_to_group("enemy")
	player = get_tree().get_first_node_in_group("player") 


func _physics_process(delta):
	if isDead:
		return
	if player == null:
	
		return
		
	var dir_to_pl = global_position.direction_to(player.global_position)
	velocity = dir_to_pl * SPEED
	move_and_slide()
	
	
	var c_count = get_slide_collision_count()
	if c_count > 0:
		for i in range(c_count):
			var hit = get_slide_collision(i).get_collider()
			if hit and hit.is_in_group("player"): 
				hit.takeDamage()

	if dir_to_pl != Vector2.ZERO:
		lastDirection = dir_to_pl
		
	playEnemyAnimation(lastDirection)


func playEnemyAnimation(d):
	var anim = ""
	if abs(d.x) > abs(d.y):
		if d.x > 0:
			anim = "enemy_right"
		else:
			anim = "enemy_left"
	else:
		if d.y < 0:
			anim = "enemy_up"
		else:
			anim = "enemy_down"
			
	if animatedSprite.animation != anim:
		animatedSprite.play(anim)

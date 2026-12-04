class_name Unit
extends CharacterBody2D

signal died
signal health_changed(current: int, maximum: int)

# Character STATES
enum State {
	IDLE,
	MOVING,
	ATTACKING,
	GUARDING,
	INTERACTING,
	HEALING,
	DEAD
}


var state: State = State.IDLE


# Exported Properties
@export_group("Faction")
@export var faction: FactionData

@export_group("Health")
@export var max_health: int = 100

@export_group("Movement")
@export var movement_speed: float = 300.0

@export_group("Combat")
@export var attack_damage: int = 10
@export var attack_range: float = 40.0

@export_range(0.1, 10.0, 0.1)
var attack_speed: float = 1.0

@export_range(1.0, 360.0, 0.1)
var attack_arc: float = 90.0

@export_group("Guard")
@export_range(0.0, 1.0, 0.05)
var guard_damage_reduction: float = 0.75

@export_range(0.0, 1.0, 0.05)
var guard_movement_multiplier: float = 0.25

@export_group("Interaction")
@export var interaction_range: float = 80.0


# Runtime Properties
var health: int
var movement_direction: Vector2 = Vector2.ZERO
var facing_direction: Vector2 = Vector2.RIGHT
var attack_cooldown: float = 0.0


# STATE GETTERS
var is_attacking: bool:
	get:
		return state == State.ATTACKING

var is_dead: bool:
	get:
		return state == State.DEAD

var is_guarding: bool:
	get:
		return state == State.GUARDING


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# INITALIZATION
func _ready() -> void: 
	health = max_health
	apply_faction()
	add_to_group("units")
	sprite.animation_finished.connect(
		_on_animation_finished
	)


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(
		attack_cooldown - delta, 0.0
		)
	
	if is_dead:
		return
	
	update_movement()
	update_animation()


# FACTION
func set_faction(new_faction: FactionData) -> void:
	faction = new_faction
	
	if is_node_ready():
		apply_faction()


func apply_faction() -> void:
	pass


# MOVEMENT
func _move_in_direction(direction: Vector2) -> void: 
	movement_direction = direction.limit_length()


func _face(direction: Vector2) -> void: 
	if direction.is_zero_approx():
		return
	
	facing_direction = direction.normalized()
	
	if facing_direction.x != 0:
		sprite.flip_h = facing_direction.x < 0


func update_movement() -> void:
	match state:
		State.ATTACKING, State.INTERACTING, State.HEALING:
			velocity = Vector2.ZERO
		
		State.GUARDING:
			velocity = (
				movement_direction 
				* movement_speed 
				* guard_movement_multiplier
			)
		
		State.DEAD:
			velocity = Vector2.ZERO
		
		_:
			velocity = movement_direction * movement_speed
			
			if movement_direction != Vector2.ZERO:
				state = State.MOVING
				_face(movement_direction)
			else:
				state = State.IDLE
	move_and_slide()


# ANIMATIION
func update_animation() -> void: 
	match state:
		State.IDLE:
			sprite.play("idle")
		
		State.MOVING:
			sprite.play("run")
		
		_:
			pass


func _on_animation_finished() -> void:
	match state:
		State.ATTACKING:
			if sprite.animation == &"attack":
				state = State.IDLE
				update_animation()


# COMBAT
func _attack(direction: Vector2) -> void:
	if state != State.IDLE and state != State.MOVING:
		return
	
	if attack_cooldown > 0.0:
		return
	
	if not sprite.sprite_frames.has_animation("attack"):
		return
	
	_face(direction)
	
	state = State.ATTACKING
	velocity = Vector2.ZERO
	attack_cooldown = 1.0 / attack_speed
	
	sprite.play("attack")
	perform_attack()


func get_attack_targets() -> Array[Unit]:
	var targets: Array[Unit] = []
	
	for node in get_tree().get_nodes_in_group("units"):
		var target := node as Unit
		
		if not is_instance_valid(target):
			continue
		
		if target == self or target.is_dead:
			continue
		
		var offset := (
			target.global_position - global_position
		)
		
		if offset.length() > attack_range:
			continue
		
		if not offset.is_zero_approx():
			continue
		
		if not offset.is_zero_approx():
			var angle := absf(
				facing_direction.angle_to(offset)
			)
			if angle > deg_to_rad(attack_arc / 2.0):
				continue
		targets.append(target)
	return targets


func perform_attack() -> void:
	for target in get_attack_targets():
		target.take_damage(attack_damage)


# GUARD
func can_guard() -> bool:
	return false

func set_guarding(
	enabled: bool,
	direction: Vector2 = Vector2.ZERO
) -> void:
	if is_dead:
		return
	
	if not enabled:
		if is_guarding:
			state = State.IDLE
			update_animation()
		return
	
	if not can_guard():
		return
	
	if (
		state != State.IDLE
		and state != State.MOVING
		and state != State.GUARDING
	):
		return
	
	if not sprite.sprite_frames.has_animation("guard"):
		return
	
	_face(direction)
	
	if not is_guarding:
		state = State.GUARDING
		sprite.play("guard")


# HEALTH
func take_damage(amount: int) -> void: 
	if is_dead or amount <= 0:
		return
	
	if is_guarding:
		amount = ceili(
			amount * (1.0 - guard_damage_reduction)
		)
	
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	
	if health == 0:
		die()


func heal(amount: int) -> void: 
	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health)


func die() -> void:
	if is_dead:
		return
	
	state = State.DEAD
	velocity = Vector2.ZERO
	
	died.emit()
	queue_free()

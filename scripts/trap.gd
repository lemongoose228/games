extends StaticBody2D

const ACTIVATION_DURATION: float = 3.0

@onready var animation_player = $AnimationPlayer
@onready var damage_zone = $HitArea

var is_active: bool = false
var activation_timer: float = 0.0

func deactivate_trap():
	is_active = false
	animation_player.play("off")

func activate_trap():
	activation_timer = 0.0
	if not is_active:
		animation_player.play("hit")
		await animation_player.animation_finished
		animation_player.play("on")
		is_active = true

func _ready() -> void:
	deactivate_trap()

func _process(delta: float) -> void:
	if is_active:
		activation_timer += delta
		if activation_timer >= ACTIVATION_DURATION:
			deactivate_trap()
	
	check_for_damage()

func check_for_damage():
	for body in damage_zone.get_overlapping_bodies():
		if is_character_body(body) and is_active:
			apply_damage(body)

func _on_hit_area_body_entered(body: Node2D) -> void:
	if is_character_body(body) and is_active:
		apply_damage(body)

func is_character_body(body: Node) -> bool:
	return body is CharacterBody2D and "Dude" in body.name

func apply_damage(character_body: CharacterBody2D):
	if character_body.has_signal("burned"):
		character_body.burned.emit()

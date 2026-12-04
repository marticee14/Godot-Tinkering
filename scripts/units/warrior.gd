class_name Warrior
extends Unit


func apply_faction() -> void:
	if faction == null:
		return
	
	if faction.warrior_frames == null:
		return
	
	sprite.sprite_frames = faction.warrior_frames
	sprite.play("idle")


func can_guard() -> bool:
	return true

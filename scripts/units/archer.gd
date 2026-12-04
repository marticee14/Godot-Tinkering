class_name Archer
extends Unit

func apply_faction() -> void:
	if faction == null:
		return
	
	if faction.archer_frames == null:
		return
	
	sprite.sprite_frames = faction.archer_frames
	sprite.play("idle")

extends Trap

func _ready():
	descTrap(10,'physical',5)
	$AnimationPlayer.play("spear_anim")


func _on_area_2d_body_entered(body):
	if body.is_in_group("player"):
		damage_player()

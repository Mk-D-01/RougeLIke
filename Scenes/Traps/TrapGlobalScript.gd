extends Node2D
class_name Trap

signal DamageByTrap

@export var base_damage := 10
@export var trap_name: String = "Generic Trap"

var damage_data = {
	"amount": base_damage,
	"source": self,
	"type": "physical", # or "fire", "poison"
	"knockback": 0}

func descTrap(dmg,type,knockback):
	damage_data['amount'] = dmg
	damage_data['type'] = type
	damage_data['knockback'] = knockback

func  damage_player():
	emit_signal('DamageByTrap',damage_data)

func removeTrap():
	queue_free()

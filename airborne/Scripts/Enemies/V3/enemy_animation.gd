extends Node

@onready var enemy = get_parent()

func _ready():
	enemy.attack_started.connected(_on_attack_started)
	
func _on_attack_started(attack_name):
	print(enemy.name, " attack: ", attack_name)
	#play the anmation here later

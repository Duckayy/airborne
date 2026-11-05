class_name WeaponRangedHitscanBrain
extends Node

@export var cooldown: Cooldown
@export var hitscan: HitscanComponent

var damage: float
var attackSpeed: float
var timeSinceLastAttack: float 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hitscan.hit.connect(_on_hitscan_hit)
	pass # Replace with function body.

func setup(data) -> void:
	print("SETUP on ", get_path(), " damage will be ", data["Damage"])
	damage = data["Damage"]
	attackSpeed = data["ItemSpeed"]
	var mesh_scene: PackedScene = load(data["ModelPath"])
	var mesh_instance = mesh_scene.instantiate()
	$Model.add_child(mesh_instance)
	cooldown.set_rate(attackSpeed)
# Called every frame. 'delta' is the elapsed time since the previous frame.

func fire() -> bool:
	if not cooldown.try_start():
		return false
	hitscan.shoot()
	return true
	
func _on_hitscan_hit(collider: Object, _point: Vector3) -> void:
	print("HIT handled by ", get_path(), " damage=", damage)
	if collider.has_method("take_damage"):
		collider.take_damage(damage)
	
	

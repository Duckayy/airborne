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
	_ignore_wielder()

func setup(data) -> void:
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
	if collider.has_method("take_damage"):
		collider.take_damage(damage)
	
func _ignore_wielder() -> void:
	var node:= get_parent()
	while node and not node is CollisionObject3D:
		node = node.get_parent()
	if node:
		hitscan.add_exception(node)
		
	

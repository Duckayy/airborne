extends StaticBody3D

@export var npc_name = "Merchant"

var player_in_range = false
var player: Node = null
var shop_ui: Node = null
var interact_label: Label3D = null

@onready var interact_area = $InteractArea

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	_make_interact_label()

func _make_interact_label():
	interact_label = Label3D.new()
	interact_label.text = "Press F to shop"
	interact_label.font_size = 28
	interact_label.modulate = Color(1.0, 0.85, 0.3)
	interact_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	interact_label.position = Vector3(0, 2.5, 0)
	interact_label.visible = false
	add_child(interact_label)

func _physics_process(_delta):
	if player == null:
		return
	var dist = global_position.distance_to(player.global_position)
	interact_label.visible = dist <= 8.0 and shop_ui == null
	player_in_range = dist <= 3.0
	if dist > 3.5 and shop_ui != null:
		_close_shop()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			if shop_ui != null:
				_close_shop()
			elif player_in_range and not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				_open_shop()

func _on_body_entered(body):
	if body.is_in_group("player"):
		player = body

func _on_body_exited(body):
	if body.is_in_group("player"):
		_close_shop()
		player = null
		player_in_range = false
		interact_label.visible = false

func _open_shop():
	if shop_ui != null:
		return
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var canvas = CanvasLayer.new()
	canvas.name = "ShopCanvas"
	canvas.layer = 15
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().current_scene.add_child(canvas)

	shop_ui = load("res://Scripts/UI/Shop/shop_ui.gd").new()
	canvas.add_child(shop_ui)
	shop_ui.open(player)
	shop_ui.shop_closed.connect(_close_shop)

func _close_shop():
	if shop_ui == null:
		return
	get_tree().paused = false
	var canvas = get_tree().current_scene.get_node_or_null("ShopCanvas")
	if canvas:
		canvas.queue_free()
	shop_ui = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

extends Label

func _ready():
	position = Vector2(14, 78)
	add_theme_font_size_override("font_size", 18)
	add_theme_color_override("font_color", Color(0.9, 0.8, 0.3))

func _process(_delta):
	text = "Coins: " + str(ShopState.coins)

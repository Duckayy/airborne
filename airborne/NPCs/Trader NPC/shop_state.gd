extends RefCounted
class_name ShopState

# Coins and upgrade levels live here so they survive a scene restart.
const STARTING_COINS = 200
const SAVE_TO_DISK = false  # true = also keep them after closing the game
const SAVE_PATH = "user://shop_save.json"

static var coins: int = STARTING_COINS
static var levels: Dictionary = {}
static var loaded = false

static func load_game():
	if loaded:
		return
	loaded = true
	if not SAVE_TO_DISK or not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		return
	coins = int(data.get("coins", STARTING_COINS))
	var saved = data.get("levels", {})
	for id in saved:
		levels[id] = int(saved[id])

static func save_game():
	if not SAVE_TO_DISK:
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"coins": coins, "levels": levels}))

static func add_coins(amount: int):
	coins += amount
	save_game()

static func reset():
	coins = STARTING_COINS
	levels.clear()
	save_game()

# Called by the player when it spawns
static func apply_to(player: Node):
	load_game()
	for upgrade in ShopData.UPGRADES:
		var level = levels.get(upgrade["id"], 0)
		if level > 0:
			var stat = upgrade["stat"]
			player.set(stat, player.get(stat) + upgrade["amount"] * level)

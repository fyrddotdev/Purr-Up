extends CanvasLayer

@onready var hat_grid_container: GridContainer = $Accessories/TabContainer/Hat/ScrollContainer/GridContainer

@onready var accessories_item_scene: PackedScene = preload("res://global/ui/Accessories/accessories_items.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for hat_id in AccessoriesManager.ACCESSORIES_LIST:
		for item in AccessoriesManager.ACCESSORIES_LIST[hat_id]:
			var item_data: Dictionary = AccessoriesManager.ACCESSORIES_LIST[hat_id][item]
			var i: AccessoriesItems = accessories_item_scene.instantiate()
			hat_grid_container.add_child(i)
			i.code_name = item
			i.display_name = item_data.displayName
			i.price = item_data.tunaCoinPrice
			i.res.texture = item_data.res
			i.tooltip_text = i.display_name
			
			if item_data.get("settings"):
				var options: Dictionary = AccessoriesManager.ACCESSORIES_LIST[hat_id][item]["settings"]
				
				i.res.position.x += options["offset_x"] if options.get("offset_x") else 0
				i.res.position.y += options["offset_y"] if options.get("offset_y") else 0

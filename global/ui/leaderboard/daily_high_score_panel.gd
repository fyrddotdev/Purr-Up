extends Panel

@onready var entry_list_container: VBoxContainer = $VBoxContainer/ScrollContainer/EntryList
@onready var my_entry_label: Label = $VBoxContainer/MyEntry

@onready var entry_label: PackedScene = preload("res://global/ui/leaderboard/entry_label.tscn")

func _ready() -> void:
	Talo.players.identified.connect(func(_player_alias: TaloPlayerAlias): check_entry())

func check_entry() -> void:
	var res: LeaderboardsAPI.TopEntriesResult = await Talo.leaderboards.get_top_entries("daily_score", 20)
	
	if res == null:
		return
	
	if res.top_entries.is_empty():
		var alert = Label.new()
		alert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		alert.text = "No entries today"
		entry_list_container.add_child(alert)
	
	for entry: TaloLeaderboardEntry in res.top_entries:
		var i: EntryItem = entry_label.instantiate()
		i.init(entry.position, entry.player_alias.display_name, int(entry.score))
		entry_list_container.add_child(i)
	

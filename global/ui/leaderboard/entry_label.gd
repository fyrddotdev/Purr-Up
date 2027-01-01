class_name EntryItem
extends Label

func init(rank: int, username: String, score: int) -> void:
	text = "#%s : %s - %s" % [rank, username, score]

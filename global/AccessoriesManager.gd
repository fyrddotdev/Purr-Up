extends Node

enum AccessoriesType {
	HAT,
	PARTICLES
}

const ACCESSORIES_LIST: Dictionary = {
	"hat": {
		"baker_boy_cap": {
				"displayName": "Baker Boy Cap",
				"tunaCoinPrice": 500,
				"res": preload("res://assets/accessories/hats/baker_boy_cap.png")
		},
		"wizard_hat": {
				"displayName": "Wizard Hat",
				"tunaCoinPrice": 500,
				"res": preload("res://assets/accessories/hats/wizard_hat.png"),
				"settings": {
					"offset_y": 4
				}
		}
	}
}

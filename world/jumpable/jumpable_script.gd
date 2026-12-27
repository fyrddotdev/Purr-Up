class_name Jumpable
extends StaticBody2D

enum Type {
	JUMP_BOOST,
	DUMMY
}

@export var type: Type
@export var sprite: AnimatedSprite2D

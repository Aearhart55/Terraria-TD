class_name InputButton extends Button

@export var press_texture : TextureRect
@export var release_texture : TextureRect
@export var action_name : StringName

var input_action_press := InputEventAction.new()
var input_action_release := InputEventAction.new()

func _ready() -> void:
	connect("pressed", _on_pressed)
	input_action_press.action = action_name
	input_action_press.pressed = true
	input_action_release.action = action_name
	input_action_release.pressed = false

func _on_pressed() -> void:
	Input.parse_input_event(input_action_press)
	press_texture.visible = true
	release_texture.visible = false
	await get_tree().create_timer(0.1).timeout
	Input.parse_input_event(input_action_release)
	press_texture.visible = false
	release_texture.visible = true

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			pressed.emit()
			accept_event()

# Copyright 2024-2025 the Bisterix Studio authors. All rights reserved. MIT license.

@tool
class_name ParleyDialogueOptionLiveContainer extends PanelContainer

var text: String = "[left]Unknown[/left]":
	set(new_text):
		text = "[left]%s[/left]" % [new_text]
	get:
		return text

@onready var label: RichTextLabel = %DialogueOptionLabel

var _signal_tracked := false


func _ready() -> void:
	label.text = text
	disallow()

func _exit_tree() -> void:
	ParleyLiveConditionsTracker.get_instance().deregister_subscriber(_on_bool_value_changed)

func register_as_subscriber() -> bool:
	if _signal_tracked:
		push_warning("DialogueOptionLive can only track one signal")
		return false

	ParleyLiveConditionsTracker.get_instance().register_subscriber(_on_bool_value_changed)
	return true


func allow() -> void:
	self.show()


func disallow() -> void:
	self.hide()


func _on_focus_entered() -> void:
	var panel: StyleBoxFlat = get_theme_stylebox("panel")
	panel.border_color = Color("#d1d1d1")


func _on_focus_exited() -> void:
	var panel: StyleBoxFlat = get_theme_stylebox("panel")
	panel.border_color = Color("#323232")


func _on_bool_value_changed(f: bool) -> void:
	if f: 
		allow()
	else:
		disallow()

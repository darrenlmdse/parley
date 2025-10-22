# Copyright 2024-2025 the Bisterix Studio authors. All rights reserved. MIT license.

class_name ParleyDialogueOptionsMenu extends MarginContainer


const dialogue_option_container: PackedScene = preload('./dialogue_option_container.tscn')
const dialogue_option_live_container: PackedScene = preload('../dialogue_option_live/dialogue_option_live_container.tscn')


@onready var dialogue_options_container: VBoxContainer = %DialogueOptionsContainer


## Emitted when a dialogue option is selected.
signal dialogue_option_selected(dialogue_option: ParleyDialogueOptionNodeAst)
signal dialogue_option_live_selected(dialogue_option: ParleyDialogueOptionLiveNodeAst)


## The action for accepting a dialogue option (is possibly overridden by parent dialogue balloon).
@export var next_action: StringName = &""


## The list of dialogue options.
var dialogue_options: Array = []:
	get:
		return dialogue_options
	set(value):
		dialogue_options = value
		
		if not is_node_ready():
			await ready

		# Remove any current items
		for item: Node in dialogue_options_container.get_children():
			dialogue_options_container.remove_child(item)
			item.queue_free()

		# Add new items
		if dialogue_options.size() > 0:
			var item_number: int = 1
			for option in dialogue_options: 
				if option is  ParleyDialogueOptionNodeAst:
					var dialogue_option = option as ParleyDialogueOptionNodeAst
					#var item = Button.new()
					var item: ParleyDialogueOptionContainer = dialogue_option_container.instantiate()
					item.name = "DialogueOption%d" % dialogue_options_container.get_child_count()
					#item.dialogue_option_node = dialogue_option
					item.text = "%s. %s" % [item_number, dialogue_option.text]
					item.set_meta("ast", dialogue_option)
					dialogue_options_container.add_child(item)
					item_number += 1
				elif option is ParleyDialogueOptionLiveNodeAst:
					var dialogue_option_live = option as ParleyDialogueOptionLiveNodeAst
					var item: ParleyDialogueOptionLiveContainer = dialogue_option_live_container.instantiate()
					item.name = "DialogueOptionLive%d" % dialogue_options_container.get_child_count()
					item.register_as_subscriber()
					item.text = "%s. %s" % [item_number, dialogue_option_live.text]
					item.set_meta("ast", dialogue_option_live)
					dialogue_options_container.add_child(item)
					item_number += 1
			_configure_focus()


func _ready() -> void:
	ParleyUtils.signals.safe_connect(visibility_changed, func() -> void:
		var menu_items = get_menu_items()
		if visible and menu_items.size() > 0:
			var first = menu_items.front()
			assert(first is  ParleyDialogueOptionContainer or first is  ParleyDialogueOptionLiveContainer)
			first.grab_focus()
	)


## Get the selectable items in the menu.
func get_menu_items() -> Array[Variant]: # ParleyDialogueOptionContainer or ParleyDialogueOptionLiveContainer
	var items: Array[Variant] = []
	for child in dialogue_options_container.get_children():
		if (not child is ParleyDialogueOptionContainer) and (not child is ParleyDialogueOptionLiveContainer): continue
		# TODO(hack): best solution is to dynamically grab and release focus for invisible items. But for now this works
		# if not child.visible: continue
		if not child.has_meta('ast'): continue
		items.append(child)

	return items


#region Internal
# Prepare the menu for keyboard and mouse navigation.
func _configure_focus() -> void:
	var items: Array[Variant] = get_menu_items()
	for i: int in items.size():
		var item: Control = items[i]

		item.focus_mode = Control.FOCUS_ALL

		item.focus_neighbor_left = item.get_path()
		item.focus_neighbor_right = item.get_path()

		if i == 0:
			item.focus_neighbor_top = item.get_path()
			item.focus_previous = item.get_path()
		else:
			item.focus_neighbor_top = items[i - 1].get_path()
			item.focus_previous = items[i - 1].get_path()

		if i == items.size() - 1:
			item.focus_neighbor_bottom = item.get_path()
			item.focus_next = item.get_path()
		else:
			item.focus_neighbor_bottom = items[i + 1].get_path()
			item.focus_next = items[i + 1].get_path()

		ParleyUtils.signals.safe_connect(item.mouse_entered, _on_dialogue_option_common_mouse_entered.bind(item))
		if item is ParleyDialogueOptionContainer:
			ParleyUtils.signals.safe_connect(item.gui_input, _on_dialogue_option_gui_input.bind(item, item.get_meta("ast")))
		elif item is ParleyDialogueOptionLiveContainer:
			ParleyUtils.signals.safe_connect(item.gui_input, _on_dialogue_option_live_gui_input.bind(item, item.get_meta("ast")))
		else:
			assert(false, "Unexpected type")

	if !items.is_empty():
		items[0].grab_focus()


#endregion

#region Signals
func _on_dialogue_option_common_mouse_entered(item: Control) -> void:
	item.grab_focus()


func _on_dialogue_option_gui_input(event: InputEvent, item: Control, dialogue_option: ParleyDialogueOptionNodeAst) -> void:
	if event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		dialogue_option_selected.emit(dialogue_option)
	elif event.is_action_pressed(&"ui_accept" if next_action.is_empty() else next_action) and item in get_menu_items():
		get_viewport().set_input_as_handled()
		dialogue_option_selected.emit(dialogue_option)

func _on_dialogue_option_live_gui_input(event: InputEvent, item: Control, dialogue_option: ParleyDialogueOptionLiveNodeAst) -> void:
	if event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		dialogue_option_live_selected.emit(dialogue_option)
	elif event.is_action_pressed(&"ui_accept" if next_action.is_empty() else next_action) and item in get_menu_items():
		get_viewport().set_input_as_handled()
		dialogue_option_live_selected.emit(dialogue_option)
#endregion

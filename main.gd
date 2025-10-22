extends Node

signal input_changed(val: bool)

const basic_dialogue: ParleyDialogueSequenceAst = preload("res://dialogue_sequences/all.ds")


var ctx: ParleyContext


func _ready() -> void:
	# Trigger the start of the Dialogue Sequence processing using the Parley autoload
	ctx = ParleyContext.create(basic_dialogue)
	var _result: Node = Parley.run_dialogue(ctx, basic_dialogue)
	
	ParleyLiveConditionsTracker.get_instance().register_broadcaster(input_changed)

func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_T):
		input_changed.emit(true)
	else:
		input_changed.emit(false)


func _exit_tree() -> void:
	# Ensure ctx is fully cleaned up
	if ctx:
		ctx.free()

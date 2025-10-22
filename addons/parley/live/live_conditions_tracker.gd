# Author: darrenlmd.se

class_name ParleyLiveConditionsTracker extends Node

const ParleyConstants = preload("../constants.gd")

var _subscribers: Array[Callable]
var _current_track_value := false
var _signals: Array[Signal]


func _exit_tree() -> void:
	for s in _signals:
		ParleyUtils.signals.safe_disconnect(s, _try_change_value)


#region PUBLIC
static func get_instance() -> ParleyLiveConditionsTracker:
	if Engine.has_singleton(ParleyConstants.PARLEY_LIVE_CONDITIONS_TRAKCER_SINGLETON):
		return Engine.get_singleton(ParleyConstants.PARLEY_LIVE_CONDITIONS_TRAKCER_SINGLETON)
	var parley_live_conditions_tracker: ParleyLiveConditionsTracker = (
		ParleyLiveConditionsTracker.new()
	)
	Engine.register_singleton(
		ParleyConstants.PARLEY_LIVE_CONDITIONS_TRAKCER_SINGLETON, parley_live_conditions_tracker
	)
	return parley_live_conditions_tracker


func register_broadcaster(bs: Signal) -> bool:
	for s in _signals:
		if s == bs:
			push_warning("Broadcaster already registered for ParleyLiveCondition")
			return false

	ParleyUtils.signals.safe_connect(bs, _try_change_value)
	return false


func deregister_broadcaster(bs: Signal) -> bool:
	for i in range(0, _signals.size()):
		var s := _signals[i]
		if s == bs:
			ParleyUtils.signals.safe_disconnect(s, _try_change_value)
			_signals.remove_at(i)
			return true

	push_warning("Broadcaster not found ", bs)
	return false


func register_subscriber(new_sub: Callable) -> bool:
	for s in _subscribers:
		if new_sub == s:
			push_warning("Subscriber already registered for ParleyLiveCondition")
			return false

	_subscribers.append(new_sub)
	return true


func deregister_subscriber(existing_sub: Callable) -> bool:
	for i in range(0, _subscribers.size()):
		var s := _subscribers[i]
		if existing_sub == s:
			_subscribers.remove_at(i)
			return true

	push_warning("Subscriber not found ", existing_sub)
	return false


#endregion


#region HELPERS
func _try_change_value(val: bool) -> void:
	if val != _current_track_value:
		_current_track_value = val
	_notify_subscribers()


func _notify_subscribers() -> void:
	for s in _subscribers:
		s.call(_current_track_value)
#endregion

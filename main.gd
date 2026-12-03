extends Control

var _status: Label
var _focus_ms: int = -1
var _unfocus_ms: int = -1
var _show_delay_ms: int = -1
var _hide_delay_ms: int = -1

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.1, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right"]:
		margin.add_theme_constant_override(side, 24)
	margin.add_theme_constant_override("margin_top", 80)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_status)

	vbox.add_child(_make_field("Tap for DEFAULT keyboard", LineEdit.KEYBOARD_TYPE_DEFAULT))
	vbox.add_child(_make_field("Tap for URL keyboard (WebSearch + URL)", LineEdit.KEYBOARD_TYPE_URL))

	var dismiss := Button.new()
	dismiss.text = "Dismiss keyboard (release_focus)"
	dismiss.custom_minimum_size = Vector2(0, 52)
	dismiss.focus_mode = Control.FOCUS_NONE
	dismiss.pressed.connect(func():
		var owner := get_viewport().gui_get_focus_owner()
		if owner:
			owner.release_focus()
	)
	vbox.add_child(dismiss)

func _make_field(placeholder: String, kb_type: LineEdit.VirtualKeyboardType) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.custom_minimum_size = Vector2(0, 56)
	edit.virtual_keyboard_enabled = true
	edit.virtual_keyboard_type = kb_type
	edit.focus_entered.connect(func():
		_focus_ms = Time.get_ticks_msec()
		_unfocus_ms = -1
		_show_delay_ms = -1
	)
	edit.focus_exited.connect(func():
		_unfocus_ms = Time.get_ticks_msec()
		_focus_ms = -1
		_hide_delay_ms = -1
	)
	return edit

func _process(_delta: float) -> void:
	var kb_h := DisplayServer.virtual_keyboard_get_height() if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0
	var now := Time.get_ticks_msec()
	if _focus_ms >= 0 and _show_delay_ms < 0 and kb_h > 0:
		_show_delay_ms = now - _focus_ms
	if _unfocus_ms >= 0 and _hide_delay_ms < 0 and kb_h == 0:
		_hide_delay_ms = now - _unfocus_ms
	_status.text = "virtual_keyboard_get_height(): %d px\nfocus -> height>0 delay: %s\nunfocus -> height==0 delay: %s" % [
		kb_h,
		"%d ms" % _show_delay_ms if _show_delay_ms >= 0 else "waiting...",
		"%d ms" % _hide_delay_ms if _hide_delay_ms >= 0 else "waiting...",
	]

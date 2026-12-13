extends "res://ui/menus/run/character_selection.gd"

# "Rotten" on/off toggle on Character Selection (Rotten Potatoes 1.2.0).
# On curses the selected character with a fixed 1.5x curse and +5 starting Curse.
# Checked against Brotato 1.2.0.6 ui/menus/run/character_selection.gd.
# Godot 3 calls the vanilla _ready before this _ready. Do not call
# ._ready(), ._process(), or ._init().

const FASTEDDIE_ROTTENPOTATOES_UI_LOG := "FastEddie-RottenPotatoes:UI"
const MOD_ID := "FastEddie-RottenPotatoes"

var _settings_store = null
var _curse_service = null
var _toggle: CheckButton = null
var _enabled := false
var _settings_loaded := false
var _syncing := false
var _focus_linked := false
var _focus_retry_used := false
var _focus_links := []


func _ready() -> void:
	_ensure_settings()
	_build_toggle()
	_sync_toggle()
	_refresh_open_cards()
	if not ProgressData.is_connected("item_sets_changed", self, "_on_item_sets_changed"):
		ProgressData.connect("item_sets_changed", self, "_on_item_sets_changed")


func _exit_tree() -> void:
	if ProgressData.is_connected("item_sets_changed", self, "_on_item_sets_changed"):
		ProgressData.disconnect("item_sets_changed", self, "_on_item_sets_changed")
	._exit_tree()


func _on_item_sets_changed() -> void:
	if _curse_service != null:
		_curse_service.clear_cache()
	_sync_toggle()
	_refresh_open_cards()


func _on_selections_completed() -> void:
	if _should_apply_curse():
		_apply_curse_to_selected_characters()
	._on_selections_completed()


func _on_element_focused(element: InventoryElement, inventory_player_index: int, displayPanelData: bool = true) -> void:
	._on_element_focused(element, inventory_player_index, displayPanelData)
	if _should_apply_curse():
		_show_card(element, inventory_player_index, true)


func _play_mode_init(mode: int, initialize: bool) -> void:
	if _curse_service != null:
		_curse_service.clear_cache()
	._play_mode_init(mode, initialize)
	_sync_toggle()


func _ensure_settings() -> void:
	if _settings_loaded:
		return
	_settings_loaded = true
	_enabled = _store().load_enabled()


func _should_apply_curse() -> bool:
	_ensure_settings()
	if not _enabled:
		return false
	if _is_coop():
		return false
	return _curse().can_curse()


func _is_coop() -> bool:
	return RunData.is_coop_run


func _apply_curse_to_selected_characters() -> void:
	if not RunData.has_method("get_player_count"):
		ModLoaderLog.info("RunData.get_player_count is missing; curse skipped.", FASTEDDIE_ROTTENPOTATOES_UI_LOG)
		return
	for player_index in RunData.get_player_count():
		if player_index >= _player_characters.size():
			return
		var character = _player_characters[player_index]
		if character == null:
			continue
		_player_characters[player_index] = _curse().cursed_character(character, player_index)


func _show_card(element, fallback_index: int, apply_curse: bool) -> void:
	if element == null or not is_instance_valid(element):
		return
	if element.is_random or element.is_special:
		return
	if element.get("item") == null:
		return
	var player_index: int = _player_index_of(element)
	if player_index < 0:
		player_index = fallback_index
	if player_index < 0:
		return
	var panels = _get_panels()
	if player_index >= panels.size():
		return
	var panel = panels[player_index]
	if panel == null or not panel.visible or not panel.has_method("set_data"):
		return
	if apply_curse:
		panel.set_data(_curse().cursed_character(element.item, player_index), player_index)
	else:
		panel.set_data(element.item, player_index)


func _player_index_of(element) -> int:
	var latest = get("_latest_focused_element")
	if typeof(latest) != TYPE_ARRAY:
		return -1
	for i in range(latest.size()):
		if latest[i] == element:
			return i
	return -1


func _refresh_open_cards() -> void:
	# Card text only. Do not grab focus or rewrite focus neighbours here.
	var latest = get("_latest_focused_element")
	if typeof(latest) != TYPE_ARRAY:
		return
	var apply: bool = _should_apply_curse()
	for player_index in range(latest.size()):
		var element = latest[player_index]
		if element == null or not is_instance_valid(element):
			continue
		_show_card(element, player_index, apply)


# Same CheckButton style as the game's Endless, Ban and Coop buttons above it.
func _build_toggle() -> void:
	if _toggle != null:
		return
	_toggle = load("res://mods-unpacked/FastEddie-RottenPotatoes/rotten_toggle.gd").new()
	_toggle.name = "RottenPotatoesToggle"
	_toggle.text = _state_text()
	_toggle.hint_tooltip = "1.5x curse, starts with 5 Curse. Solo only."
	_toggle.clip_text = true
	_toggle.rect_min_size = Vector2(260, 70)
	_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_toggle.focus_mode = Control.FOCUS_ALL
	var coop_button = get_node_or_null("%CoopButton")
	if coop_button != null:
		var font = coop_button.get_font("font")
		if font != null:
			_toggle.add_font_override("font", font)
		if coop_button.theme != null:
			_toggle.theme = coop_button.theme
	_set_toggle_pressed(_enabled)
	_toggle.connect("toggled", self, "_on_cursed_toggled")

	var host = get("_run_options_panel_content")
	if host == null:
		host = get_node_or_null("%RunOptionsPanel/MarginContainer/VBoxContainer/VBoxContainer")
	if host == null:
		ModLoaderLog.info(
			"Run options panel was not found. Placing the curse toggle on the selection root.",
			FASTEDDIE_ROTTENPOTATOES_UI_LOG
		)
		host = self
		_toggle.rect_position = Vector2(24, 24)
	host.add_child(_toggle)


func _set_toggle_pressed(pressed: bool) -> void:
	if _toggle == null:
		return
	_syncing = true
	if _toggle.has_method("set_pressed_no_signal"):
		_toggle.set_pressed_no_signal(pressed)
	else:
		_toggle.pressed = pressed
	_syncing = false


func _on_cursed_toggled(button_pressed: bool) -> void:
	if _syncing:
		return
	_enabled = button_pressed
	_toggle.text = _state_text()
	var err: int = _store().save_enabled(_enabled)
	if err != OK:
		ModLoaderLog.info("Could not save the curse toggle (error %s)." % str(err), FASTEDDIE_ROTTENPOTATOES_UI_LOG)
	if _curse_service != null:
		_curse_service.clear_cache()
	_refresh_open_cards()


func _sync_toggle() -> void:
	if _toggle == null:
		return
	_ensure_settings()
	var show: bool = _curse().can_curse() and not _is_coop()
	var was_visible: bool = _toggle.visible
	if not show and _toggle.has_focus():
		var above = _first_visible(["%CoopButton", "%BanButton", "%EndlessButton"])
		if above != null:
			above.grab_focus()
	_toggle.visible = show
	_toggle.focus_mode = Control.FOCUS_ALL if show else Control.FOCUS_NONE
	_set_toggle_pressed(_enabled)
	_toggle.text = _state_text()
	if show and not _focus_linked:
		_link_focus()
	elif not show and was_visible:
		_unlink_focus()
		_focus_retry_used = false


func _state_text() -> String:
	return "Rotten"


# Coop sits above this toggle. The first focusable child of %Inventory1 is the
# cell under it. Point only those two vertical neighbours at the toggle.
# Do not rewrite the grid's left/right neighbours, and do not point at the
# Inventory1 container: its focus_mode does not accept the d-pad.
func _link_focus() -> void:
	_unlink_focus()
	if _toggle == null or not _toggle.visible:
		return
	var above = _first_visible(["%CoopButton", "%BanButton", "%EndlessButton"])
	var below: Control = _first_grid_element()
	var toggle_path: NodePath = _toggle.get_path()
	_toggle.focus_neighbour_left = toggle_path
	_toggle.focus_neighbour_right = toggle_path
	if above != null:
		_set_neighbour(above, "focus_neighbour_bottom", toggle_path)
		_toggle.focus_neighbour_top = above.get_path()
		_toggle.focus_previous = above.get_path()
	if below != null:
		_link_grid_top_row(toggle_path)
		_toggle.focus_neighbour_bottom = below.get_path()
		_toggle.focus_next = below.get_path()
		_focus_linked = true
	else:
		_toggle.focus_neighbour_bottom = toggle_path
		_toggle.focus_next = toggle_path
		if not _focus_retry_used:
			_focus_retry_used = true
			call_deferred("_link_focus_if_needed")


func _link_focus_if_needed() -> void:
	if _focus_linked or _toggle == null or not _toggle.visible:
		return
	if _first_grid_element() == null:
		return
	_link_focus()


# The grid (Inventory) rewrites its children's neighbours whenever its elements
# change: the top row copies the Inventory1 container's own focus_neighbour_top.
# Linking the container keeps the top row pointing at the toggle after a rebuild.
# Only the top row is linked, so lower rows keep moving up inside the grid.
func _link_grid_top_row(toggle_path: NodePath) -> void:
	var inventory = get_node_or_null("%Inventory1")
	if inventory == null:
		return
	_set_neighbour(inventory, "focus_neighbour_top", toggle_path)
	var columns = inventory.get("columns")
	var per_row: int = int(columns) if columns != null and int(columns) > 0 else 1
	var children = inventory.get_children()
	for i in range(min(per_row, children.size())):
		var child = children[i]
		if child is Control:
			_set_neighbour(child, "focus_neighbour_top", toggle_path)
	if not inventory.is_connected("elements_changed", self, "_on_grid_elements_changed"):
		inventory.connect("elements_changed", self, "_on_grid_elements_changed")


func _on_grid_elements_changed() -> void:
	# The grid queues its own neighbour rewrite; relink after it has run.
	if _toggle == null or not _toggle.visible:
		return
	call_deferred("_relink_grid_after_rewrite")


func _relink_grid_after_rewrite() -> void:
	if _toggle == null or not _toggle.visible or not _focus_linked:
		return
	_link_focus()


func _unlink_focus() -> void:
	var inventory = get_node_or_null("%Inventory1")
	if inventory != null and inventory.is_connected("elements_changed", self, "_on_grid_elements_changed"):
		inventory.disconnect("elements_changed", self, "_on_grid_elements_changed")
	for link in _focus_links:
		var control = link[0]
		if control != null and is_instance_valid(control):
			control.set(link[1], link[2])
	_focus_links.clear()
	_focus_linked = false


func _first_visible(paths: Array):
	for path in paths:
		var node = get_node_or_null(path)
		if node != null and node.visible:
			return node
	return null


func _first_grid_element() -> Control:
	var inventory = get_node_or_null("%Inventory1")
	if inventory == null:
		return null
	for child in inventory.get_children():
		if not child is Control:
			continue
		if child.focus_mode == Control.FOCUS_NONE:
			continue
		return child
	return null


func _set_neighbour(control: Control, which: String, target: NodePath) -> void:
	var old = control.get(which)
	_focus_links.append([control, which, old])
	control.set(which, target)


func _mod_dir() -> String:
	return ModLoaderMod.get_unpacked_dir().plus_file(MOD_ID)


func _store() -> Reference:
	if _settings_store == null:
		_settings_store = load(_mod_dir().plus_file("toggle_settings.gd")).new()
	return _settings_store


func _curse() -> Reference:
	if _curse_service == null:
		_curse_service = load(_mod_dir().plus_file("curse_service.gd")).new()
	return _curse_service

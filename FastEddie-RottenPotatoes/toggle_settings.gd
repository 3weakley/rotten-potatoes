extends Reference

# Curse Character toggle for Character Selection, on or off.
# user://fasteddie_rotten_potatoes.cfg
# project.godot sets use_custom_user_dir, so this is %APPDATA%\Brotato\
# on Windows, in the editor and in the Steam build.
# Section [rotten_potatoes], bool "enabled".
# Older files are migrated once and rewritten with only "enabled":
#   int "level" (1.1.x slider): 1 or more -> enabled
#   bool "cursed" (1.0.x toggle): true -> enabled

const CONFIG_PATH := "user://fasteddie_rotten_potatoes.cfg"
const SECTION := "rotten_potatoes"
const ENABLED_KEY := "enabled"
const LEVEL_KEY := "level"
const LEGACY_KEY := "cursed"

func load_enabled() -> bool:
	var config := ConfigFile.new()
	var err: int = config.load(CONFIG_PATH)
	if err != OK:
		return false
	if config.has_section_key(SECTION, ENABLED_KEY):
		return _as_bool(config.get_value(SECTION, ENABLED_KEY, false))
	if config.has_section_key(SECTION, LEVEL_KEY):
		var from_level: bool = _level_to_bool(config.get_value(SECTION, LEVEL_KEY, 0))
		save_enabled(from_level)
		return from_level
	if config.has_section_key(SECTION, LEGACY_KEY):
		var from_legacy: bool = _as_bool(config.get_value(SECTION, LEGACY_KEY, false))
		save_enabled(from_legacy)
		return from_legacy
	return false


func save_enabled(enabled: bool) -> int:
	var config := ConfigFile.new()
	var err: int = config.load(CONFIG_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		config = ConfigFile.new()
	config.set_value(SECTION, ENABLED_KEY, enabled)
	if config.has_section_key(SECTION, LEVEL_KEY):
		config.erase_section_key(SECTION, LEVEL_KEY)
	if config.has_section_key(SECTION, LEGACY_KEY):
		config.erase_section_key(SECTION, LEGACY_KEY)
	return config.save(CONFIG_PATH)


func _level_to_bool(value) -> bool:
	if typeof(value) == TYPE_BOOL:
		return value
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_REAL:
		return float(value) >= 1.0
	if typeof(value) == TYPE_STRING:
		return value.is_valid_float() and float(value) >= 1.0
	return false


func _as_bool(value) -> bool:
	if typeof(value) == TYPE_BOOL:
		return value
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_REAL:
		return float(value) != 0.0
	if typeof(value) == TYPE_STRING:
		return value.to_lower() == "true" or value == "1"
	return false

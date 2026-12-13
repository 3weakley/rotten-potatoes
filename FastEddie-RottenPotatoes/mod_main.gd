extends Node

const FASTEDDIE_ROTTENPOTATOES_DIR := "FastEddie-RottenPotatoes"
const FASTEDDIE_ROTTENPOTATOES_LOG := "FastEddie-RottenPotatoes:Main"

# Entry point. The loader calls _init() while it is still starting, before
# RunData and ProgressData exist, so this function only registers extensions.
func _init() -> void:
	var mod_dir := ModLoaderMod.get_unpacked_dir().plus_file(FASTEDDIE_ROTTENPOTATOES_DIR)
	# Character selection is where the curse is applied and where the button lives.
	# No progress_data.gd extension: curse_item is called later, from the selection
	# screen, after DLC packs have loaded. CurseEverything only extends
	# progress_data.gd because it also replaces res://dlcs/dlc_1/dlc_1_data.gd.
	ModLoaderMod.install_script_extension(
		mod_dir.plus_file("extensions/ui/menus/run/character_selection.gd")
	)


func _ready() -> void:
	ModLoaderLog.info("Loaded.", FASTEDDIE_ROTTENPOTATOES_LOG)

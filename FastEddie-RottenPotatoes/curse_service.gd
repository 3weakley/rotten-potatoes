extends Reference

# Fixed 1.5x curse for Brotato 1.2.0.6 (Rotten Potatoes 1.2.0).
# dlc_1_data.gd _get_cursed_item_effect_modifier(turn_randomization_off, min_modifier):
#   random_modifier = 0 and wave_basis = 0 when turn_randomization_off is true
#   percent = 40 + 2 * min(20, 0 - 1) + 0 = 38
#   return max(min_modifier, 38 / 100.0)
# Passing true and min_modifier 0.5 returns max(0.5, 0.38) = 0.5 for every effect,
# so there is no random roll and the curse is exactly 1.5x.
#
# Starting Curse stat: curse_item appends "+1 Curse" (round(max(1, 0.04 * price *
# (1 + m))), price 1) unless the item already has an effect whose key is
# stat_curse. When it appended that +1, it is changed to +5. When the character
# has its own plain "+N Curse" effect (Sailor: +25, boosted to +38 at 1.5x),
# +5 is added on top of it. Characters whose stat_curse effects are not a plain
# starting Curse (Creature, Romantic: weapon scaling, per level, end of wave)
# get no +1 from the game, so a plain +5 Curse effect is added.

const FASTEDDIE_ROTTENPOTATOES_CURSE_LOG := "FastEddie-RottenPotatoes:Curse"
const ABYSSAL_TERRORS_ID := "abyssal_terrors"
const MUTANT_ID := "character_mutant"
const XP_EFFECT_KEY := "next_level_xp_needed"
const XP_FLOOR := -99
const CURSE_STAT_KEY := "stat_curse"
const CURSE_MODIFIER := 0.5
const STARTING_CURSE := 5
const STORAGE_SUM := 0
const SIGN_OVERRIDE := 5

var _cache := {}
var _logged := {}


func clear_cache() -> void:
	_cache.clear()


func can_curse() -> bool:
	if not ProgressData.has_method("is_curse_active"):
		_log_once("curse_api", "ProgressData.is_curse_active is missing. Rotten Potatoes is doing nothing.")
		return false
	if ProgressData.is_curse_active():
		return true
	_log_inactive_reason()
	return false


func _log_inactive_reason() -> void:
	if ProgressData.has_method("is_dlc_available") and not ProgressData.is_dlc_available(ABYSSAL_TERRORS_ID):
		_log_once("dlc_off", "Abyssal Terrors is not available. Rotten Potatoes is doing nothing.")
		return
	if ProgressData.has_method("has_item_set") and not ProgressData.has_item_set(ABYSSAL_TERRORS_ID):
		_log_once("item_set_off", "The Abyssal Terrors item set is off. Rotten Potatoes is doing nothing.")
		return
	_log_once("curse_switch_off", "The Item Sets Curse switch is off. Rotten Potatoes is doing nothing.")


# Same cursed resource for one character while the toggle stays on.
# Always pass the uncursed character: curse_item returns its input unchanged
# when is_cursed is already set.
func cursed_character(character, player_index: int):
	if character == null:
		return character
	var key: String = "%s:%s:%s" % [player_index, str(character.get("my_id")), str(character.get("my_id_hash"))]
	if _cache.has(key):
		return _cache[key]
	var cursed = _curse_once(character, player_index)
	_cache[key] = cursed
	return cursed


func _curse_once(character, player_index: int):
	if character.get("is_cursed") == true:
		var copy = character.duplicate(true)
		_clamp_mutant_xp(copy)
		return copy

	var dlc = _dlc_data()
	if dlc == null or not dlc.has_method("curse_item"):
		_log_once("curse_item_missing", "Abyssal Terrors curse_item is missing. The character is left unchanged.")
		return character

	# true turns randomization off. The fourth argument is min_modifier.
	var cursed = dlc.curse_item(character, player_index, true, CURSE_MODIFIER)
	if cursed == null or cursed == character:
		_log_once(
			"curse_refused_%s" % str(character.get("my_id")),
			"curse_item left %s unchanged. can_item_be_cursed is false when is_cursed, is_meca, or is_mutant is set." % str(character.get("my_id"))
		)
		return character
	_set_starting_curse(character, cursed)
	_restore_starting_counts(character, cursed)
	_clamp_mutant_xp(cursed)
	return cursed


func _dlc_data():
	if not ItemService.has_method("get_dlc_data_by_id"):
		return null
	return ItemService.get_dlc_data_by_id(ABYSSAL_TERRORS_ID)


# curse_item boosts "good" effects, and a starting item/weapon count is stored as
# the value of a KEY_VALUE effect (custom_key starting_item, cursed_starting_item,
# starting_weapon, cursed_starting_weapon). At 1.5x a count of 1 becomes 2 and 2
# becomes 3, so RunData.add_starting_items_and_weapons would hand out extra copies
# (Creature: cursed_starting_item Fish Hook 1 -> 2, two cursed Fish Hooks).
# Put those counts back to the uncursed character's values. Creature's hook is
# still given as the cursed Fish Hook, because the game curses cursed_starting_item
# entries itself when it adds them.
const STARTING_COUNT_KEYS := ["starting_item", "cursed_starting_item", "starting_weapon", "cursed_starting_weapon"]


func _restore_starting_counts(original, cursed) -> void:
	var original_effects = original.get("effects")
	var effects = cursed.get("effects")
	if typeof(original_effects) != TYPE_ARRAY or typeof(effects) != TYPE_ARRAY:
		return
	var wanted := {}
	for effect in original_effects:
		if effect == null or not _is_starting_count_effect(effect):
			continue
		var k: String = str(effect.get("custom_key")) + ":" + str(effect.get("key"))
		wanted[k] = effect.get("value")
	if wanted.empty():
		return
	for effect in effects:
		if effect == null or not _is_starting_count_effect(effect):
			continue
		var k: String = str(effect.get("custom_key")) + ":" + str(effect.get("key"))
		if wanted.has(k) and effect.get("value") != wanted[k]:
			ModLoaderLog.info(
				"Kept %s %s count at %s (curse had raised it to %s) for %s." % [str(effect.get("key")), str(effect.get("custom_key")), str(wanted[k]), str(effect.get("value")), str(original.get("my_id"))],
				FASTEDDIE_ROTTENPOTATOES_CURSE_LOG
			)
			effect.value = wanted[k]


func _is_starting_count_effect(effect) -> bool:
	var custom = effect.get("custom_key")
	if custom == null:
		return false
	return str(custom) in STARTING_COUNT_KEYS


# A plain starting Curse effect: key stat_curse, no custom key, summed.
func _is_plain_curse_effect(effect) -> bool:
	if effect == null:
		return false
	var is_curse: bool = str(effect.get("key")) == CURSE_STAT_KEY
	if not is_curse and effect.get("key_hash") == Keys.stat_curse_hash:
		is_curse = true
	if not is_curse:
		return false
	var custom = effect.get("custom_key")
	if custom != null and str(custom) != "":
		return false
	var storage = effect.get("storage_method")
	if storage != null and int(storage) != STORAGE_SUM:
		return false
	return true


# Any effect whose key is stat_curse, plain or not. curse_item skips its +1
# when the item has one of these.
func _has_curse_key_effect(character) -> bool:
	var effects = character.get("effects")
	if typeof(effects) != TYPE_ARRAY:
		return false
	for effect in effects:
		if effect == null:
			continue
		if str(effect.get("key")) == CURSE_STAT_KEY or effect.get("key_hash") == Keys.stat_curse_hash:
			return true
	return false


func _set_starting_curse(original, cursed) -> void:
	var effects = cursed.get("effects")
	if typeof(effects) != TYPE_ARRAY:
		_log_once("curse_effects", "Cursed character has no effects array. Starting Curse left unchanged.")
		return

	var own_plain: bool = false
	var original_effects = original.get("effects")
	if typeof(original_effects) == TYPE_ARRAY:
		for effect in original_effects:
			if _is_plain_curse_effect(effect):
				own_plain = true
				break

	if own_plain:
		# Own Curse (already boosted 1.5x by the game) plus the 5 base.
		var added := false
		for effect in effects:
			if _is_plain_curse_effect(effect):
				effect.value = int(effect.value) + STARTING_CURSE
				added = true
				break
		if not added:
			_append_curse_effect(cursed, STARTING_CURSE)
		return

	if not _has_curse_key_effect(original):
		# The game appended its +1 Curse. Make it +5.
		for i in range(effects.size() - 1, -1, -1):
			if _is_plain_curse_effect(effects[i]):
				effects[i].value = STARTING_CURSE
				return
		_append_curse_effect(cursed, STARTING_CURSE)
		return

	# Only non-plain stat_curse effects (Creature, Romantic): no +1 was added.
	_append_curse_effect(cursed, STARTING_CURSE)


func _append_curse_effect(cursed, value: int) -> void:
	var template = null
	var effects = cursed.get("effects")
	for effect in effects:
		if effect != null and effect.get_script() != null:
			template = effect
			break
	var new_effect = null
	if template != null and str(template.get_script().resource_path) == "res://items/global/effect.gd":
		new_effect = template.get_script().new()
	else:
		var effect_script = load("res://items/global/effect.gd")
		if effect_script != null:
			new_effect = effect_script.new()
	if new_effect == null:
		_log_once("curse_effect_new", "Could not create a Curse effect. Starting Curse left unchanged.")
		return
	new_effect.key = CURSE_STAT_KEY
	new_effect.key_hash = Keys.stat_curse_hash
	new_effect.value = value
	new_effect.effect_sign = SIGN_OVERRIDE
	var updated: Array = effects.duplicate()
	updated.append(new_effect)
	cursed.effects = updated


func _clamp_mutant_xp(character) -> void:
	if not _is_mutant(character):
		return
	var effects = character.get("effects")
	if typeof(effects) != TYPE_ARRAY:
		_log_once("mutant_effects", "Mutant has no effects array. XP clamp skipped.")
		return

	var found := false
	for effect in effects:
		if effect == null or not _is_xp_effect(effect):
			continue
		found = true
		var value = effect.get("value")
		if value == null:
			continue
		if value < XP_FLOOR:
			effect.value = XP_FLOOR
			ModLoaderLog.info(
				"Clamped Mutant %s from %s to %s." % [XP_EFFECT_KEY, str(value), str(XP_FLOOR)],
				FASTEDDIE_ROTTENPOTATOES_CURSE_LOG
			)
	if not found:
		_log_once("mutant_xp_missing", "Cursed Mutant had no next_level_xp_needed effect. XP clamp did nothing.")


func _is_mutant(character) -> bool:
	return str(character.get("my_id")) == MUTANT_ID


func _is_xp_effect(effect) -> bool:
	if str(effect.get("key")) == XP_EFFECT_KEY:
		return true
	return effect.get("key_hash") == Keys.next_level_xp_needed_hash


func _log_once(key: String, message: String) -> void:
	if _logged.has(key):
		return
	_logged[key] = true
	ModLoaderLog.info(message, FASTEDDIE_ROTTENPOTATOES_CURSE_LOG)

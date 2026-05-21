extends "res://singletons/music_manager.gd"

const MOD_LOG_NAME := "DayMoniakk-CustomMusicMod:MusicManagerEx"

var is_mod_active := true
var music_hook: Node

func _ready() -> void:
	music_hook = get_tree().root.get_node_or_null("ModLoader/DayMoniakk-CustomMusicMod/MusicHook")
	
	if music_hook:
		is_mod_active = music_hook.get_is_mod_active()
		if is_mod_active:
			ModLoaderLog.info("Music manager hooked to music hook.", MOD_LOG_NAME)
		else:
			ModLoaderLog.warning("Mod is currently deactivated.", MOD_LOG_NAME)
	else:
		ModLoaderLog.error("Couldn't find music hook.", MOD_LOG_NAME)

func set_shuffled_tracks() -> void :
	if not is_mod_active:
		.set_shuffled_tracks()
		return
	
	shuffled_tracks = music_hook.get_next_tracks()

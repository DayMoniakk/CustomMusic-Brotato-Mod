extends Node


const MOD_NAME := "DayMoniakk-CustomMusicMod"
const MOD_LOG_NAME := "DayMoniakk-CustomMusicMod:Main"

var mod_dir_path := ""
var extensions_dir_path := ""

func _init() -> void:
	mod_dir_path = ModLoaderMod.get_unpacked_dir().plus_file(MOD_NAME)
	
	# Load config
	var config_handler: Node = load(mod_dir_path.plus_file("config_handler.gd")).new()
	config_handler.name = "ConfigHandler"
	add_child(config_handler)
	
	# Load music hook
	var music_hook: Node = load(mod_dir_path.plus_file("music_hook.gd")).new(config_handler)
	music_hook.name = "MusicHook"
	add_child(music_hook)
	
	# Add extensions
	install_script_extensions()


func install_script_extensions() -> void:
	extensions_dir_path = mod_dir_path.plus_file("extensions")
	ModLoaderMod.install_script_extension(extensions_dir_path.plus_file("music_manager.gd"))


func _ready() -> void:
	ModLoaderLog.info("Ready!", MOD_LOG_NAME)

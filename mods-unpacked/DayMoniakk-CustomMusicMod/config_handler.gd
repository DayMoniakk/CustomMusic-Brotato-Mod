extends Node

const MOD_NAME := "DayMoniakk-CustomMusicMod"
const CONFIG_NAME = "config"
const MOD_LOG_NAME := "DayMoniakk-CustomMusicMod:ConfigHandler"

const DEFAULT_CONFIG: = {
	"Enable Custom Music": true,
	"Use Custom Music Folder": false,
	"Custom Music Folder Path": "C:\\Your_Username\\Your Music Folder",
	"Streaming Chunk Size": 2
	}

var config: ModConfig = null

func _init() -> void:
	var configs := ModLoaderConfig.get_configs(MOD_NAME)
	if configs.has(CONFIG_NAME):
		config = ModLoaderConfig.get_config(MOD_NAME, CONFIG_NAME)
		ModLoaderLog.info("Found config file.", MOD_LOG_NAME)
	else:
		config = ModLoaderConfig.create_config(MOD_NAME, CONFIG_NAME, DEFAULT_CONFIG)
		ModLoaderLog.info("Config file was not found, created one.", MOD_LOG_NAME)

func get_setting(key: String):
	if config.data.has(key):
		return config.data[key]
	else:
		ModLoaderLog.error("Couldn't find config setting \"%s\"" % key, MOD_LOG_NAME)
		return ""

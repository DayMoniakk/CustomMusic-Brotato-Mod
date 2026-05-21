extends Node

const MOD_LOG_NAME := "DayMoniakk-CustomMusicMod:MusicHook"

var config_handler: Node
var is_mod_active := true
var available_tracks: Array
var shuffled_tracks: Array
var last_track: String
var streaming_chunk_size: int

func _init(_config_handler: Node) -> void:
	config_handler = _config_handler
	
	if config_handler:
		if config_handler.get_setting("Enable Custom Music") == false:
			is_mod_active = false
			ModLoaderLog.info("Custom music was disabled in the config.", MOD_LOG_NAME)
		else:
			streaming_chunk_size = config_handler.get_setting("Streaming Chunk Size")
			randomize()
			scan_tracks()
	else:
		is_mod_active = false
		ModLoaderLog.error("Couldn't find config handler.", MOD_LOG_NAME)

func get_is_mod_active() -> bool:
	return is_mod_active

func scan_tracks() -> void:
	ModLoaderLog.info("Initiliazing custom music folder scan...", MOD_LOG_NAME)
	
	var use_custom_path: bool = config_handler.get_setting("Use Custom Music Folder")
	var path: String = ""
	var dir := Directory.new()
	
	if use_custom_path:
		path = config_handler.get_setting("Custom Music Folder Path")
		if not dir.dir_exists(path):
			is_mod_active = false
			ModLoaderLog.error("Custom music folder is enabled but the folder \"%s\" was not found." % path, MOD_LOG_NAME)
			return
	else:
		path = OS.get_executable_path().get_base_dir().plus_file("Custom Music")
		if not dir.dir_exists(path):
			ModLoaderLog.info("The folder \"%s\" was not found, creating one." % path, MOD_LOG_NAME)
			var err := dir.make_dir(path)
			if err != OK:
				is_mod_active = false
				ModLoaderLog.error("Folder creation failed at path \"%s\" (error: %s)" % [ path, err], MOD_LOG_NAME)
				return
	
	ModLoaderLog.info("Folder scanning started...", MOD_LOG_NAME)
	dir.open(path)
	dir.list_dir_begin()
	
	var file := dir.get_next()
	while file != "":
		if file.get_extension() == "ogg":
			var full_path := path.plus_file(file)
			ModLoaderLog.info("Found file \"%s\"" % full_path, MOD_LOG_NAME)
			available_tracks.push_back(full_path)
		
		file = dir.get_next()
	
	dir.list_dir_end()
	
	if available_tracks.size() == 0:
		is_mod_active = false
		ModLoaderLog.warning("No ogg tracks found in the folder \"%s\", mod disabled." % path, MOD_LOG_NAME)
	elif available_tracks.size() > 1:
		ModLoaderLog.info("Successfuly loaded %s tracks." % available_tracks.size(), MOD_LOG_NAME)
	else:
		ModLoaderLog.warning("Successfuly loaded 1 track, the single song will loop indefinitely.", MOD_LOG_NAME)

func get_next_tracks() -> Array:
	ModLoaderLog.info("Getting new tracks with streaming chunk size of %s." % streaming_chunk_size, MOD_LOG_NAME)
	
	if shuffled_tracks.size() == 0 or shuffled_tracks.size() < streaming_chunk_size:
		ModLoaderLog.info("Not enough tracks available, reshuffling thtough %s available tracks..." % available_tracks.size(), MOD_LOG_NAME)
		shuffled_tracks = available_tracks.duplicate()
		shuffled_tracks.shuffle()
		
		if last_track != "":
			if last_track == shuffled_tracks[0]:
				var repeated_track: String = shuffled_tracks[0]
				shuffled_tracks.remove(0)
				shuffled_tracks.push_back(repeated_track)
				ModLoaderLog.info("Prevented from playing the same song twice in a row.", MOD_LOG_NAME)
		
		last_track = shuffled_tracks[shuffled_tracks.size() - 1]
	
	var tracks := []
	for i in range(streaming_chunk_size):
		if shuffled_tracks.size() > i:
			ModLoaderLog.info("Preloading \"%s\"" % shuffled_tracks[i], MOD_LOG_NAME)
			var loaded_track := load_ogg_file(shuffled_tracks[i])
			tracks.push_back(loaded_track)
		else:
			ModLoaderLog.warning("Shuffled tracks is smaller than streaming chunk size. Either you don't have any songs or the chunk size is set to an abdsurd amount.", MOD_LOG_NAME)
			break
	
	# It looks clunky to it twice but I cannot risk modifying the array while still reading it
	for i in range(streaming_chunk_size):
		if shuffled_tracks.size() > i:
			shuffled_tracks.remove(0)
	
	ModLoaderLog.info("Removed %s from the available track list." % streaming_chunk_size, MOD_LOG_NAME)
		
	return tracks

func load_ogg_file(path: String) -> AudioStreamOGGVorbis:
	var file := File.new()
	
	if file.file_exists(path):
		var err := file.open(path, File.READ)
		
		if err != OK:
			ModLoaderLog.error("Failed to read file \"%s\", error code: %s." % [ path, err ], MOD_LOG_NAME)
			return null

		var bytes: PoolByteArray = file.get_buffer(file.get_len())
		file.close()
		
		if bytes.size() == 0:
			ModLoaderLog.error("Bytes for file \"%s\" are empty." % path, MOD_LOG_NAME)
			return null
		
		var stream := AudioStreamOGGVorbis.new()
		stream.data = bytes
		return stream
	else:
		ModLoaderLog.error("Failed to load file \"%s\" because it doesn't exist." % path, MOD_LOG_NAME)
		return null

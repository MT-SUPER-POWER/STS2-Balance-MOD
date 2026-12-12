extends Node

# Standalone preview only. PlayerCmd and SfxCmd handle these sounds in a run.
const GOLD := "event:/sfx/ui/gold/gold_%d"
const LIBRARY := "libGodotFmod.windows.template_release.x86_64.dll"
var server: Object
var banks := []
var sounds: Array[Object] = []

func setup(pack: String) -> void:
	# Only use the installation explicitly configured in STS2_GAME_PCK or
	# Directory.Build.props. Never load a DLL next to a file picked in the dialog.
	if pack.is_empty() or OS.get_name() != "Windows":
		return
	if not Engine.has_singleton("FmodServer"):
		var path := pack.replace("\\", "/").get_base_dir().path_join(LIBRARY)
		if not FileAccess.file_exists(path):
			return
		var ext := "user://event_audio_preview.gdextension"
		var cfg := ConfigFile.new()
		cfg.set_value("configuration", "entry_symbol", "fmod_library_init")
		cfg.set_value("configuration", "compatibility_minimum", "4.5")
		cfg.set_value("libraries", "windows.x86_64", path)
		if cfg.save(ext) != OK:
			return
		ProjectSettings.set_setting("Fmod/General/is_live_update_enabled", false)
		ProjectSettings.set_setting("Fmod/General/banks_path", "res://banks/desktop")
		if GDExtensionManager.load_extension(ext) != GDExtensionManager.LOAD_STATUS_OK:
			return
	server = Engine.get_singleton("FmodServer")
	if server and not server.check_event_path(GOLD % 3):
		for bank in ["Master.strings", "Master", "sfx"]:
			banks.append(server.load_bank("res://banks/desktop/" + bank + ".bank", 0))

func _process(_delta: float) -> void:
	if server:
		server.update()

func play(size: int, gain: float) -> void:
	var path := GOLD % size
	if server and server.check_event_path(path):
		var sound: Object = server.create_event_instance(path)
		sound.set_volume(gain)
		sound.start()
		sounds.append(sound)

func stop() -> void:
	for sound in sounds:
		sound.stop(1)
		sound.release()
	sounds.clear()

func _exit_tree() -> void:
	stop()

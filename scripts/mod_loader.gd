extends RefCounted
## Resource-pack manager. Only install packs you trust.
## Packs already loaded by Godot cannot be unloaded until the application restarts.

const MOD_ROOT := "user://mods"
const ENABLED_DIR := "user://mods/enabled"
const DISABLED_DIR := "user://mods/disabled"

static func _ensure_directories() -> bool:
	for folder in [MOD_ROOT, ENABLED_DIR, DISABLED_DIR]:
		var err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		if err != OK and err != ERR_ALREADY_EXISTS:
			push_warning("Could not create mod folder: " + folder)
			return false
	return true

static func install_pck(source_path: String) -> String:
	if source_path.is_empty() or not source_path.to_lower().ends_with(".pck"):
		return "CHOOSE A .PCK FILE"
	if not FileAccess.file_exists(source_path):
		return "MOD FILE NOT FOUND"
	if not _ensure_directories():
		return "CANNOT CREATE MOD FOLDERS"
	var file_name := source_path.get_file()
	var destination := ENABLED_DIR.path_join(file_name)
	if FileAccess.file_exists(destination) or FileAccess.file_exists(DISABLED_DIR.path_join(file_name)):
		return "MOD ALREADY INSTALLED: " + file_name
	var copy_error := DirAccess.copy_absolute(source_path, ProjectSettings.globalize_path(destination))
	if copy_error != OK:
		return "COPY FAILED: " + error_string(copy_error)
	if not ProjectSettings.load_resource_pack(destination, true):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(destination))
		return "PACK FAILED TO LOAD"
	return "INSTALLED AND ENABLED: " + file_name

static func get_mod_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if not _ensure_directories():
		return entries
	_append_folder_entries(entries, ENABLED_DIR, true)
	_append_folder_entries(entries, DISABLED_DIR, false)
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["name"]).to_lower() < String(b["name"]).to_lower())
	return entries

static func _append_folder_entries(entries: Array[Dictionary], folder: String, enabled: bool) -> void:
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.to_lower().ends_with(".pck"):
			entries.append({"name": file_name, "enabled": enabled})
		file_name = dir.get_next()
	dir.list_dir_end()

static func set_mod_enabled(file_name: String, enabled: bool) -> String:
	if file_name.is_empty() or file_name.get_file() != file_name or not file_name.to_lower().ends_with(".pck"):
		return "INVALID MOD NAME"
	if not _ensure_directories():
		return "CANNOT ACCESS MOD FOLDERS"
	var source := (DISABLED_DIR if enabled else ENABLED_DIR).path_join(file_name)
	var destination := (ENABLED_DIR if enabled else DISABLED_DIR).path_join(file_name)
	if not FileAccess.file_exists(source):
		return "MOD FILE NOT FOUND"
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(source), ProjectSettings.globalize_path(destination))
	if err != OK:
		return "MOVE FAILED: " + error_string(err)
	if enabled:
		if not ProjectSettings.load_resource_pack(destination, true):
			DirAccess.rename_absolute(ProjectSettings.globalize_path(destination), ProjectSettings.globalize_path(source))
			return "PACK FAILED TO LOAD"
		return "ENABLED: " + file_name
	return "DISABLED FOR NEXT LAUNCH: " + file_name

static func uninstall_mod(file_name: String) -> String:
	if file_name.is_empty() or file_name.get_file() != file_name or not file_name.to_lower().ends_with(".pck"):
		return "INVALID MOD NAME"
	var removed := false
	for folder in [ENABLED_DIR, DISABLED_DIR]:
		var path := folder.path_join(file_name)
		if FileAccess.file_exists(path):
			var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if err != OK:
				return "UNINSTALL FAILED: " + error_string(err)
			removed = true
	if not removed:
		return "MOD FILE NOT FOUND"
	return "UNINSTALLED: " + file_name + " (RESTART TO FULLY REMOVE)"

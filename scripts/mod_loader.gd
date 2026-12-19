extends RefCounted
## Installs trusted Godot resource packs. Packs cannot be unloaded at runtime.

const MOD_DIRECTORY := "user://mods"

static func install_pck(path: String) -> String:
	if path.is_empty() or not path.to_lower().ends_with(".pck"):
		return "SELECT A .PCK FILE"
	if not FileAccess.file_exists(path):
		return "MOD FILE NOT FOUND"
	var dir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MOD_DIRECTORY))
	if dir_error != OK:
		return "CANNOT CREATE MOD FOLDER: " + error_string(dir_error)
	var destination := MOD_DIRECTORY.path_join(path.get_file())
	if FileAccess.file_exists(destination):
		return "MOD ALREADY EXISTS: " + path.get_file()
	var copy_error := DirAccess.copy_absolute(path, ProjectSettings.globalize_path(destination))
	if copy_error != OK:
		return "COPY FAILED: " + error_string(copy_error)
	if not ProjectSettings.load_resource_pack(destination, true):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(destination))
		return "PACK FAILED TO LOAD"
	return "INSTALLED: " + path.get_file() + " (RESTART TO APPLY)"

static func get_installed_mod_names() -> PackedStringArray:
	var names := PackedStringArray()
	var dir := DirAccess.open(MOD_DIRECTORY)
	if dir == null:
		return names
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.to_lower().ends_with(".pck"):
			names.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	names.sort()
	return names

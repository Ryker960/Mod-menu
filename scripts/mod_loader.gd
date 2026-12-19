extends Node
## Runtime .pck loader. Only install resource packs from sources you trust.

const MOD_DIRECTORY := "user://mods"

static func install_pck(path: String) -> String:
	if not FileAccess.file_exists(path):
		return "MOD FILE NOT FOUND"
	var dir := DirAccess.open("user://")
	if dir == null:
		return "CANNOT ACCESS USER STORAGE"
	dir.make_dir_recursive("mods")
	var destination := MOD_DIRECTORY.path_join(path.get_file())
	var copy_error := DirAccess.copy_absolute(path, destination)
	if copy_error != OK:
		return "COPY FAILED: " + error_string(copy_error)
	var loaded := ProjectSettings.load_resource_pack(destination, true)
	if not loaded:
		return "PACK FAILED TO LOAD"
	return "INSTALLED: " + path.get_file()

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
	return names

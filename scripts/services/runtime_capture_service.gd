extends RefCounted
class_name RuntimeCaptureService

const DEFAULT_CAPTURE_DIR := "res://work/runtime-captures"
const DEFAULT_CAPTURE_FILE := "latest.png"
const DEFAULT_CAPTURE_DELAY_FRAMES := 3

func startup_capture_enabled() -> bool:
	# Godot's headless display server has no renderable viewport texture.
	if DisplayServer.get_name() == "headless":
		return false
	var env_flag := OS.get_environment("CODEX_AUTO_CAPTURE").strip_edges().to_lower()
	if env_flag in ["0", "false", "off", "no"]:
		return false
	for arg in _capture_args():
		if arg == "--codex-no-capture":
			return false
	return OS.is_debug_build()

func startup_capture_path() -> String:
	for arg in _capture_args():
		if arg.begins_with("--codex-capture="):
			return ProjectSettings.globalize_path(arg.trim_prefix("--codex-capture="))
	return ProjectSettings.globalize_path("%s/%s" % [DEFAULT_CAPTURE_DIR, DEFAULT_CAPTURE_FILE])

func request_startup_capture(host: Node, viewport: Viewport) -> void:
	if not startup_capture_enabled():
		return
	_capture_async(host, viewport, startup_capture_path(), DEFAULT_CAPTURE_DELAY_FRAMES)

func capture_to_path(host: Node, viewport: Viewport, absolute_path: String, delay_frames: int = DEFAULT_CAPTURE_DELAY_FRAMES) -> String:
	return await _capture_async(host, viewport, absolute_path, delay_frames)

func _capture_async(host: Node, viewport: Viewport, absolute_path: String, delay_frames: int) -> String:
	if host == null or viewport == null:
		return ""
	for _frame in range(max(2, delay_frames + 1)):
		# 场景重载（选关/重开）后旧协程会在死树上恢复，必须在每次 await 前后校验
		if not is_instance_valid(host) or not host.is_inside_tree():
			return ""
		var tree := host.get_tree()
		if tree == null:
			return ""
		await tree.process_frame
	if not is_instance_valid(host) or not host.is_inside_tree():
		return ""
	if not is_instance_valid(viewport):
		return ""
	var image: Image = viewport.get_texture().get_image()
	if image == null or image.get_width() <= 0 or image.get_height() <= 0:
		push_warning("Runtime capture skipped: viewport image was empty.")
		return ""
	DirAccess.make_dir_recursive_absolute(absolute_path.get_base_dir())
	var save_error := image.save_png(absolute_path)
	if save_error != OK:
		push_warning("Runtime capture failed to save %s (err=%d)." % [absolute_path, save_error])
		return ""
	print("RUNTIME_CAPTURE_PASS: %s" % absolute_path)
	return absolute_path

func _capture_args() -> PackedStringArray:
	var args := PackedStringArray()
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--codex-"):
			args.append(arg)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--codex-") and not args.has(arg):
			args.append(arg)
	return args

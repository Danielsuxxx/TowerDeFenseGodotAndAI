extends SceneTree

const RuntimeCaptureService = preload("res://scripts/services/runtime_capture_service.gd")

func _init() -> void:
	var service := RuntimeCaptureService.new()
	var default_path := service.startup_capture_path()
	assert(default_path.ends_with("work/runtime-captures/latest.png"))
	assert(service.startup_capture_enabled())
	print("RUNTIME_CAPTURE_PROBE_PASS: startup capture defaults are enabled and resolve to the project capture folder.")
	quit(0)

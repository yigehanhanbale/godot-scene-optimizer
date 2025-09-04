@tool
extends EditorPlugin

var dock: Control
var scene_analyzer: Control

func _enter_tree():
	# Create scene optimizer panel
	dock = preload("res://addons/scene_optimizer/scene_optimizer_dock.tscn").instantiate()
	add_control_to_dock(1, dock)  # Use numeric value instead of enum
	
	# Create scene analyzer
	scene_analyzer = preload("res://addons/scene_optimizer/scene_analyzer.tscn").instantiate()
	add_control_to_dock(2, scene_analyzer)  # Use numeric value instead of enum
	
	print("Scene Optimizer extension loaded!")

func _exit_tree():
	# Clean up resources
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
	
	if scene_analyzer:
		remove_control_from_docks(scene_analyzer)
		scene_analyzer.queue_free()
	
	print("Scene Optimizer extension unloaded!")

func _has_main_screen():
	return false

func _get_plugin_name():
	return "Scene Optimizer"

func _get_plugin_description():
	return "A tool extension for optimizing Godot scene and node performance" 
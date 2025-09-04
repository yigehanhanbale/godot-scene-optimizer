@tool
extends Control

@onready var tree: Tree = $VBoxContainer/SceneTree
@onready var stats_label: Label = $VBoxContainer/StatsLabel
@onready var refresh_button: Button = $VBoxContainer/RefreshButton

var current_scene: Node
var tree_root: TreeItem

func _ready():
	refresh_button.pressed.connect(_on_refresh_pressed)
	_update_current_scene()

func _update_current_scene():
	current_scene = get_tree().edited_scene_root
	if current_scene:
		refresh_button.disabled = false
		_refresh_scene_tree()
	else:
		refresh_button.disabled = true
		tree.clear()
		stats_label.text = "没有找到当前场景"

func _on_refresh_pressed():
	_refresh_scene_tree()

func _refresh_scene_tree():
	if not current_scene:
		return
	
	tree.clear()
	tree_root = tree.create_item()
	tree_root.set_text(0, current_scene.name)
	tree_root.set_icon(0, preload("res://icon.svg"))
	
	# 递归构建场景树
	_build_scene_tree(current_scene, tree_root)
	
	# 更新统计信息
	_update_stats()

func _build_scene_tree(node: Node, tree_item: TreeItem):
	for child in node.get_children():
		var child_item = tree.create_item(tree_item)
		child_item.set_text(0, child.name)
		
		# 设置图标和颜色
		if child.get_script():
			child_item.set_icon(0, preload("res://icon.svg"))
			child_item.set_custom_color(0, Color.BLUE)
		
		if child is Sprite2D or child is TextureRect:
			child_item.set_custom_color(0, Color.GREEN)
		
		if child is AudioStreamPlayer or child is AudioStreamPlayer2D:
			child_item.set_custom_color(0, Color.YELLOW)
		
		if child is RigidBody2D or child is StaticBody2D:
			child_item.set_custom_color(0, Color.RED)
		
		# 递归处理子节点
		_build_scene_tree(child, child_item)

func _update_stats():
	if not current_scene:
		return
	
	var stats = _calculate_scene_stats(current_scene)
	
	stats_label.text = "场景统计信息：\n"
	stats_label.text += "总节点数：%d\n" % stats.total_nodes
	stats_label.text += "脚本节点：%d (%.1f%%)\n" % [stats.script_nodes, (float(stats.script_nodes) / stats.total_nodes) * 100]
	stats_label.text += "纹理节点：%d (%.1f%%)\n" % [stats.texture_nodes, (float(stats.texture_nodes) / stats.total_nodes) * 100]
	stats_label.text += "音频节点：%d (%.1f%%)\n" % [stats.audio_nodes, (float(stats.audio_nodes) / stats.total_nodes) * 100]
	stats_label.text += "物理节点：%d (%.1f%%)\n" % [stats.physics_nodes, (float(stats.physics_nodes) / stats.total_nodes) * 100]
	stats_label.text += "场景深度：%d\n" % stats.scene_depth
	stats_label.text += "性能评分：%s" % stats.performance_score

func _calculate_scene_stats(scene: Node) -> Dictionary:
	var stats = {
		"total_nodes": 0,
		"script_nodes": 0,
		"texture_nodes": 0,
		"audio_nodes": 0,
		"physics_nodes": 0,
		"scene_depth": 0,
		"performance_score": "未知"
	}
	
	stats.total_nodes = _count_nodes(scene)
	stats.script_nodes = _count_nodes_with_script(scene)
	stats.texture_nodes = _count_texture_nodes(scene)
	stats.audio_nodes = _count_audio_nodes(scene)
	stats.physics_nodes = _count_physics_nodes(scene)
	stats.scene_depth = _get_scene_depth(scene)
	stats.performance_score = _calculate_performance_score(stats)
	
	return stats

func _count_nodes(node: Node) -> int:
	var count = 1
	for child in node.get_children():
		count += _count_nodes(child)
	return count

func _count_nodes_with_script(node: Node) -> int:
	var count = 0
	if node.get_script():
		count = 1
	for child in node.get_children():
		count += _count_nodes_with_script(child)
	return count

func _count_texture_nodes(node: Node) -> int:
	var count = 0
	if node is Sprite2D or node is TextureRect or node is NinePatchRect:
		count = 1
	for child in node.get_children():
		count += _count_texture_nodes(child)
	return count

func _count_audio_nodes(node: Node) -> int:
	var count = 0
	if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
		count = 1
	for child in node.get_children():
		count += _count_audio_nodes(child)
	return count

func _count_physics_nodes(node: Node) -> int:
	var count = 0
	if node is RigidBody2D or node is RigidBody3D or node is StaticBody2D or node is StaticBody3D:
		count = 1
	for child in node.get_children():
		count += _count_physics_nodes(child)
	return count

func _get_scene_depth(node: Node, current_depth: int = 0) -> int:
	var max_depth = current_depth
	for child in node.get_children():
		var child_depth = _get_scene_depth(child, current_depth + 1)
		if child_depth > max_depth:
			max_depth = child_depth
	return max_depth

func _calculate_performance_score(results: Dictionary) -> String:
	var score = 100
	
	if results.total_nodes > 1000:
		score -= 20
	if results.script_nodes > 100:
		score -= 15
	if results.scene_depth > 10:
		score -= 10
	if results.texture_nodes > 50:
		score -= 10
	if results.physics_nodes > 100:
		score -= 15
	
	if score >= 80:
		return "优秀 (%d/100)" % score
	elif score >= 60:
		return "良好 (%d/100)" % score
	elif score >= 40:
		return "一般 (%d/100)" % score
	else:
		return "需要优化 (%d/100)" % score 
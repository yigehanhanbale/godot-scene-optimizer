@tool
extends Control

@onready var optimize_button: Button = $VBoxContainer/OptimizeButton
@onready var analyze_button: Button = $VBoxContainer/AnalyzeButton
@onready var results_text: TextEdit = $VBoxContainer/ResultsText
@onready var progress_bar: ProgressBar = $VBoxContainer/ProgressBar

var current_scene: Node

func _ready():
	optimize_button.pressed.connect(_on_optimize_pressed)
	analyze_button.pressed.connect(_on_analyze_pressed)
	
	# 获取当前场景
	_update_current_scene()

func _update_current_scene():
	current_scene = get_tree().edited_scene_root
	if current_scene:
		optimize_button.disabled = false
		analyze_button.disabled = false
	else:
		optimize_button.disabled = true
		analyze_button.disabled = true

func _on_optimize_pressed():
	if not current_scene:
		results_text.text = "错误：没有找到当前场景"
		return
	
	results_text.text = "正在优化场景...\n"
	progress_bar.value = 0
	
	# 执行场景优化
	var optimization_results = _optimize_scene(current_scene)
	
	# 显示结果
	results_text.text += "场景优化完成！\n\n"
	results_text.text += "优化结果：\n"
	results_text.text += "• 节点数量：%d\n" % optimization_results.node_count
	results_text.text += "• 优化建议：%d条\n" % optimization_results.suggestions.size()
	results_text.text += "• 性能提升：%s\n" % optimization_results.performance_improvement
	
	if optimization_results.suggestions.size() > 0:
		results_text.text += "\n优化建议：\n"
		for suggestion in optimization_results.suggestions:
			results_text.text += "• %s\n" % suggestion
	
	progress_bar.value = 100

func _on_analyze_pressed():
	if not current_scene:
		results_text.text = "错误：没有找到当前场景"
		return
	
	results_text.text = "正在分析场景...\n"
	progress_bar.value = 0
	
	# 执行场景分析
	var analysis_results = _analyze_scene(current_scene)
	
	# 显示分析结果
	results_text.text += "场景分析完成！\n\n"
	results_text.text += "分析结果：\n"
	results_text.text += "• 总节点数：%d\n" % analysis_results.total_nodes
	results_text.text += "• 脚本节点：%d\n" % analysis_results.script_nodes
	results_text.text += "• 纹理节点：%d\n" % analysis_results.texture_nodes
	results_text.text += "• 音频节点：%d\n" % analysis_results.audio_nodes
	results_text.text += "• 物理节点：%d\n" % analysis_results.physics_nodes
	results_text.text += "• 场景深度：%d\n" % analysis_results.scene_depth
	results_text.text += "• 性能评分：%s\n" % analysis_results.performance_score
	
	progress_bar.value = 100

func _optimize_scene(scene: Node) -> Dictionary:
	var results = {
		"node_count": 0,
		"suggestions": [],
		"performance_improvement": "未知"
	}
	
	# 计算节点数量
	results.node_count = _count_nodes(scene)
	
	# 生成优化建议
	results.suggestions = _generate_optimization_suggestions(scene)
	
	# 估算性能提升
	var improvement = _estimate_performance_improvement(scene)
	results.performance_improvement = improvement
	
	return results

func _analyze_scene(scene: Node) -> Dictionary:
	var results = {
		"total_nodes": 0,
		"script_nodes": 0,
		"texture_nodes": 0,
		"audio_nodes": 0,
		"physics_nodes": 0,
		"scene_depth": 0,
		"performance_score": "未知"
	}
	
	# 分析场景结构
	results.total_nodes = _count_nodes(scene)
	results.script_nodes = _count_nodes_with_script(scene)
	results.texture_nodes = _count_texture_nodes(scene)
	results.audio_nodes = _count_audio_nodes(scene)
	results.physics_nodes = _count_physics_nodes(scene)
	results.scene_depth = _get_scene_depth(scene)
	results.performance_score = _calculate_performance_score(results)
	
	return results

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

func _generate_optimization_suggestions(scene: Node) -> Array:
	var suggestions = []
	
	# 检查节点数量
	var node_count = _count_nodes(scene)
	if node_count > 1000:
		suggestions.append("场景节点过多，建议使用LOD或实例化")
	
	# 检查脚本节点
	var script_count = _count_nodes_with_script(scene)
	if script_count > 100:
		suggestions.append("脚本节点过多，建议合并脚本或使用信号系统")
	
	# 检查场景深度
	var depth = _get_scene_depth(scene)
	if depth > 10:
		suggestions.append("场景层级过深，建议扁平化结构")
	
	# 检查纹理节点
	var texture_count = _count_texture_nodes(scene)
	if texture_count > 50:
		suggestions.append("纹理节点过多，建议使用图集或合并纹理")
	
	return suggestions

func _estimate_performance_improvement(scene: Node) -> String:
	var node_count = _count_nodes(scene)
	var script_count = _count_nodes_with_script(scene)
	var depth = _get_scene_depth(scene)
	
	var score = 100
	
	# 根据各种因素计算性能评分
	if node_count > 1000:
		score -= 20
	if script_count > 100:
		score -= 15
	if depth > 10:
		score -= 10
	
	if score >= 80:
		return "优秀"
	elif score >= 60:
		return "良好"
	elif score >= 40:
		return "一般"
	else:
		return "需要优化"

func _calculate_performance_score(results: Dictionary) -> String:
	var score = 100
	
	# 根据分析结果计算性能评分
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
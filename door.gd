extends Area2D

# Путь к сцене, куда ведет эта дверь
@export_file("*.tscn") var target_scene_path: String

# Имя маркера, у которого должен появиться персонаж в следующей сцене
@export var target_spawn_point_name: String = ""

func interact() -> void:
	if target_scene_path == "":
		print("Ошибка: У этой двери забыли указать путь к целевой сцене в Инспекторе!")
		return
		
	print("Игрок кликнул по двери. Меняем локацию на: ", target_scene_path)
	
	# Перед тем как стереть текущую сцену, записываем в синглтон имя точки спавна
	if target_spawn_point_name != "":
		Global.next_spawn_point = target_spawn_point_name
		
	# Меняем сцену
	get_tree().change_scene_to_file(target_scene_path)

extends StaticBody2D

func interact() -> void:
	if Global.ui_manager:
		Global.ui_manager.toggle_workbench_craft()

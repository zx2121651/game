# pressure_plate.gd
# 压力板的控制脚本

extends Area2D

# --- 自定义信号 ---

# 当有物体踩在压力板上时发出
signal pressed
# 当所有物体都离开压力板时发出
signal released

# --- 内部变量 ---

# 记录当前在区域内的物体数量
var bodies_inside = 0

func _ready():
    # 连接自身的信号
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body):
    # 检查进入的物体是否是玩家
    # 后续可以扩展到检查组，例如 if body.is_in_group("can_press"):
    if body.name == "Player":
        # 如果是第一个进入的物体，则发出 "pressed" 信号
        if bodies_inside == 0:
            pressed.emit()
            print("压力板被踩下!")
        bodies_inside += 1

func _on_body_exited(body):
    # 检查离开的物体是否是玩家
    if body.name == "Player":
        bodies_inside -= 1
        # 如果最后一个物体离开了，则发出 "released" 信号
        if bodies_inside == 0:
            released.emit()
            print("压力板已释放!")

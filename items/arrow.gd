# arrow.gd
# 箭矢的行为脚本

extends Area2D

# --- 导出变量 ---
@export var speed: float = 600.0

# --- 内部变量 ---
var direction: Vector2 = Vector2.RIGHT # 默认方向向右

func _ready():
    # 连接 body_entered 信号，当箭矢碰到物理实体时触发
    body_entered.connect(_on_body_entered)
    # 设置一个定时器，3秒后自动销毁箭矢，避免箭矢无限飞行
    var lifetime_timer = Timer.new()
    lifetime_timer.wait_time = 3.0
    lifetime_timer.one_shot = true
    lifetime_timer.timeout.connect(queue_free)
    add_child(lifetime_timer)
    lifetime_timer.start()

func _physics_process(delta: float):
    # 沿着指定方向移动
    position += direction * speed * delta

# 当箭矢碰到物体时的处理函数
func _on_body_entered(body):
    # 检查命中的物体是否有 "take_damage" 方法
    if body.has_method("take_damage"):
        # 如果有，就调用它，造成10点伤害
        body.take_damage(10)

    # 无论击中什么，都销毁箭矢
    # (可以添加逻辑，比如箭矢不能摧毁墙壁，但可以插在上面)
    queue_free()

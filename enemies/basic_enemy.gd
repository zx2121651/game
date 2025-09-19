# basic_enemy.gd
# 基础敌人的行为脚本

extends CharacterBody2D

# --- 导出变量 ---
@export var move_speed: float = 50.0
@export var health: int = 30

# --- 内部变量 ---
var direction: int = 1 # 1 代表向右, -1 代表向左
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# --- 节点引用 ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var wall_detector: RayCast2D = $WallDetector
@onready var ledge_detector: RayCast2D = $LedgeDetector

func _physics_process(delta: float):
    # 应用重力
    if not is_on_floor():
        velocity.y += gravity * delta

    # 检查是否应该转身
    # 条件1: 前方是墙壁 (wall_detector 碰到东西)
    # 条件2: 前方是悬崖 (ledge_detector 没有碰到东西)
    if wall_detector.is_colliding() or not ledge_detector.is_colliding():
        direction *= -1 # 反转方向
        wall_detector.target_position.x *= -1 # 翻转射线方向
        ledge_detector.position.x *= -1 # 移动悬崖探测器的位置到另一边

    # 根据方向更新精灵朝向
    sprite.flip_h = (direction == -1)

    # 设置水平速度
    velocity.x = direction * move_speed

    # 执行移动
    move_and_slide()

# --- 公开方法 ---

# 承受伤害
func take_damage(amount: int):
    health -= amount
    print(self.name, " 剩余血量: ", health)

    # 播放受伤动画/效果 (暂时留空)
    # play_hurt_animation()

    if health <= 0:
        die()

# 死亡处理
func die():
    print(self.name, " 已被击败!")
    # 在此处可以添加死亡动画、掉落物等
    queue_free()

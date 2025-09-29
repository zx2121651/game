# player.gd
# 主角控制器脚本

extends CharacterBody2D

# --- 资源预加载 ---
const ARROW_SCENE = preload("res://items/arrow.tscn")
const BOMB_SCENE = preload("res://items/bomb.tscn")

# --- 导出变量 (可在 Godot 编辑器中调整) ---

@export_category("战斗")
@export var max_health: int = 100
@export var max_stamina: int = 100

@export_category("移动")
# 移动速度
@export var move_speed: float = 300.0
# 跳跃力量
@export var jump_force: float = 400.0
# 攀爬速度
@export var climb_speed: float = 150.0
# 滑翔时的下落速度
@export var glide_speed: float = 80.0

# --- 信号 ---
signal health_changed(new_health)
signal stamina_changed(new_stamina)

# --- 物理与状态变量 ---

var health: int
var stamina: float

# 重力加速度 (从项目设置中获取)
# Godot 4.x 推荐在 _physics_process 中单独处理重力
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# 状态标记
var is_climbing: bool = false
var is_gliding: bool = false
var is_shrunk: bool = false
var has_shrinking_hat: bool = false # 新增：追踪是否拥有帽子

# 假设玩家初始没有滑翔伞，这可以后续由道具系统控制
var has_glider: bool = true

# --- 缩放参数 ---
const NORMAL_SCALE = 1.0
const SHRUNK_SCALE = 0.3
const NORMAL_COLLISION_HEIGHT = 64.0
const SHRUNK_COLLISION_HEIGHT = 20.0
const NORMAL_COLLISION_RADIUS = 24.0
const SHRUNK_COLLISION_RADIUS = 8.0

# --- 节点引用 (在 _ready 函数中获取) ---
@onready var wall_detector: RayCast2D = $WallDetector
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var clearance_checker: ShapeCast2D = $ClearanceChecker
@onready var camera: Camera2D = $Camera2D
@onready var hat_sprite: Sprite2D = $Sprite2D/ShrinkingHat

func _ready():
    # 初始化生命值和耐力
    health = max_health
    stamina = max_stamina
    # 游戏开始时隐藏帽子
    hat_sprite.visible = false

func collect_hat():
    has_shrinking_hat = true
    hat_sprite.visible = true

func take_damage(amount: int):
    health = max(0, health - amount)
    health_changed.emit(health)
    print("玩家受到 ", amount, " 点伤害, 剩余生命: ", health)
    if health <= 0:
        print("玩家已死亡!")
        # 在这里可以添加死亡逻辑，如重新加载场景
        get_tree().reload_current_scene()

func _physics_process(delta: float):
    # --- 1. 处理重力 ---
    # 如果不在地面上，则施加重力
    if not is_on_floor():
        velocity.y += gravity * delta

    # --- 2. 处理状态与输入 ---

    # 获取左右输入
    var direction = Input.get_axis("move_left", "move_right")

    # --- 3. 更新角色朝向 ---
    # 根据移动方向翻转 Sprite 和墙壁探测器
    if direction > 0:
        sprite.flip_h = false
        wall_detector.target_position.x = 40
    elif direction < 0:
        sprite.flip_h = true
        wall_detector.target_position.x = -40

    # -- 攀爬逻辑 --
    # 条件：按下攀爬键、射线检测到墙壁、不在地面上、且有耐力
    if Input.is_action_pressed("climb") and wall_detector.is_colliding() and not is_on_floor() and stamina > 0:
        is_climbing = true
    else:
        is_climbing = false

    # -- 滑翔逻辑 --
    # 条件：在空中、未攀爬、按下跳跃/滑翔键、拥有滑翔伞、且有耐力
    if Input.is_action_pressed("jump") and not is_on_floor() and not is_climbing and has_glider and stamina > 0:
        is_gliding = true
    else:
        is_gliding = false

    # --- 4. 根据状态更新速度与处理耐力 ---

    var is_regenerating_stamina = true

    if is_climbing:
        is_regenerating_stamina = false
        stamina -= 10 * delta # 攀爬耐力消耗率
        stamina_changed.emit(stamina)
        # 攀爬状态下的速度处理
        var climb_direction = Input.get_axis("move_up", "move_down")
        velocity.y = climb_direction * climb_speed
        # 攀爬时水平速度为0，紧贴墙壁
        velocity.x = 0
    elif is_gliding:
        is_regenerating_stamina = false
        stamina -= 5 * delta # 滑翔耐力消耗率
        stamina_changed.emit(stamina)
        # 滑翔状态下的速度处理
        # 减缓下落速度
        velocity.y = glide_speed
        # 允许在滑翔时进行水平移动
        velocity.x = direction * move_speed * 0.75 # 滑翔时水平速度可以稍慢
    else:
        # 常规状态 (移动和跳跃)
        # -- 跳跃逻辑 --
        # 条件：在地面上且刚刚按下跳跃键
        if is_on_floor() and Input.is_action_just_pressed("jump"):
            velocity.y = -jump_force

        # -- 水平移动 --
        velocity.x = direction * move_speed

    # --- 5. 耐力恢复 ---
    if is_regenerating_stamina:
        stamina = min(max_stamina, stamina + 15 * delta) # 耐力恢复速率
        stamina_changed.emit(stamina)

    # --- 6. 执行移动 ---
    # move_and_slide 会处理碰撞，并根据结果更新 is_on_floor() 等状态
    move_and_slide()


func _unhandled_input(event):
    # --- 处理道具/攻击输入 ---
    if event.is_action_pressed("attack"):
        get_viewport().set_input_as_handled()
        _shoot_arrow()
    elif event.is_action_pressed("place_bomb"):
        get_viewport().set_input_as_handled()
        _place_bomb()
    elif event.is_action_pressed("shrink") and has_shrinking_hat:
        get_viewport().set_input_as_handled()
        toggle_shrink()

func _shoot_arrow():
    # 创建箭矢实例
    var arrow_instance = ARROW_SCENE.instantiate()

    # 设置箭矢的方向
    var direction = Vector2.RIGHT if not sprite.flip_h else Vector2.LEFT
    arrow_instance.direction = direction

    # 旋转箭矢的精灵以匹配方向
    if direction == Vector2.LEFT:
        arrow_instance.rotation_degrees = 180

    # 设置箭矢的初始位置 (在玩家前方)
    var spawn_offset = Vector2(60, 0)
    arrow_instance.global_position = global_position + (spawn_offset * direction.x)

    # 将箭矢添加到场景树中
    get_parent().add_child(arrow_instance)

func _place_bomb():
    # 创建炸弹实例
    var bomb_instance = BOMB_SCENE.instantiate()
    # 放置在玩家当前位置
    bomb_instance.global_position = global_position
    # 将炸弹添加到场景树中
    get_parent().add_child(bomb_instance)

func toggle_shrink():
    # 如果要从缩小状态恢复，先检查空间是否足够
    if is_shrunk:
        clearance_checker.force_shapecast_update()
        if clearance_checker.is_colliding():
            print("空间不足，无法恢复正常大小!")
            return # 中断函数执行

    # 切换状态
    is_shrunk = not is_shrunk

    # 根据新状态确定目标值
    var target_scale = SHRUNK_SCALE if is_shrunk else NORMAL_SCALE
    var target_col_height = SHRUNK_COLLISION_HEIGHT if is_shrunk else NORMAL_COLLISION_HEIGHT
    var target_col_radius = SHRUNK_COLLISION_RADIUS if is_shrunk else NORMAL_COLLISION_RADIUS

    # 创建一个 Tween 来实现平滑动画
    var tween = create_tween()
    tween.set_parallel(true) # 让所有动画并行执行

    # 1. 动画化视觉缩放
    tween.tween_property(sprite, "scale", Vector2(target_scale, target_scale), 0.2).set_trans(Tween.TRANS_SINE)

    # 2. 动画化碰撞体大小 (通过自定义方法)
    tween.tween_method(
        _set_collision_height,
        collision_shape.shape.height,
        target_col_height,
        0.2
    ).set_trans(Tween.TRANS_SINE)
    tween.tween_method(
        _set_collision_radius,
        collision_shape.shape.radius,
        target_col_radius,
        0.2
    ).set_trans(Tween.TRANS_SINE)

    # 3. 动画化墙壁探测器的位置 (使其与新的碰撞体边缘对齐)
    var target_ray_pos_x = (target_col_radius + 10) * sign(wall_detector.target_position.x)
    tween.tween_property(wall_detector, "target_position:x", target_ray_pos_x, 0.2)

    # 4. 动画化镜头缩放
    var target_zoom = Vector2(1.5, 1.5) if is_shrunk else Vector2(1.0, 1.0)
    tween.tween_property(camera, "zoom", target_zoom, 0.2).set_trans(Tween.TRANS_SINE)


# 辅助函数，用于被 Tween 调用来平滑地修改碰撞体大小
func _set_collision_height(value: float):
    collision_shape.shape.height = value

func _set_collision_radius(value: float):
    collision_shape.shape.radius = value

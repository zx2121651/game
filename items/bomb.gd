# bomb.gd
# 炸弹的行为脚本

extends RigidBody2D

# --- 节点引用 ---
@onready var explosion_area: Area2D = $ExplosionArea

func _ready():
    # 创建一个定时器，3秒后引爆
    var fuse_timer = Timer.new()
    fuse_timer.wait_time = 3.0
    fuse_timer.one_shot = true
    fuse_timer.timeout.connect(_on_explode)
    add_child(fuse_timer)
    fuse_timer.start()

    # 播放放置动画/音效 (暂时用打印代替)
    print("炸弹已放置!")

# 爆炸处理函数
func _on_explode():
    print("轰隆!")

    # 播放爆炸动画/粒子效果 (暂时留空)
    # $AnimationPlayer.play("explode")

    # 获取爆炸范围内的所有物理实体
    var bodies_in_range = explosion_area.get_overlapping_bodies()

    for body in bodies_in_range:
        # 检查命中的物体是否有 "take_damage" 方法
        if body.has_method("take_damage"):
            # 对范围内的所有可受伤害物体造成50点伤害
            body.take_damage(50)

    # 隐藏炸弹的精灵和碰撞体，显示爆炸效果
    $Sprite2D.hide()
    $CollisionShape2D.disabled = true

    # 在短暂延迟后彻底删除炸弹节点，以确保爆炸效果可以完全播放
    var cleanup_timer = Timer.new()
    cleanup_timer.wait_time = 0.5 # 给予0.5秒显示爆炸效果
    cleanup_timer.one_shot = true
    cleanup_timer.timeout.connect(queue_free)
    add_child(cleanup_timer)
    cleanup_timer.start()

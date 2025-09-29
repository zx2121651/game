# shrinking_hat.gd
# 可拾取的缩小帽道具的脚本

extends Area2D

func _ready():
    # 连接 body_entered 信号，当有物体进入拾取范围时触发
    body_entered.connect(_on_body_entered)

# 当有物体进入拾取范围时的处理函数
func _on_body_entered(body):
    # 检查进入的物体是否是玩家，并且是否有名为 "collect_hat" 的方法
    if body.is_in_group("player") and body.has_method("collect_hat"):
        # 调用玩家的收集方法
        body.collect_hat()
        # 道具被拾取后，从场景中移除
        queue_free()
        print("玩家拾取了缩小帽!")
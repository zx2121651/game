# door.gd
# 门的控制脚本

extends StaticBody2D

# --- 导出变量 ---
@export var open_duration: float = 1.0 # 开门动画的持续时间
@export var open_height: float = 128.0 # 门向上移动的高度

# --- 内部变量 ---
var is_open: bool = false

# --- 公开方法 ---

# 打开门
func open():
    # 如果门已经打开，则不执行任何操作
    if is_open:
        return

    print("门正在打开...")
    is_open = true

    # 使用 Tween 创建平滑的动画
    var tween = create_tween()
    # 设置动画属性：将门的 position.y 移动 -open_height 的距离，持续 open_duration 秒
    tween.tween_property(self, "position:y", position.y - open_height, open_duration)\
         .set_ease(Tween.EASE_OUT_IN)\
         .set_trans(Tween.TRANS_SINE)

    # 可以在这里播放开门音效
    # $AudioStreamPlayer.play()

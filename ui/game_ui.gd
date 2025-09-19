# game_ui.gd
# 游戏主界面的控制脚本

extends CanvasLayer

# --- 节点引用 ---
@onready var health_bar: ProgressBar = $HealthBar
@onready var stamina_bar: ProgressBar = $StaminaBar

func _ready():
    # 尝试找到玩家节点并连接其信号
    # 这是一种简单直接的方法，但在大型项目中可能不够健壮
    # 更优的方案是使用单例的信号总线 (Signal Bus)
    var player = get_tree().get_root().find_child("Player", true, false)
    if player:
        # 连接信号
        player.health_changed.connect(update_health_bar)
        player.stamina_changed.connect(update_stamina_bar)

        # 初始化UI的初始值
        update_health_bar(player.health)
        update_stamina_bar(player.stamina)
        health_bar.max_value = player.max_health
        stamina_bar.max_value = player.max_stamina
    else:
        print("UI未能找到玩家节点!")

# --- 信号处理函数 ---

func update_health_bar(new_health: int):
    health_bar.value = new_health

func update_stamina_bar(new_stamina: float):
    stamina_bar.value = new_stamina

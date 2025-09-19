# weather_controller.gd
# 天气系统的控制器脚本

extends Node

# --- 自定义信号 ---
signal weather_changed(weather_type)

# --- 枚举 ---
enum WeatherType { NONE, RAIN, SNOW }

# --- 内部变量 ---
var current_weather: WeatherType = WeatherType.NONE
var weather_effect_layer: CanvasLayer = null

# --- 公开方法 ---

# 设置当前的天气
func set_weather(new_weather: WeatherType):
    if new_weather == current_weather:
        return

    # 停止当前的天气效果
    _stop_current_weather()

    current_weather = new_weather

    # 根据新天气启动效果
    match current_weather:
        WeatherType.RAIN:
            _start_rain()
        WeatherType.SNOW:
            _start_snow()

    # 发出信号，通知游戏中的其他部分天气已变化
    weather_changed.emit(current_weather)
    print("天气已变为: ", WeatherType.keys()[current_weather])

# --- 私有方法 ---

func _stop_current_weather():
    if is_instance_valid(weather_effect_layer):
        weather_effect_layer.queue_free()
        weather_effect_layer = null

func _start_rain():
    # 创建一个新的 CanvasLayer 用于下雨效果
    weather_effect_layer = CanvasLayer.new()
    weather_effect_layer.layer = 10 # 确保在游戏UI之上，但在某些菜单之下
    add_child(weather_effect_layer)

    # 在这里可以添加创建雨滴精灵、粒子效果和动画的代码
    # 为了简化，我们暂时只打印一条消息
    print("开始下雨... (视觉效果待实现)")

    # 示例：如何影响玩家
    # var player = get_tree().get_root().find_child("Player", true, false)
    # if player and player.has_method("set_weather_modifier"):
    #     player.set_weather_modifier(0.8) # 玩家速度降低为80%

func _start_snow():
    weather_effect_layer = CanvasLayer.new()
    weather_effect_layer.layer = 10
    add_child(weather_effect_layer)

    print("开始下雪... (视觉效果待实现)")

    # 示例：如何影响玩家
    # var player = get_tree().get_root().find_child("Player", true, false)
    # if player and player.has_method("set_weather_modifier"):
    #     player.set_stamina_consumption_modifier(1.2) # 耐力消耗增加20%

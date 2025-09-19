# test_map.gd
# 测试地图的主脚本，用于处理地图级别的逻辑

extends Node2D

# --- 节点引用 ---
@onready var weather_controller = $WeatherController

func _unhandled_input(event):
    # --- 测试用：手动改变天气 ---
    if event.is_action_pressed("ui_accept") and event.is_echo():
        return # 忽略按住键时的重复事件

    if Input.is_key_pressed(KEY_1):
        weather_controller.set_weather(weather_controller.WeatherType.RAIN)
        get_viewport().set_input_as_handled()

    if Input.is_key_pressed(KEY_2):
        weather_controller.set_weather(weather_controller.WeatherType.SNOW)
        get_viewport().set_input_as_handled()

    if Input.is_key_pressed(KEY_0):
        weather_controller.set_weather(weather_controller.WeatherType.NONE)
        get_viewport().set_input_as_handled()

extends Node

var universe_time: float = 0.0 + 486932.425556 ## offset by epoch and already played time
var px_to_au_ratio = 1496.0
var px_to_km_ratio_exaggerated = 0.000999209 # exaggerated
var px_to_km_ratio = 0.00000999209 # real

# 1 AU equals 1496.0 px
# Earth diameter in AU 0.0000852 and in km 12756 so 1km = 6.67920978e-9 AU = 0.00000999209 px 
# too small to see? lets enlarge by 1000
func km_to_px_exaggerated(km: float) -> float:
	return km * px_to_km_ratio_exaggerated

func km_to_px(km: float) -> float:
	return km * px_to_km_ratio

func get_log_scaled_size(diameter_km: float, base_diameter := 2000.0, scale_factor := 10.0) -> float:
	return log(diameter_km / base_diameter + 1.0) * scale_factor

func au_to_px(au: float) -> float:
	return au * px_to_au_ratio

func delta_to_universe_time(delta: float) -> float:
	return delta / (1.0 * 365.0 * 24.0)

func _process(delta: float):
	universe_time += delta_to_universe_time(delta)

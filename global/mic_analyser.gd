extends Node

const MIC_BUS_NAME: String = "Mic"
const ANALYSER_INTERVAL: float = 0.1

var spectrum: AudioEffectSpectrumAnalyzerInstance
var timer: Timer

func _ready() -> void:
	AudioServer.input_device = GlobalConfig.data.audio_input
	
	var bus_idx: int = AudioServer.get_bus_index(MIC_BUS_NAME)
	if bus_idx < 0:
		return
	
	spectrum = AudioServer.get_bus_effect_instance(
		bus_idx,
		1
	)
	
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_analyser_tick)
	timer.wait_time = ANALYSER_INTERVAL
	timer.start()

func _analyser_tick() -> void:
	if ToolsDisplayer.current_mic_dialog_token != null:
		ToolsDisplayer.current_mic_dialog_token.token_talk_animation(_get_voice_level())

func _get_voice_level() -> float:
	if spectrum:
		var mag_db = spectrum.get_magnitude_for_frequency_range(0, 10000).length()
		return linear_to_db(mag_db)
	return -80.0

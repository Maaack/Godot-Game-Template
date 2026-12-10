extends Node
## Controller for music playback across scenes.
##
## This node persistently checks for [AudioStreamPlayer] added to the scene tree.
## It detects stream players that match the [member audio_bus] and have autoplay on.
## It then clones the stream players as a child of itself, with the same stream and audio bus.
## When the original stream player exits the tree, the cloned stream player starts where the
## original stream player left off, matching its volume and pitch.
## The expected use-case is to attach this script to an autoloaded scene.

## The prefix given to busses that should be ignored by user-facing volume controls.
const SYSTEM_BUS_NAME_PREFIX : String = "_"
## The prefix given to busses used for blending music streams.
const BLEND_BUS_PREFIX : String = "Blend"
## The minimum volume in decibels for an [AudioStreamPlayer].
const MINIMUM_VOLUME_DB = -80

## Detect stream players with matching audio bus.
@export var audio_bus : StringName = &"Music"

@export_group("Blending")
## The duration that the current stream will fade [member AudioStreamPlayer.volume_db] down to
## [constant MINIMUM_VOLUME_DB] when transitioning between tracks.
@export_range(0, 5.0, 0.01, "or_greater") var fade_out_duration : float = 0.0 :
	set(value):
		fade_out_duration = value
		if fade_out_duration < 0:
			fade_out_duration = 0

## The duration that the current stream will fade [member AudioStreamPlayer.volume_db] up from
## [constant MINIMUM_VOLUME_DB] when transitioning between tracks.
@export_range(0, 5.0, 0.01, "or_greater") var fade_in_duration : float = 0.0 :
	set(value):
		fade_in_duration = value
		if fade_in_duration < 0:
			fade_in_duration = 0

## The duration that the current stream will blend [member AudioStreamPlayer.pitch_scale] when
## transitioning between tracks.
@export_range(0, 5.0, 0.01, "or_greater") var pitch_blend_duration : float = 0.0 :
	set(value):
		pitch_blend_duration = value
		if pitch_blend_duration < 0:
			pitch_blend_duration = 0

## Matched stream players with no stream set will stop current playback.
@export var empty_streams_stop_player : bool = true

var music_stream_player : AudioStreamPlayer
var cloned_stream_player : AudioStreamPlayer
var blend_audio_bus : StringName
var blend_audio_bus_idx : int
var volume_db_tweener : Tween
var pitch_scale_tweener : Tween

func fade_out(duration : float = 0.0) -> Tween:
	if is_zero_approx(duration): return
	music_stream_player.bus = audio_bus
	var tween = create_tween()
	tween.tween_property(music_stream_player, "volume_db", MINIMUM_VOLUME_DB, duration)
	return tween

func _set_sub_audio_volume_db(sub_volume_db : float) -> void:
	AudioServer.set_bus_volume_db(blend_audio_bus_idx, sub_volume_db)

func fade_in(duration : float = 0.0) -> Tween:
	if is_zero_approx(duration): return
	music_stream_player.bus = blend_audio_bus
	AudioServer.set_bus_volume_db(blend_audio_bus_idx, MINIMUM_VOLUME_DB)
	var tween = create_tween()
	tween.tween_method(_set_sub_audio_volume_db, MINIMUM_VOLUME_DB, 0, duration)
	return tween

func tween_property(target_property : String, target_value : float, duration : float = 0.0) -> Tween:
	if not (is_zero_approx(duration) or music_stream_player.get(target_property) == target_value):
		var tween = create_tween()
		tween.tween_property(music_stream_player, target_property, target_value, duration)
		return tween
	music_stream_player.set(target_property, target_value)
	return

func tween_volume_db(target_value : float, duration : float = 0.0) -> Tween:
	if not is_instance_valid(volume_db_tweener):
		volume_db_tweener = tween_property("volume_db", target_value, duration)
		if volume_db_tweener is Tween:
			volume_db_tweener.finished.connect(func(): volume_db_tweener = null)
	return volume_db_tweener

func tween_pitch_scale(target_value : float, duration : float = 0.0) -> Tween:
	if not is_instance_valid(pitch_scale_tweener):
		pitch_scale_tweener = tween_property("pitch_scale", target_value, duration)
		if pitch_scale_tweener is Tween:
			pitch_scale_tweener.finished.connect(func(): pitch_scale_tweener = null)
	return pitch_scale_tweener

func stop() -> void:
	if not is_instance_valid(music_stream_player):
		return
	music_stream_player.stop()

func play(playback_position : float = 0.0) -> void:
	if not is_instance_valid(music_stream_player):
		return
	if is_zero_approx(playback_position) and not music_stream_player.playing:
		music_stream_player.play()
	else:
		music_stream_player.play(playback_position)

func _fade_out_and_free() -> void:
	if not is_instance_valid(music_stream_player):
		return
	var stream_player = music_stream_player
	var tween = fade_out(fade_out_duration)
	if tween != null:
		await(tween.finished)
	if is_instance_valid(stream_player):
		stream_player.queue_free()

func _play_and_fade_in() -> void:
	play()
	fade_in(fade_in_duration)

func _is_matching_stream(stream_player : AudioStreamPlayer) -> bool:
	if stream_player.bus != audio_bus:
		return false
	if not is_instance_valid(music_stream_player):
		return false
	return music_stream_player.stream == stream_player.stream

func _connect_stream_on_tree_exiting(stream_player : AudioStreamPlayer) -> void:
	if not stream_player.tree_exiting.is_connected(_on_removed_music_player.bind(stream_player)):
		stream_player.tree_exiting.connect(_on_removed_music_player.bind(stream_player))

func _blend_and_remove_stream_player(stream_player : AudioStreamPlayer) -> void:
	var playback_position := music_stream_player.get_playback_position() + AudioServer.get_time_since_last_mix()
	var old_stream_player = music_stream_player
	var new_stream_volume = stream_player.volume_db
	var new_stream_pitch_scale = stream_player.pitch_scale
	music_stream_player = stream_player
	music_stream_player.bus = blend_audio_bus
	music_stream_player.volume_db = old_stream_player.volume_db
	music_stream_player.pitch_scale = old_stream_player.pitch_scale
	play(playback_position)
	tween_volume_db(new_stream_volume, max(fade_in_duration, fade_out_duration))
	tween_pitch_scale(new_stream_pitch_scale, pitch_blend_duration)
	old_stream_player.stop()
	old_stream_player.queue_free()
	_clone_music_player(music_stream_player)
	_connect_stream_on_tree_exiting(music_stream_player)

func _blend_and_connect_stream_player(stream_player : AudioStreamPlayer) -> void:
	stream_player.bus = blend_audio_bus
	_fade_out_and_free()
	music_stream_player = stream_player
	_play_and_fade_in()
	_clone_music_player(music_stream_player)
	_connect_stream_on_tree_exiting(music_stream_player)

func play_stream_player(stream_player : AudioStreamPlayer) -> void:
	if stream_player == music_stream_player : return
	if stream_player.stream == null and not empty_streams_stop_player:
			return
	if _is_matching_stream(stream_player) : 
		_blend_and_remove_stream_player(stream_player)
	else:
		_blend_and_connect_stream_player(stream_player)

func get_stream_player(audio_stream : AudioStream) -> AudioStreamPlayer:
	var stream_player := AudioStreamPlayer.new()
	stream_player.stream = audio_stream
	stream_player.bus = audio_bus
	add_child(stream_player)
	return stream_player

func get_playback_position() -> float:
	if not is_instance_valid(music_stream_player):
		return 0.0
	return music_stream_player.get_playback_position()

func play_stream(audio_stream : AudioStream) -> AudioStreamPlayer:
	var stream_player := get_stream_player(audio_stream)
	stream_player.play.call_deferred()
	play_stream_player(stream_player)
	return stream_player

func _clone_music_player(stream_player : AudioStreamPlayer) -> void:
	cloned_stream_player = null
	var audio_stream := stream_player.stream
	cloned_stream_player = get_stream_player(audio_stream)
	cloned_stream_player.volume_db = stream_player.volume_db
	cloned_stream_player.pitch_scale = stream_player.pitch_scale
	cloned_stream_player.max_polyphony = stream_player.max_polyphony

func _node_matches_checks(node : Node)  -> bool:
	return node is AudioStreamPlayer and node.autoplay and node.bus == audio_bus

func _on_removed_music_player(node: Node) -> void:
	if music_stream_player == node:
		var playback_position := music_stream_player.get_playback_position() + AudioServer.get_time_since_last_mix()
		cloned_stream_player.volume_db = music_stream_player.volume_db
		cloned_stream_player.pitch_scale = music_stream_player.pitch_scale
		cloned_stream_player.max_polyphony = music_stream_player.max_polyphony
		music_stream_player = cloned_stream_player
		play(playback_position)
		if node.tree_exiting.is_connected(_on_removed_music_player.bind(node)):
			node.tree_exiting.disconnect(_on_removed_music_player.bind(node))

func _on_added_music_player(node: Node) -> void:
	if node == music_stream_player : return
	if not (_node_matches_checks(node)) : return
	play_stream_player(node)

func _enter_tree() -> void:
	AudioServer.add_bus()
	blend_audio_bus_idx = AudioServer.bus_count - 1
	blend_audio_bus = SYSTEM_BUS_NAME_PREFIX + BLEND_BUS_PREFIX + audio_bus
	AudioServer.set_bus_send(blend_audio_bus_idx, audio_bus)
	AudioServer.set_bus_name(blend_audio_bus_idx, blend_audio_bus)
	var tree_node = get_tree()
	if not tree_node.node_added.is_connected(_on_added_music_player):
		tree_node.node_added.connect(_on_added_music_player)

func _exit_tree() -> void:
	var tree_node = get_tree()
	if tree_node.node_added.is_connected(_on_added_music_player):
		tree_node.node_added.disconnect(_on_added_music_player)

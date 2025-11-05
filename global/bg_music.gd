extends Node

@onready var volume = $MusicPlayer.volume_db

func _process(delta):
	if Global.in_ui:
		if $MusicPlayer.playing:
			$MusicPlayer.stop()
	else:
		if not $MusicPlayer.playing:
			$MusicPlayer.play()

# Handles music and sound effects for Catty Cafe.
module CafeAudio
  def music
    start_music
    music_input
    update_music
  end

  def start_music
    audio[:music] ||= {
      input: "sounds/catty_cafe_music.ogg",
      looping: true,
      gain: state.music_volume,
      paused: false
    }
  end

  def music_input
    keys = inputs.keyboard.key_down

    toggle_music if keys.m
    change_volume(-0.1) if keys.minus
    change_volume(0.1) if keys.plus || keys.equal
  end

  def toggle_music
    state.music_paused = !state.music_paused
  end

  def change_volume(amount)
    state.music_volume += amount
    state.music_volume = state.music_volume.clamp(0.0, 1.0)
  end

  def update_music
    audio[:music].gain = state.music_volume
    audio[:music].paused = state.music_paused
  end

  def play_move
    outputs.sounds << "sounds/zapsplat_magic_wand_ping_007_12535.ogg"
  end

  def play_error
    outputs.sounds << "sounds/419698__14fvaltrovat__short-horn.wav"
  end

  def play_victory
    outputs.sounds << "sounds/zapsplat_multimedia_game_retro_musical_ascend_advance_correct.ogg"
  end
end

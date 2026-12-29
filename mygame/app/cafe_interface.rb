# Draws status messages and control panels.
module CafeInterface
  def status_message
    case state.winner
    when "X"
      "You are the head barista!"
    when "O"
      "Robo Barista wins!"
    when "Draw"
      "It's a tie! Share the cafe!"
    else
      turn_message
    end
  end

  def turn_message
    if state.current_player == "X"
      "Your turn! Serve a coffee."
    else
      "Robo Barista is thinking..."
    end
  end

  def render_status
    draw_panel(400, 30, 480, 85)
    draw_text(640, 102, status_message, 3, 1)

    message = if state.game_over
                "Press Y or click to play again"
              else
                "Get three in a row to win!"
              end

    draw_text(640, 62, message, 0, 1)
  end

  def render_difficulty
    draw_panel(48, 65, 270, 165)
    draw_text(65, 218, "Difficulty: #{state.difficulty}", 3, 0)
    draw_text(65, 182, "1 - Easy", 1, 0)
    draw_text(65, 153, "2 - Normal", 1, 0)
    draw_text(65, 124, "3 - Hard", 1, 0)
    draw_text(65, 92, "Choose before playing", -1, 0)
  end

  def render_music_controls
    draw_panel(962, 65, 270, 165)

    volume = (state.music_volume * 100).round

    draw_text(979, 218, "Music: #{volume}%", 3, 0)
    draw_text(979, 182, music_message, 1, 0)
    draw_text(979, 153, "- / + Adjust Volume", 1, 0)

    render_volume_bar
  end

  def music_message
    if state.music_paused
      "M - Resume Music"
    else
      "M - Pause Music"
    end
  end

  def render_volume_bar
    outputs.primitives << {
      x: 979, y: 94, w: 236, h: 15,
      r: 230, g: 210, b: 195
    }.solid

    outputs.primitives << {
      x: 979, y: 94,
      w: 236 * state.music_volume, h: 15,
      r: 217, g: 154, b: 175
    }.solid
  end
end

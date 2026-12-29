# Handles keyboard and mouse controls.
module CafeInput
  DIFFICULTIES = {
    "Easy" => 50,
    "Normal" => 20,
    "Hard" => 0
  }.freeze

  def input
    change_difficulty

    if state.game_over
      restart_input
    elsif inputs.mouse.click
      board_input
    end
  end

  def restart_input
    restart_game if inputs.keyboard.key_down.y || inputs.mouse.click
  end

  def can_change_difficulty?
    state.board.all?(&:nil?) || state.game_over
  end

  def change_difficulty
    return unless can_change_difficulty?

    keys = inputs.keyboard.key_down

    state.difficulty = "Easy" if keys.one
    state.difficulty = "Normal" if keys.two
    state.difficulty = "Hard" if keys.three
  end

  def square_position(index)
    column = index % 3
    row = (index / 3).floor

    pos_x = 415 + (column * 154)
    pos_y = 147 + ((2 - row) * 154)

    [pos_x, pos_y, 142, 142]
  end

  def board_input
    9.times do |index|
      next unless inputs.mouse.inside_rect?(square_position(index))

      select_square(index)
      break
    end
  end

  def select_square(index)
    if valid_move?(index)
      place_player(index)
    else
      play_error
    end
  end

  def valid_move?(index)
    state.current_player == "X" && state.board[index].nil?
  end

  def place_player(index)
    state.board[index] = "X"
    state.current_player = "O"
    state.bot_timer = Numeric.rand(61..181)

    play_move
  end
end

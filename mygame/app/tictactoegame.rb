# Based on the Tic Tac Toe sample program
# https://samples.dragonruby.org/samples/05_mouse/01_mouse_click/index.html
# Retrieved 2026-10-20

require_relative "newell_simon"
require_relative "cafe_audio"
require_relative "cafe_drawing"
require_relative "cafe_input"
require_relative "cafe_rendering"
require_relative "cafe_interface"

# Main game class for Catty Cafe.
class TicTacToeGame
  attr_dr

  include CafeAudio
  include CafeDrawing
  include CafeInput
  include CafeRendering
  include CafeInterface

  WINNING_LINES = NewellSimon::WINNING_LINES

  def tick
    defaults
    music
    input
    calc
    render
  end

  def defaults
    restart_game if state.board.nil?

    state.music_volume ||= 0.3
    state.music_paused = false if state.music_paused.nil?
    state.difficulty ||= "Hard"
  end

  def restart_game
    state.board = Array.new(9, nil)
    state.current_player = "X"
    state.game_over = false
    state.winner = nil
    state.winning_line = []
    state.bot_timer = 0
    state.bot_move = nil
  end

  def calc
    return if state.game_over

    check_winner
    check_draw

    return if state.game_over
    return unless state.current_player == "O"

    play_bot
  end

  def random_move
    empty_spaces = []

    9.times do |index|
      empty_spaces << index if state.board[index].nil?
    end

    empty_spaces.sample
  end

  def choose_bot_move
    mistake_chance = DIFFICULTIES[state.difficulty]

    if rand(100) < mistake_chance
      random_move
    else
      NewellSimon.choose_move(state.board, "O", "X")
    end
  end

  def play_bot
    state.bot_move ||= choose_bot_move
    state.bot_timer -= 1

    return if state.bot_timer.positive?
    return if state.bot_move.nil?

    place_bot
  end

  def place_bot
    state.board[state.bot_move] = "O"
    state.bot_move = nil
    state.current_player = "X"

    play_move
    check_winner
    check_draw
  end

  def winning_line?(line)
    first, second, third = line.map { |index| state.board[index] }

    !first.nil? && first == second && second == third
  end

  def check_winner
    line = WINNING_LINES.find { |item| winning_line?(item) }
    return if line.nil?

    finish_game(line)
  end

  def finish_game(line)
    state.winner = state.board[line.first]
    state.winning_line = line
    state.game_over = true

    play_victory if state.winner == "X"
  end

  def check_draw
    return if state.game_over
    return if state.board.include?(nil)

    state.winner = "Draw"
    state.game_over = true
  end
end

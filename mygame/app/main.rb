# Based off of the sample TicTacToe game posted at
# https://samples.dragonruby.org/samples/05_mouse/01_mouse_click/index.html
# Retrieved on 2026-10-20

require_relative "tictactoegame"

$game = nil

def tick(args)
  $game ||= TicTacToeGame.new
  $game.args = args
  $game.tick
end

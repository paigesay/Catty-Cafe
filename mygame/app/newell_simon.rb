# Tic Tac Toe strategy rules from Allen Newell and Herbert A. Simon,
# Human Problem Solving (Prentice-Hall, 1972), pages 61-63.

# Chooses moves using the Newell and Simon strategy.
module NewellSimon
  WINNING_LINES = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6]
  ].freeze

  CORNERS = [0, 2, 6, 8].freeze
  SIDES = [1, 3, 5, 7].freeze

  RULES = %i[win block make_fork block_fork center opposite_corner empty_corner empty_side].freeze

  # Check each rule in order
  def self.choose_move(board, player, opponent)
    RULES.each do |rule|
      move = send(rule, board, player, opponent)
      return move unless move.nil?
    end

    nil
  end

  # Rule 1: Win
  def self.win(board, player, _opponent)
    winning_moves(board, player).first
  end

  # Rule 2: Block
  def self.block(board, player, opponent)
    win(board, opponent, player)
  end

  def self.winning_moves(board, player)
    moves = []

    WINNING_LINES.each do |line|
      marks = line.map { |index| board[index] }
      next unless marks.count(player) == 2 && marks.count(nil) == 1

      moves << line.find { |index| board[index].nil? }
    end

    moves.uniq
  end

  def self.fork_moves(board, player)
    moves = []

    9.times do |index|
      next unless board[index].nil?

      copy = board.dup
      copy[index] = player
      moves << index if winning_moves(copy, player).length >= 2
    end

    moves
  end

  # Rule 3: Make a fork
  def self.make_fork(board, player, _opponent)
    fork_moves(board, player).first
  end

  # Rule 4: Block a fork
  def self.block_fork(board, player, opponent)
    forks = fork_moves(board, opponent)

    return nil if forks.empty?
    return forks.first if forks.length == 1

    forcing_move(board, player, opponent) || forks.first
  end

  def self.forcing_move(board, player, opponent)
    9.times do |index|
      next unless board[index].nil?

      copy = board.dup
      copy[index] = player

      return index if safe_threat?(copy, player, opponent)
    end

    nil
  end

  def self.safe_threat?(board, player, opponent)
    threats = winning_moves(board, player)
    return false unless threats.length == 1

    board[threats.first] = opponent
    winning_moves(board, opponent).length < 2
  end

  # Rule 5: Take the center
  def self.center(board, _player, _opponent)
    return 4 if board[4].nil?

    nil
  end

  # Rule 6: Take the opposite corner
  def self.opposite_corner(board, _player, opponent)
    CORNERS.each do |corner|
      opposite = 8 - corner
      return opposite if board[corner] == opponent && board[opposite].nil?
    end

    nil
  end

  # Rule 7: Take an empty corner
  def self.empty_corner(board, _player, _opponent)
    CORNERS.find { |index| board[index].nil? }
  end

  # Rule 8: Take an empty side
  def self.empty_side(board, _player, _opponent)
    SIDES.find { |index| board[index].nil? }
  end
end

# Draws the Catty Cafe background, characters, and board.
module CafeRendering
  def render
    render_background
    render_title
    render_characters
    render_board
    render_status
    render_difficulty
    render_music_controls
  end

  def render_background
    draw_image(0, 0, 1280, 720, "sprites/background_cafe.png")
  end

  def render_title
    draw_panel(420, 630, 440, 75)
    draw_text(640, 697, "Catty Cafe", 10, 1)
    draw_text(640, 657, "The Barista Showdown", 0, 1)
  end

  def render_characters
    render_cat
    render_robot
  end

  def render_cat
    draw_panel(48, 250, 270, 330)
    draw_image(73, 340, 220, 220, "sprites/cat_barista.png")
    draw_text(183, 325, "Cat Barista", 4, 1)
    draw_text(183, 290, "You (X) - Coffee", 1, 1)
  end

  def render_robot
    draw_panel(962, 250, 270, 330)
    draw_image(987, 340, 220, 220, "sprites/robot_barista.png")
    draw_text(1097, 325, "Robo Barista", 4, 1)
    draw_text(1097, 290, "Bot (O) - Cake", 1, 1)
  end

  def render_board
    render_tray

    9.times do |index|
      render_square(index)
    end
  end

  def render_tray
    outputs.primitives << {
      x: 405, y: 127, w: 480, h: 480,
      r: 105, g: 71, b: 55, a: 60
    }.solid

    outputs.primitives << {
      x: 400, y: 132, w: 480, h: 480,
      r: 189, g: 147, b: 115
    }.solid

    outputs.primitives << {
      x: 400, y: 132, w: 480, h: 480,
      r: 152, g: 115, b: 91
    }.border
  end

  def render_square(index)
    position = square_position(index)
    color = square_color(index)

    draw_square(position, color)
    render_piece(index, position)
  end

  def square_color(index)
    return [245, 210, 217] if state.winning_line.include?(index)
    return [249, 220, 226] if hovered_square?(index)

    [255, 240, 220]
  end

  def hovered_square?(index)
    return false if state.game_over
    return false unless valid_move?(index)

    inputs.mouse.inside_rect?(square_position(index))
  end

  def draw_square(position, color)
    pos_x, pos_y, width, height = position

    outputs.primitives << {
      x: pos_x, y: pos_y, w: width, h: height,
      r: color[0], g: color[1], b: color[2]
    }.solid

    outputs.primitives << {
      x: pos_x, y: pos_y, w: width, h: height,
      r: 199, g: 162, b: 139
    }.border
  end

  def render_piece(index, position)
    pos_x, pos_y = position
    mark = state.board[index]

    if mark == "X"
      draw_image(pos_x + 3, pos_y + 3, 136, 136, "sprites/coffee_x.png")
    elsif mark == "O"
      draw_image(pos_x + 3, pos_y + 3, 136, 136, "sprites/cake_o.png")
    end
  end
end

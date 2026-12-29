# Provides drawing helpers for Catty Cafe.
module CafeDrawing
  def draw_panel(pos_x, pos_y, width, height)
    draw_shadow(pos_x, pos_y, width, height)

    outputs.primitives << {
      x: pos_x, y: pos_y, w: width, h: height,
      r: 255, g: 243, b: 230, a: 240
    }.solid

    outputs.primitives << {
      x: pos_x, y: pos_y, w: width, h: height,
      r: 184, g: 145, b: 125
    }.border
  end

  def draw_shadow(pos_x, pos_y, width, height)
    outputs.primitives << {
      x: pos_x + 4,
      y: pos_y - 4,
      w: width,
      h: height,
      r: 105, g: 71, b: 55, a: 45
    }.solid
  end

  def draw_text(pos_x, pos_y, message, size, alignment)
    outputs.primitives << {
      x: pos_x, y: pos_y,
      text: message,
      size_enum: size,
      alignment_enum: alignment,
      r: 105, g: 71, b: 55
    }.label
  end

  def draw_image(pos_x, pos_y, width, height, path)
    outputs.primitives << {
      x: pos_x, y: pos_y,
      w: width, h: height,
      path: path
    }.sprite
  end
end

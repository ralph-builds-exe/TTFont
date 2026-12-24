# MIT LICENSE - Copyright (c) Ralph Desir 2026
# Description: An Object class, extension for type checking.

class Object
  def point?
    self.is_a?(Point)
  end

  def rect?
    self.is_a?(Rect)
  end

  def color?
    self.is_a?(Color)
  end

  def image?
    self.is_a?(Image)
  end

  def sprite?
    self.is_a?(Sprite)
  end
end

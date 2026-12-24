# MIT LICENSE - Copyright (c) 2025 Ralph Desir
# Description: Example Program

load_native 'TTFont.so'
load_mrb    'Test.rb'
load_mrb    'Object.rb'
load_mrb    'RunTests.rb'

Window.set_title 'True Type Font Example'
Window.show

font = TTFont.new 'JetBrainsMono-Bold.ttf', 'Hello, world!', 60

while true
  Input.update

  break if Input.quit?

  Renderer.refresh

  # Center Text

  font.dest.x = (Window.width - font.dest.width)   / 2
  font.dest.y = (Window.height - font.dest.height) / 2

  # Modulate Color

  font.color.red   += 1
  font.color.green -= 1
  font.color.blue  += 1

  # Advance Font State

  font.update

  Renderer.draw
end

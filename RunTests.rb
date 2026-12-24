# MIT LICENSE - Copyright (c) Ralph Desir 2026
# Description: Test for the TTFont class.

PATH_TTFONT = 'RunTests.rb'.freeze

def instance_methods_defined?
  ttfont = TTFont.new('JetBrainsMono-Bold.ttf', 'Hello, world!', 30)

  %w(
      update
      dest
      color
      center
      angle
      flip
      blend
      angle=
      flip=
      blend=
    ).methods_defined? :within => ttfont
end

def instance_methods_image_kinds?
  ttfont = TTFont.new('JetBrainsMono-Bold.ttf', 'Hello, world!', 30)

  ttfont.update.nil?   &&
  ttfont.dest.rect?    &&
  ttfont.color.color?  &&
  ttfont.center.point? &&
  ttfont.angle.float?  &&
  ttfont.flip.int?     &&
  ttfont.blend.int?
end

send_test :found_at => PATH_TTFONT, :within_block => :methods? do
  failure? instance_methods_defined?

  format = 'An Instance Methods for %s is returning the wrong kind!'

  failure? instance_methods_image_kinds?,  :message => formatted_message(format, TTFont)

  PASSING
end

def expected_dest?(font, x: 0, y: 0, width: 0, height: 0)
  font.dest.x.eql?(x)          &&
  font.dest.y.eql?(y)          &&
  font.dest.width.eql?(width)  &&
  font.dest.height.eql?(height)
end

def expected_src?(font, x: 0, y: 0, width: 0, height: 0)
  font.src.x.eql?(x)          &&
  font.src.y.eql?(y)          &&
  font.src.width.eql?(width)  &&
  font.src.height.eql?(height)
end

def expected_color?(font, red: 0, green: 0, blue: 0, alpha: 0)
  font.color.red.eql?(red)     &&
  font.color.green.eql?(green) &&
  font.color.blue.eql?(blue)   &&
  font.color.alpha.eql?(alpha)
end

def expected_center?(font, x: 0, y: 0)
  font.center.x.eql?(x) && font.center.y.eql?(y)
end

def graphics_rendering_ttfont?
  status_update = nil
  status_dest   = nil
  status_color  = nil
  status_center = nil
  status_angle  = nil
  status_flip   = nil
  status_blend  = nil
  font          = TTFont.new('JetBrainsMono-Bold.ttf', 'Hello, world!', 30)

  simulate_main_loop do
    font.dest.x += 1
    font.dest.y += 1
    font.dest.w -= 2
    font.dest.h -= 2

    status_dest = expected_dest?(
                                  font,
                                  x:      1.0,
                                  y:      1.0,
                                  width:  232.0,
                                  height: 38.0
                                )

    font.color.red   -= 1
    font.color.green -= 1
    font.color.blue  -= 1
    font.color.alpha -= 1

    status_color = expected_color?(
                                    font,
                                    red:   254,
                                    green: 254,
                                    blue:  254,
                                    alpha: 254
                                  )

    font.center.x += 2
    font.center.y += 2

    status_center = expected_center?(font, x: 2.0, y: 2.0)

    font.angle += 2.2
    status_angle = font.angle.eql?(2.2)

    font.flip   = Renderer::FLIP_VERT
    status_flip = font.flip.eql?(Renderer::FLIP_VERT)

    font.blend   = Renderer::BLEND_ALPHA
    status_blend = font.blend.eql?(Renderer::BLEND_ALPHA)

    status_update = font.update.nil?

    break
  end

  status_update &&
  status_dest   &&
  status_center &&
  status_angle  &&
  status_flip   &&
  status_blend
end

send_test :found_at => PATH_TTFONT, :within_block => :graphics? do
  failure? graphics_rendering_ttfont?, :message => 'The TTFont rendering test failed!'

  PASSING
end

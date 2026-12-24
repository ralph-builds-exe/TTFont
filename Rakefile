# General Documentation:    https://ruby.github.io/rake/
# Domain-Specific Language: https://ruby.github.io/rake/Rake/DSL.html

require          'rake/clean'
require_relative 'Tasks/tasks.rb'

# Command Names

EXTENSION  = ENV['EXTENSION'] || 'TTFont.so'
COMPILER_C = ENV['CC']        || 'cc'
EXECUTABLE = 'game'

# Paths

DIRNAME_SOURCE  = 'Src'
DIRNAME_INCLUDE = 'Include'

# Flags

FLAGS_OPTIMIZATION = %w(-O2).join(' ')
FLAGS_WARNING      = %w(-Wall -Werror -Wextra).join(' ')
FLAGS_INCLUDE      = %W(-I #{DIRNAME_INCLUDE}).join(' ')
LEVEL_ASSERT       = ENV['ASSERT_LEVEL'] || '2'
FLAGS_DEFINE       = %W(-D _GNU_SOURCE -D SDL_ASSERT_LEVEL=#{LEVEL_ASSERT}).join(' ')
FLAGS_RELOCATION   = %w(-fpic).join(' ')
SOURCES            = FileList["#{DIRNAME_SOURCE}/*.c"]
PKGS               = %w(game-mruby sdl3 sdl3-ttf).join(' ')

# Specifications

build :the_extension => EXTENSION, :with_the_compiler => COMPILER_C do |compiler|
  compiler.optimizations = FLAGS_OPTIMIZATION
  compiler.warnings      = FLAGS_WARNING
  compiler.includes      = FLAGS_INCLUDE
  compiler.defines       = FLAGS_DEFINE
  compiler.relocation    = FLAGS_RELOCATION
  compiler.sources       = SOURCES
  compiler.pkgs          = PKGS
end

generate_file

test :using => EXECUTABLE, :compile_using => {c_compiler: COMPILER_C, :with_these_pkgs => PKGS} do |path|
  path.graphics = 'Tests/Graphics'
end

CLEAN.include("#{DIRNAME_SOURCE}/*.o", EXTENSION)

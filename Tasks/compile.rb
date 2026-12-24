# MIT LICENSE - Copyright (c) Ralph Desir 2026
#
# This script implements the task definition for automating the use of an mruby bytecode compiler.

module GameAutomation
  module Compile
    def self.bytecode_array(compiler, source)
      desc 'Compile a Ruby file into a byte array'
      task __method__, [:filename] do |task, args|
        filename = args[:filename]
        basename = File.basename(filename, '.rb')
        path     = "#{source}/#{filename}"

        sh("#{compiler} -B #{basename}_symbol #{path}")

        yield if block_given?
      end
    end

    def self.bytecode_file(compiler, source)
      desc 'Compile a Ruby file into a bytecode file'
      task __method__, [:filename] do |task, args|
        filename = args[:filename]
        path     = "#{source}/#{filename}"

        sh("#{compiler} #{path}")

        yield if block_given?
      end
    end
  end
end

def compile(symbol, to: nil, with_the_compiler: nil)
  Compile.send(symbol, with_the_compiler, to) { yield if block_given? }
end

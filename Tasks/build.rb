# MIT LICENSE - Copyright (c) Ralph Desir 2026
#
# Build
#
# This script implements the task definition for the build task. The build task automates the compiling and
# linking steps to create a binary.

module GameAutomation
  module Build
    def self.extension(compiler, spec, extension)
      cflags  = %W(#{spec.optimizations} #{spec.warnings} #{spec.includes} #{spec.defines} #{spec.relocation}).join(' ')
      objects = spec.sources.ext('.o')

      compile(compiler, cflags, spec.pkgs)

      link_extension(compiler, cflags, objects, extension, spec.pkgs)
    end

    def self.pkg_config(opt, pkgs)
      `pkg-config --#{opt} #{pkgs}`
    end

    def self.compile(compiler, cflags, pkgs)
      rule '.o' => '.c' do |file_task|
        src      = file_task.source
        obj      = "#{File.basename src, '.c'}.o"
        dirname  = src.split('/').first
        path_obj = "#{dirname}/#{obj}"

        # Compile individual object files.
        sh "#{compiler} #{cflags} -c #{src} -o #{path_obj} #{ pkg_config('cflags', pkgs) }"
      end
    end

    def self.link_extension(compiler, cflags, objects, extension, pkgs)
      desc 'Builds all source files'
      task :build => objects do
        # Link object files into the binary extension.
        sh "#{compiler} #{cflags} #{objects} -shared -o #{extension} #{ pkg_config('libs', pkgs) }"
      end
    end
  end
end

def build(the_extension: nil, with_the_compiler: nil)
  spec = Struct.new(:CompilerCSpec,
                    :optimizations,
                    :warnings,
                    :includes,
                    :defines,
                    :relocation,
                    :sources,
                    :pkgs).new

  # Set Specifications
  yield(spec)

  # Build based on specifications.
  Build.extension(with_the_compiler, spec, the_extension)
end

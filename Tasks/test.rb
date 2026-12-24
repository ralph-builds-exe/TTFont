# MIT LICENSE - Copyright (c) Ralph Desir 2026
#
# Rake Extension DSL For Test Automation
#
# This script is meant to be required into a Rakefile and configured to automate one or more standardized tests.
# The standardized tests are:
# + general       - Test the general subsystem.
# + graphics      - Test the graphics subsystem.
# + inputs        - Test the inputs subsystem.
# + audio         - Test the audio subsystem.
# + environments  - Test if the environment variables work the way they're supposed to.
#
# Each set of tests are just projects, they are in directories like 'Tests/Graphics', and are run with the platform,
# executable. So there must be a Start.rb or some other entry point script.
#
# Example: This example tests two cases, graphics and inputs.
# `require_relative 'Tasks/test.rb'`
#
# ```ruby
# # The path here is reletive to where the testing scripts are, so '../../' for 'Tests/Graphics'.
# # Each test should be a subdirectory of 'Tests'.
# # The keyword arguments are all required, because some tests may use a compiler as part of the testing process.
# test :using => "../../#{EXECUTABLE}", :compile_using => {c_compiler: COMPILER_C, :with_these_pkgs => PKGS} do |path|
#  path.graphics = 'Tests/Graphics'
#  path.inputs   = 'Tests/Inputs'
# end
# ```
#
# You may need to install rubyzip because the tests require testing a zip archive, so run this command if you don't have
# rubyzip installed:
#
# bundle install
#
# You can run all tests like this:
# rake test
#
# or you can run selected tests, for example:
# rake "test[graphics]"

require 'zip'

module GameAutomation
  class Test
    attr_accessor :general
    attr_accessor :graphics
    attr_accessor :inputs
    attr_accessor :audio
    attr_accessor :environments

    def initialize(bin, compile_using)
      @bin           = bin
      @compile_using = compile_using

      yield(self)

      desc 'Run a specified set of tests'
      task :test, [:which] do |task, args|
        which = args[:which]

        if which.nil?
          run_check_symbols if @check_symbols
          run_environments  if @environments
          run_graphics      if @graphics
          run_inputs        if @inputs
          run_audio         if @audio
          run_general       if @general
        else
          send("run_#{which}")
        end
      end
    end

    private

    def run_cmd_bin(path, env='', options: nil)
      cd(path) { sh("#{env} #{@bin} #{options}") }
    end

    def run_cmd_c_compiler(path, env='', options: nil, pkgs: @compile_using[:with_these_pkgs])
      pkg_configs = "$(pkg-config --cflags --libs #{pkgs})"

      cd(path) { sh("#{env} #{@compile_using[:c_compiler]} #{options} #{pkg_configs}") }
    end

    def c_compiler?
      !@compile_using[:c_compiler].nil?
    end

    def run_cmd_remove(path, filename)
      cd(path) { rm(filename) }
    end

    def create_archive(filename)
      cd(@environments) do
        # Keep only if files relevant to testing within archives
        filenames = Dir.entries('.').keep_if do |entry|
          !entry.include?('SDLFile') && !entry.eql?('.') && !entry.eql?('..')
        end

        Zip::File.open(filename, create: true) do |zip_file|
          filenames.each { |filename| zip_file.add(filename, filename) }
        end
      end
    end

    def run_check_symbols
      run_cmd_bin(@check_symbols)
    end

    def run_environments
      filename_src     = 'Entry.c'
      filename_output  = 'Test.so'
      filename         = 'Test.zip'
      options_build_so = "-fpic -I ../../Include #{filename_src} -shared -o #{filename_output}"

      run_cmd_c_compiler(@environments, options: options_build_so) if c_compiler?

      # Run outside Archive.
      env = 'PLATFORM_START_PATH="Init.rb" PLATFORM_NO_GRAPHICS=true PLATFORM_NO_INPUTS=true PLATFORM_NO_AUDIO=true'
      run_cmd_bin(@environments, env)

      create_archive(filename)

      # If an error happens here, a rubyzip archive may be left behind, which will cause problems when re-running
      # the "rake test" command. To avoid having to manually remove the archive, I ensure that the archive is
      # still removed automatically even after an exception is raised.
      begin
        # Run inside Archive.
        env = 'PLATFORM_START_PATH=Init.rb PLATFORM_NO_GRAPHICS=true PLATFORM_NO_INPUTS=true PLATFORM_NO_AUDIO=true PLATFORM_PHYSFS_ARCHIVE=Test.zip ARCHIVE_HAS_WRITE=false'
        run_cmd_bin(@environments, env)
      ensure
        run_cmd_remove(@environments, filename_output)
        run_cmd_remove(@environments, filename)
      end
    end

    def run_graphics
      run_cmd_bin(@graphics)
    end

    def run_inputs
      run_cmd_bin(@inputs)
    end

    def run_audio
      run_cmd_bin(@audio, 'SDL_AUDIO_DRIVER=dummy')
    end

    def run_general
      bin = 'cmd'

      run_cmd_c_compiler(@general, options: "cmd.c -o #{bin}") if c_compiler?

      run_cmd_bin(@general, options: '-foo -bar')

      run_cmd_remove(@general, bin)
    end
  end
end

def test(using: nil, compile_using: nil)
  Test.new(using, compile_using) { |spec| yield(spec) }
end

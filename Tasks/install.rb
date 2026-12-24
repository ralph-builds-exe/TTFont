# MIT LICENSE - Copyright (c) Ralph Desir 2026
#
# This script implements the task definition for installing and uninstalling. The process of installing involves
# the installing of the build then the copying of all of the includes in the Include/Native to $PREFIX/include/PlatformNDK.
# Uninstalling is the reverse of this.

module GameAutomation
  module Installer
    def self.install(executable, prefix)
      desc 'Moves install files to the install path'
      task __method__ do |task|
        verbose = !task.application.options.silent

        FileUtils.install(executable, prefix, verbose: verbose)

        yield(task) if block_given?
      end
    end

    def self.uninstall(executable, prefix)
      desc 'Removes install files from the install path'
      task __method__ do |task|
        verbose = !task.application.options.silent

        cd(prefix, verbose: verbose) { rm_f(executable, verbose: verbose) }

        yield(task) if block_given?
      end
    end
  end
end

def installer(symbol, executable, to: nil)
  Installer.send(symbol, executable, to) { |task| yield(task) if block_given? }
end

# MIT LICENSE - Copyright (c) Ralph Desir 2026
#
# Tasks
#
# This is a master script, that loads in all of the required task definitions, used inside the `Rakefile`.

require 'rake/dsl_definition'
require 'rake/file_list'

include Rake::DSL

# Defined in build.rb.
task :default => :build

# All modules and classes in the below scripts should live in this namespace to
# avoid potential name clashes with rake or other libraries!
module GameAutomation
end

include GameAutomation

require_relative 'build.rb'
require_relative 'compile.rb'
require_relative 'install.rb'
require_relative 'test.rb'
require_relative 'generate_file.rb'

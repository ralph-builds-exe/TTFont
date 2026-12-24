# MIT LICENSE - Copyright (c) Ralph Desir 2026
# Description: 

module GameAutomation
  module GenerateFile
    COPYRIGHT   = "MIT LICENSE - Copyright (c) Ralph Desir #{Time.now.year}".freeze
    DESCRIPTION = 'Description: '.freeze

    def self.md(aux: nil)
      %Q[*Document Written By: [Your Name Here]*]
    end

    def self.rb(aux: nil)
      %Q[# #{COPYRIGHT}
# #{DESCRIPTION}

]
    end

    def self.h(aux: nil)
      %Q[// #{COPYRIGHT}
// #{DESCRIPTION}
#ifndef #{aux}
#define #{aux}

#endif // #{aux}]
    end

    def self.c(aux: nil)
      %Q[// #{COPYRIGHT}
// #{DESCRIPTION}

]
    end
  end
end

def generate_file
  desc 'Write a file based on templates for .h, .c, .rb, & .md'
  task __method__, [:path] do |task, args|
    path     = args[:path]
    extname  = File.extname(path)
    basename = File.basename(path, extname)
    guard    = "#{basename.upcase}_H"

    method = extname.split('.').last

    File.write(path, GameAutomation::GenerateFile.send(method, :aux => guard))
  end
end

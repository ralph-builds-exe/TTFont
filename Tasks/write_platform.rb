# This is used in `Tasks/build.rb` see that script for more information on this script.

COPYRIGHT   = "MIT LICENSE - Copyright (c) Ralph Desir #{Time.now.year}"
DESCRIPTION = 'Description: A file generated during the building process to get the correct underlying platform.'

def my_uname
  mach = `uname -m`.chomp
  name = `uname -s`.chomp

  "#{mach}-#{name.downcase}"
end

HEADER  = %Q[// #{COPYRIGHT}
// #{DESCRIPTION}
#ifndef PLATFORM_PLATFORM_H
#define PLATFORM_PLATFORM_H

#define PLATFORM_PLATFORM "#{my_uname}"

#endif /*PLATFORM_PLATFORM_H*/
]

def write_platform
  File.write('Include/Native/Platform.h', HEADER)
end

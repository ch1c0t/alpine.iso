require "./alpine.iso/*"

VERSION = "0.0.0"

case ARGV.size
when 1
  case ARGV[0]
  when "-v", "version", "--version"
    puts VERSION
    exit
  when "-h", "help", "--help"
    print_help
    exit
  end
end

require "../alpine_iso"
require "./alpine.iso/*"

begin
  AlpineISO.run(ARGV.dup)
rescue error
  STDERR.puts "alpine.iso: #{error.message}"
  exit 1
end

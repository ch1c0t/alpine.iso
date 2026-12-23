require "../alpine_iso"
require "./alpine.iso/*"

begin
  AlpineISO.run(ARGV.dup)
rescue error
  STDERR.puts "alpine.iso: #{error.message}"
  exit 1
end

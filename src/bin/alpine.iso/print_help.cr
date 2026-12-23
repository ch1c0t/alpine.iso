HELP_MESSAGE = <<-S
alpine.iso builds custom Alpine Linux ISO images natively on Alpine.

Usage:
  alpine.iso init [CONFIG.yml]
  alpine.iso validate CONFIG.yml
  alpine.iso doctor
  alpine.iso prepare CONFIG.yml DIRECTORY
  alpine.iso build CONFIG.yml
  alpine.iso CONFIG.yml

Commands:
  init       Write an example configuration.
  validate   Validate a configuration without building.
  doctor     Check the Alpine host and build dependencies.
  prepare    Generate the mkimage profile and apkovl scripts.
  build      Build an ISO using the host's Alpine mkimage tools.

The build runs Alpine aports/scripts/mkimage.sh directly.
S

def print_help
  puts HELP_MESSAGE
end

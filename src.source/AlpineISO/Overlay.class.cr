include AlpineISO::OverlayHeader
include AlpineISO::OverlayWorld
include AlpineISO::OverlayServices
include AlpineISO::OverlayModules
include AlpineISO::OverlayGuestAgent
include AlpineISO::OverlayConsoleFont

def initialize(@config : AlpineISO::Config)
end

def script : String
  String.build do |io|
    header(io)
    consolefont(io)
    world(io)
    services(io)
    modules(io)
    guest_agent(io) if @config.guest_agent?
    io << "tar -c -C \"$tmp\" etc | gzip -9n > "
    io << "\"$HOSTNAME.apkovl.tar.gz\"\n"
  end
end

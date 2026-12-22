class Overlay
  include OverlayHeader
  include OverlayWorld
  include OverlayServices
  include OverlayModules
  include OverlayGuestAgent

  def initialize(@config : Config)
  end

  def script : String
    String.build do |io|
      header(io)
      world(io)
      services(io)
      modules(io)
      guest_agent(io) if @config.guest_agent?
      io << "tar -c -C \"$tmp\" etc | gzip -9n > "
      io << "\"$HOSTNAME.apkovl.tar.gz\"\n"
    end
  end
end

module OverlayWorld
  private def world(io : IO)
    io << "makefile root:root 0644 \"$tmp/etc/apk/world\" <<'EOF'\n"
    io << "alpine-base\n"
    @config.packages.each { |name| io << "#{name}\n" }
    io << "EOF\n"
  end
end

module OverlayModules
  private def modules(io : IO)
    names = @config.modules
    return if names.empty?
    io << "makefile root:root 0644 \"$tmp/etc/modules\" <<'EOF'\n"
    names.each { |name| io << "#{name}\n" }
    io << "EOF\n"
  end
end

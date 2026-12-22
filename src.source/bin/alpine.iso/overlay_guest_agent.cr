module OverlayGuestAgent
  private def guest_agent(io : IO)
    io << "mkdir -p \"$tmp/etc/conf.d\"\n"
    io << "makefile root:root 0644 \"$tmp/etc/conf.d/qemu-guest-agent\" "
    io << "<<'EOF'\nGA_METHOD=\"virtio-serial\"\n"
    io << "GA_PATH=\"$(for name in /sys/class/virtio-ports/*/name; do\n"
    io << "  [ -r \"$name\" ] || continue\n"
    io << "  [ \"$(cat \"$name\")\" = "
    io << "\"org.qemu.guest_agent.0\" ] || continue\n"
    io << "  device=\"$(basename \"$(dirname \"$name\")\")\"\n"
    io << "  printf '/dev/%s\\n' \"$device\"\n"
    io << "  break\ndone)\"\nEOF\n"
  end
end

module OverlayHeader
  private def header(io : IO)
    io << "#!/bin/sh -e\nHOSTNAME=\"$1\"\n"
    io << "if [ -z \"$HOSTNAME\" ]; then exit 1; fi\n"
    io << "tmp=\"$(mktemp -d)\"\ntrap 'rm -rf \"$tmp\"' EXIT\n"
    io << "makefile() { OWNER=\"$1\"; PERMS=\"$2\"; FILE=\"$3\"; "
    io << "cat > \"$FILE\"; chown \"$OWNER\" \"$FILE\"; "
    io << "chmod \"$PERMS\" \"$FILE\"; }\n"
    io << "rc_add() { mkdir -p \"$tmp/etc/runlevels/$2\"; "
    io << "ln -sf \"/etc/init.d/$1\" "
    io << "\"$tmp/etc/runlevels/$2/$1\"; }\n"
    io << "mkdir -p \"$tmp/etc/network\" \"$tmp/etc/apk\"\n"
    io << "makefile root:root 0644 \"$tmp/etc/hostname\" <<EOF\n"
    io << "$HOSTNAME\nEOF\n"
    io << "makefile root:root 0644 "
    io << "\"$tmp/etc/network/interfaces\" <<EOF\n"
    io << "auto lo\niface lo inet loopback\n"
    io << "auto eth0\niface eth0 inet dhcp\nEOF\n"
  end
end

module Doctor
  def self.check!(checksum : Bool = true) : Nil
    unless File.file?("/etc/alpine-release")
      raise Exception.new("builds must run on Alpine Linux")
    end
    missing = missing_commands(checksum)
    return if missing.empty?
    raise Exception.new("missing tools: #{missing.join(", ")}. " +
      "Install alpine-sdk alpine-conf git grub-efi mtools " +
      "squashfs-tools xorriso.")
  end

  def self.missing_commands(checksum : Bool) : Array(String)
    required = %w(
      abuild-keygen abuild-sign apk fakeroot git grub-mkimage
      mcopy mformat mksquashfs openssl update-kernel xorrisofs
    )
    required += %w(sha256sum sha512sum) if checksum
    required.reject do |name|
      command = "command -v #{name} >/dev/null 2>&1"
      Process.run("sh", ["-c", command]).success?
    end
  end
end

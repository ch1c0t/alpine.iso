require "yaml"

module AlpineISO
  module Run
    def run(args : Array(String)) : Nil
      command = args.shift?
      case command
      when "-h", "help", "--help", nil
        puts ::HELP_MESSAGE
      when "init"
        init(args.shift? || "alpine.iso.yml")
      when "validate"
        validate(argument(args, "CONFIG.yml"))
      when "doctor"
        doctor
      when "prepare"
        prepare(argument(args, "CONFIG.yml"), argument(args, "DIRECTORY"))
      when "build"
        build(argument(args, "CONFIG.yml"))
      else
        dispatch_file(command)
      end
    end
    
    private def argument(args, name)
      args.shift? || raise ArgumentError.new("expected #{name}")
    end
    
    private def dispatch_file(command : String?) : Nil
      if command
        return build(command) if command.ends_with?(".yml")
        return build(command) if command.ends_with?(".yaml")
      end
      raise ArgumentError.new("unknown command: #{command}")
    end
    
    private def init(path)
      raise ArgumentError.new("#{path} already exists") if File.exists?(path)
      File.write(path, DEFAULT_CONFIG)
      puts "Created #{path}"
    end
    
    private def validate(path)
      Config.read(path).validate!
      puts "Configuration is valid: #{path}"
    end
    
    private def doctor
      Doctor.check!
      puts "Alpine ISO build prerequisites are installed."
    end
    
    private def prepare(config_path, directory)
      config = Config.read(config_path)
      config.validate!
      workspace = Workspace.new(config, config_path, directory)
      workspace.write
      puts "Build files prepared in #{workspace.path}"
    end
    
    private def build(path)
      config = Config.read(path)
      config.validate!
      iso = Builder.new(config, path).run
      puts "ISO created: #{iso}"
    end
  end

  DEFAULT_CONFIG = <<-YAML
  alpine:
    arch: x86_64
    branch: v3.25
    mirror: https://dl-cdn.alpinelinux.org/alpine
    packages:
      - qemu-guest-agent
      - qemu-guest-agent-openrc
      - font-terminus
      - kbd
    services:
      boot:
        - consolefont
      default:
        - qemu-guest-agent
    modules:
      - virtio_console
  
  iso:
    tag: v3.25.1
    output_dir: ~/Downloads/ISOs
    filename: alpine-virt-custom-v3.25.1-x86_64.iso
    profile: virt
    hostname: alpine
    aports_repository: https://gitlab.alpinelinux.org/alpine/aports.git
    aports_branch: 3.25-stable
    checksum: true
    offline: false
  
  state_dir: ~/.local/state/alpine.iso/runs
  YAML
  
  extend Run

  class AlpineConfig
    module Validate
      def validate! : Nil
        raise ArgumentError.new("invalid Alpine architecture") unless
          arch.matches?(/\A[a-z0-9_]+\z/)
        raise ArgumentError.new("invalid Alpine branch") unless
          branch.matches?(/\A[a-zA-Z0-9._-]+\z/)
        raise ArgumentError.new("invalid Alpine mirror") unless
          mirror.matches?(/\Ahttps:\/\/[A-Za-z0-9._:\/-]+\z/)
        validate_packages
        validate_services
        validate_modules
      end
      
      private def validate_packages : Nil
        invalid = packages.any? do |name|
          !name.matches?(/\A[A-Za-z0-9][A-Za-z0-9._+@=<>~-]*\z/)
        end
        raise ArgumentError.new("invalid package name") if invalid
      end
    end
  
    module ValidateServices
      private def validate_services : Nil
        services.each do |level, names|
          raise ArgumentError.new("invalid runlevel") unless
            level.matches?(/\A[a-zA-Z0-9_-]+\z/)
          names.each do |name|
            raise ArgumentError.new("invalid service name") unless
              name.matches?(/\A[a-zA-Z0-9_-]+\z/)
          end
        end
      end
      
      private def validate_modules : Nil
        invalid = modules.any? do |name|
          !name.matches?(/\A[a-zA-Z0-9_-]+\z/)
        end
        raise ArgumentError.new("invalid kernel module name") if invalid
      end
    end
  
    include YAML::Serializable
    include Validate
    include ValidateServices
    
    property arch : String = "x86_64"
    property branch : String = "v3.25"
    property mirror : String =
      "https://dl-cdn.alpinelinux.org/alpine"
    property packages : Array(String) =
      ["font-terminus", "kbd"]
    property services : Hash(String, Array(String)) =
      {"boot" => ["consolefont"]}
    property modules : Array(String) = [] of String
    
    def initialize
      @arch = "x86_64"
      @branch = "v3.25"
      @mirror = "https://dl-cdn.alpinelinux.org/alpine"
      @packages = ["font-terminus", "kbd"]
      @services = {"boot" => ["consolefont"]}
      @modules = [] of String
    end
  end

  class ISOConfig
    module Validate
      def validate! : Nil
        raise ArgumentError.new("invalid ISO filename") unless
          filename.matches?(/\A[A-Za-z0-9][A-Za-z0-9_.-]*\.iso\z/)
        raise ArgumentError.new("invalid ISO release tag") unless
          tag.matches?(/\Av?[A-Za-z0-9._-]+\z/)
        raise ArgumentError.new("invalid aports branch") unless
          aports_branch.matches?(/\A[A-Za-z0-9._-]+\z/)
        raise ArgumentError.new("invalid aports repository") unless
          aports_repository.matches?(/\Ahttps:\/\/[A-Za-z0-9._:\/-]+\z/)
        raise ArgumentError.new("invalid ISO profile") unless
          %w(virt standard extended).includes?(profile)
        raise ArgumentError.new("invalid hostname") unless
          hostname.matches?(/\A[a-zA-Z0-9][a-zA-Z0-9.-]*\z/)
        raise ArgumentError.new("output_dir is empty") if
          output_dir.strip.empty?
      end
    end
  
    include YAML::Serializable
    include Validate
    
    property tag : String = "v3.25.1"
    property output_dir : String = "~/Downloads/ISOs"
    property filename : String = "alpine-custom.iso"
    property profile : String = "virt"
    property hostname : String = "alpine"
    property aports_repository : String =
      "https://gitlab.alpinelinux.org/alpine/aports.git"
    property aports_branch : String = "3.25-stable"
    property checksum : Bool = true
    property offline : Bool = false
    
    def initialize
      @tag = "v3.25.1"
      @output_dir = "~/Downloads/ISOs"
      @filename = "alpine-custom.iso"
      @profile = "virt"
      @hostname = "alpine"
      @aports_repository =
        "https://gitlab.alpinelinux.org/alpine/aports.git"
      @aports_branch = "3.25-stable"
      @checksum = true
      @offline = false
    end
  end

  class Config
    module Packages
      def packages : Array(String)
        values = alpine.packages.dup
        if guest_agent?
          values.concat(["qemu-guest-agent", "qemu-guest-agent-openrc"])
        end
        values.uniq
      end
      
      def guest_agent? : Bool
        alpine.packages.includes?("qemu-guest-agent") ||
          alpine.services.values.any? do |names|
            names.includes?("qemu-guest-agent")
          end
      end
      
      def consolefont? : Bool
        alpine.services.values.any? do |names|
          names.includes?("consolefont")
        end
      end
      
      def modules : Array(String)
        values = alpine.modules.dup
        values << "virtio_console" if guest_agent?
        values.uniq
      end
    end
  
    module Validate
      def validate! : Nil
        alpine.validate!
        iso.validate!
        if consolefont?
          missing = %w(font-terminus kbd).reject do |name|
            packages.includes?(name)
          end
          unless missing.empty?
            message = "consolefont requires #{missing.join(", ")}"
            raise ArgumentError.new(message)
          end
        end
        raise ArgumentError.new("state_dir is empty") if
          state_dir.strip.empty?
      end
    end
  
    include YAML::Serializable
    include Validate
    include Packages
    
    property alpine : AlpineISO::AlpineConfig =
      AlpineISO::AlpineConfig.new
    property iso : AlpineISO::ISOConfig = AlpineISO::ISOConfig.new
    property state_dir : String =
      "~/.local/state/alpine.iso/runs"
    
    def self.read(path : String) : AlpineISO::Config
      from_yaml(File.read(path))
    end
  end

  module CommandRunner
    def self.run!(
      name : String, args : Array(String), log : IO,
      env : Hash(String, String)? = nil, chdir : String? = nil
    ) : Nil
      status = Process.run(name, args, env: env, chdir: chdir,
        output: log, error: log)
      return if status.success?
      raise Exception.new("#{name} exited with #{status.exit_code}")
    end
    
    def self.capture!(name, args, env, chdir, log) : String
      output = IO::Memory.new
      status = Process.run(name, args, env: env, chdir: chdir,
        output: output, error: log)
      raise Exception.new("#{name} failed") unless status.success?
      output.to_s.strip
    end
  end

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

  module Paths
    def self.expand(path : String) : String
      home = ENV["HOME"]? || "."
      File.expand_path(path.sub(/^~/, home))
    end
    
    def self.unique_run_dir(base : String) : String
      Dir.mkdir_p(base)
      name = "#{Time.utc.to_unix_ms}-#{Process.pid}"
      path = File.join(base, name)
      suffix = 0
      while File.exists?(path)
        suffix += 1
        path = File.join(base, "#{name}-#{suffix}")
      end
      Dir.mkdir_p(path)
      File.chmod(path, 0o700)
      path
    end
  end

  module CachePaths
    private def cache_root : String
      File.join(
        AlpineISO::Paths.expand(@config.state_dir),
        "cache"
      )
    end
    
    private def branch_key(value : String) : String
      value.gsub(/[^A-Za-z0-9._-]/, "-")
    end
    
    private def aports_cache_dir : String
      File.join(
        cache_root,
        "aports",
        branch_key(@config.iso.aports_branch)
      )
    end
    
    private def package_cache_dir : String
      File.join(
        cache_root,
        "packages",
        branch_key(@config.alpine.branch),
        @config.alpine.arch
      )
    end
  end

  module OverlayGuestAgent
    def guest_agent(io : IO)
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

  module OverlayHeader
    def header(io : IO)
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

  module OverlayModules
    def modules(io : IO)
      names = @config.modules
      return if names.empty?
      io << "makefile root:root 0644 \"$tmp/etc/modules\" <<'EOF'\n"
      names.each { |name| io << "#{name}\n" }
      io << "EOF\n"
    end
  end

  module OverlayServices
    def services(io : IO)
      defaults = {
        "sysinit"  => %w(devfs dmesg mdev hwdrivers modloop),
        "boot"     => %w(hwclock modules sysctl hostname bootmisc syslog),
        "shutdown" => %w(mount-ro killprocs savecache),
      }
      defaults.each do |level, names|
        names.each { |name| io << "rc_add #{name} #{level}\n" }
      end
      @config.alpine.services.each do |level, names|
        names.each { |name| io << "rc_add #{name} #{level}\n" }
      end
    end
  end

  module OverlayConsoleFont
    def consolefont(io : IO) : Nil
      return unless @config.consolefont?
      io << "mkdir -p \"$tmp/etc/conf.d\"\n"
      io << "makefile root:root 0644 \"$tmp/etc/conf.d/consolefont\" "
      io << "<<'EOF'\n"
      io << "consolefont=\"ter-124n.psf.gz\"\nEOF\n"
    end
  end

  module OverlayWorld
    def world(io : IO)
      io << "makefile root:root 0644 \"$tmp/etc/apk/world\" <<'EOF'\n"
      io << "alpine-base\n"
      @config.packages.each { |name| io << "#{name}\n" }
      io << "EOF\n"
    end
  end

  class Profile
    def initialize(@config : AlpineISO::Config)
    end
    
    def script : String
      iso = @config.iso
      String.build do |io|
        io << "profile_alpineiso() {\n"
        io << "  profile_#{iso.profile}\n"
        io << "  title=\"Custom Alpine\"\n"
        io << "  desc=\"Built with alpine.iso\"\n"
        io << "  image_name=\"alpine-custom\"\n"
        io << "  output_filename=\"#{iso.filename}\"\n"
        io << "  apks=\"$apks"
        @config.packages.each { |name| io << " #{name}" }
        io << "\"\n"
        io << "  apkovl=\"genapkovl-alpineiso.sh\"\n"
        io << "  hostname=\"#{iso.hostname}\"\n"
        io << "}\n"
      end
    end
  end

  class Overlay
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
  end

  class Workspace
    getter path : String
    
    def initialize(
      @config : AlpineISO::Config,
      @config_path : String,
      directory : String
    )
      @path = AlpineISO::Paths.expand(directory)
    end
    
    def write : Nil
      Dir.mkdir_p(path)
      File.copy(@config_path, File.join(path, "config.yml"))
      profile = AlpineISO::Profile.new(@config).script
      overlay = AlpineISO::Overlay.new(@config).script
      write_script("mkimg.alpineiso.sh", profile)
      write_script("genapkovl-alpineiso.sh", overlay)
    end
    
    private def write_script(name : String, content : String)
      file = File.join(path, name)
      File.write(file, content)
      File.chmod(file, 0o755)
    end
  end

  module APKCompatibility
    def self.patch_mkimage(script : String) : String
      script.gsub("add --initdb --no-chown", "add --initdb")
    end
  end

  class Builder
    module Aports
      private def aports_dir : String
        File.join(@run_dir, "aports")
      end
      
      private def checkout_aports(env, log)
        cached = aports_cache_dir
        if File.exists?(File.join(cached, ".git"))
          update_aports_cache(cached, env, log) unless @config.iso.offline
        else
          raise "Offline aports checkout is missing: #{cached}" if
            @config.iso.offline
          clone_aports_cache(cached, env, log)
        end
      
        args = ["clone", "--shared", cached, aports_dir]
        AlpineISO::CommandRunner.run!("git", args, log, env)
        install_scripts
      end
      
      private def clone_aports_cache(path, env, log)
        Dir.mkdir_p(File.dirname(path))
        iso = @config.iso
        log.puts("$ git clone #{iso.aports_repository}")
        args = ["clone", "--depth", "1", "--branch", iso.aports_branch]
        args += [iso.aports_repository, path]
        AlpineISO::CommandRunner.run!("git", args, log, env)
      end
      
      private def update_aports_cache(path, env, log)
        branch = @config.iso.aports_branch
        fetch = ["-C", path, "fetch", "--depth", "1", "origin", branch]
        AlpineISO::CommandRunner.run!("git", fetch, log, env)
        reset = ["-C", path, "reset", "--hard", "FETCH_HEAD"]
        AlpineISO::CommandRunner.run!("git", reset, log, env)
      end
      
      private def source_date(env, log) : String
        args = ["log", "-1", "--format=%ct"]
        AlpineISO::CommandRunner.capture!(
          "git", args, env, aports_dir, log
        )
      end
    end
  
    module OfflinePackages
      private def prepare_offline_repository(env, log)
        files = cached_package_files
        if files.empty?
          message = "Offline APK cache is missing or empty. "
          message += "Run one successful online build first."
          raise message
        end
        write_package_index(files, env, log)
      end
      
      private def save_offline_packages(env, log)
        source = File.join(@run_dir, "work")
        paths = Dir.glob(File.join(source, "**", "*.apk"))
        Dir.mkdir_p(package_cache_dir)
        paths.each do |path|
          target = File.join(package_cache_dir, File.basename(path))
          File.copy(path, target)
        end
        cache_boot_packages(env, log) unless @config.iso.offline
        files = cached_package_files
        write_package_index(files, env, log) unless files.empty?
        log.puts("Cached #{files.size} APK packages for offline builds.")
      rescue error
        warning = "Warning: could not refresh offline APK cache: "
        log.puts(warning + (error.message || "unknown error"))
      end
      
      private def cached_package_files : Array(String)
        Dir.glob(File.join(package_cache_dir, "*.apk"))
      end
    end
    
    module OfflineBootPackages
      private def cache_boot_packages(env, log)
        packages = case @config.alpine.arch
        when "x86", "x86_64"
          %w(syslinux grub-efi)
        when "ppc64le"
          %w(grub-ieee1275)
        when "aarch64", "arm", "riscv64", "loongarch64"
          %w(grub-efi)
        else
          [] of String
        end
        return if packages.empty?
        root = File.join(
          @run_dir, "work", "apkroot-#{@config.alpine.arch}"
        )
        args = ["--root", root, "fetch", "--recursive"]
        args += ["--output", package_cache_dir]
        args.concat(packages)
        AlpineISO::CommandRunner.run!("apk", args, log, env)
      end
    end
    
    module OfflinePackageIndex
      private def write_package_index(files, env, log)
        index = File.join(package_cache_dir, "APKINDEX.tar.gz")
        args = [
          "index",
          "--description", "alpine.iso offline package cache",
          "--rewrite-arch", @config.alpine.arch,
          "--output", index,
        ]
        args.concat(files)
        AlpineISO::CommandRunner.run!("apk", args, log, env)
        AlpineISO::CommandRunner.run!("abuild-sign", [index], log, env)
      end
    end
    
    module Build
      private def build : Nil
        output = AlpineISO::Paths.expand(@config.iso.output_dir)
        Dir.mkdir_p(output)
        output_link = File.join(@run_dir, "output")
        File.symlink(output, output_link)
        env = build_environment(File.join(@run_dir, "home"))
        log_path = File.join(@run_dir, "build.log")
        puts "Build log: #{log_path}"
        File.open(log_path, "w") do |log|
          prepare_key(env, log)
          checkout_aports(env, log)
          prepare_offline_repository(env, log) if @config.iso.offline
          run_mkimage(env, output_link, log)
          save_offline_packages(env, log)
        end
        raise Exception.new("ISO was not created: #{iso_path}") unless
          File.file?(iso_path) && File.size(iso_path) > 0
        write_report("succeeded", iso_path)
        update_latest
      end
    end
  
    module Environment
      private def build_environment(home : String) : Hash(String, String)
        userdir = File.join(home, ".abuild")
        Dir.mkdir_p(userdir)
        File.chmod(home, 0o700) if Dir.exists?(home)
        File.chmod(userdir, 0o700)
        {
          "HOME" => home,
          "ABUILD_USERDIR" => userdir,
          "ABUILD_USERCONF" => File.join(userdir, "abuild.conf"),
        }
      end
      
      private def prepare_key(env, log)
        log.puts("$ abuild-keygen -a -n")
        AlpineISO::CommandRunner.run!("abuild-keygen", ["-a", "-n"], log, env)
        key = Dir.glob(File.join(env["ABUILD_USERDIR"], "*.rsa")).first?
        raise "abuild-keygen did not create a private key" unless key
        raise "abuild-keygen did not create a public key" unless File.file?("#{key}.pub")
        env["PACKAGER_PRIVKEY"] = key
      end
    end
  
    module InstallScripts
      private def install_scripts : Nil
        scripts = File.join(aports_dir, "scripts")
        names = %w(mkimg.alpineiso.sh genapkovl-alpineiso.sh)
        names.each do |name|
          source = File.join(@run_dir, name)
          target = File.join(scripts, name)
          File.copy(source, target)
          File.chmod(target, 0o755)
        end
        path = File.join(scripts, "mkimage.sh")
        patched = AlpineISO::APKCompatibility.patch_mkimage(File.read(path))
        File.write(path, patched)
      end
    end
  
    module Mkimage
      private def run_mkimage(env, output, log)
        iso = @config.iso
        args = ["scripts/mkimage.sh", "--tag", iso.tag]
        args += ["--outdir", output, "--workdir", File.join(@run_dir, "work")]
        args += ["--arch", @config.alpine.arch]
        if iso.offline
          args += ["--repository", "file://#{package_cache_dir}"]
        else
          repo = @config.alpine.mirror + "/" + @config.alpine.branch
          args += ["--repository", "#{repo}/main"]
          args += ["--repository", "#{repo}/community"]
        end
        args += ["--profile", "alpineiso"]
        args << "--checksum" if iso.checksum
        epoch = source_date(env, log)
        build_env = env.merge({"SOURCE_DATE_EPOCH" => epoch})
        log.puts("$ sh #{args.join(" ")}")
        AlpineISO::CommandRunner.run!(
          "sh", args, log, build_env, aports_dir
        )
      end
    end
  
    module Report
      private def write_report(status : String, message : String)
        return if @run_dir.empty?
        report = "status: #{status}\n"
        report += "run_dir: #{@run_dir}\n"
        report += "message: #{message.inspect}\n"
        report += "iso: #{iso_path}\n"
        File.write(File.join(@run_dir, "report.yml"), report)
      end
      
      private def update_latest
        latest = File.join(AlpineISO::Paths.expand(@config.state_dir), "latest")
        File.delete(latest) if File.exists?(latest)
        File.symlink(@run_dir, latest)
      end
    end
  
    include Build
    include CachePaths
    include OfflinePackages
    include OfflineBootPackages
    include OfflinePackageIndex
    include Environment
    include Aports
    include InstallScripts
    include Mkimage
    include Report
    
    def initialize(@config : AlpineISO::Config, @config_path : String)
      @run_dir = ""
    end
    
    def run : String
      AlpineISO::Doctor.check!(@config.iso.checksum)
      @run_dir = AlpineISO::Paths.unique_run_dir(
        AlpineISO::Paths.expand(@config.state_dir)
      )
      AlpineISO::Workspace.new(@config, @config_path, @run_dir).write
      build
      iso_path
    rescue error
      write_report("failed", error.message || "build failed") unless
        @run_dir.empty?
      raise error
    end
    
    private def iso_path : String
      File.join(
        AlpineISO::Paths.expand(@config.iso.output_dir),
        @config.iso.filename
      )
    end
  end
end
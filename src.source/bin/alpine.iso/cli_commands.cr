module AlpineISO
  private def self.init(path)
    raise ArgumentError.new(
      "#{path} already exists"
    ) if File.exists?(path)
    File.write(path, DEFAULT_CONFIG)
    puts "Created #{path}"
  end

  private def self.validate(path)
    Config.read(path).validate!
    puts "Configuration is valid: #{path}"
  end

  private def self.doctor
    Doctor.check!
    puts "Alpine ISO build prerequisites are installed."
  end

  private def self.prepare(config_path, directory)
    config = Config.read(config_path)
    config.validate!
    workspace = Workspace.new(config, config_path, directory)
    workspace.write
    puts "Build files prepared in #{workspace.path}"
  end

  private def self.build(path)
    config = Config.read(path)
    config.validate!
    iso = Builder.new(config, path).run
    puts "ISO created: #{iso}"
  end
end

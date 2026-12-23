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

module AlpineISO
  def self.run(args : Array(String)) : Nil
    command = args.shift?
    case command
    when "-h", "help", "--help", nil
      print_help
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

  private def self.argument(args, name)
    args.shift? || raise ArgumentError.new("expected #{name}")
  end
end

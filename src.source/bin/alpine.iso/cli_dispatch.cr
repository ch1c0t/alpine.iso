module AlpineISO
  private def self.dispatch_file(command : String?) : Nil
    if command
      return build(command) if command.ends_with?(".yml")
      return build(command) if command.ends_with?(".yaml")
    end
    raise ArgumentError.new("unknown command: #{command}")
  end
end

class AlpineConfig
  private def validate_packages : Nil
    invalid = packages.any? do |name|
      !name.matches?(/\A[A-Za-z0-9][A-Za-z0-9._+@=<>~-]*\z/)
    end
    raise ArgumentError.new("invalid package name") if invalid
  end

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

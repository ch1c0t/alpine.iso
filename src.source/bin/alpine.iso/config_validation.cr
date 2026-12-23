class Config
  def validate! : Nil
    alpine.validate!
    iso.validate!
    raise ArgumentError.new("state_dir is empty") if
      state_dir.strip.empty?
  end
end

class AlpineConfig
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
end

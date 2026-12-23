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

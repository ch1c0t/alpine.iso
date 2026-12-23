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

def validate! : Nil
  alpine.validate!
  iso.validate!
  raise ArgumentError.new("state_dir is empty") if
    state_dir.strip.empty?
end

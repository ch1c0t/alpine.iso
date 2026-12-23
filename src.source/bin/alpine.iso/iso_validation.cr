class ISOConfig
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

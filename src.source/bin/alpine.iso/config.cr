class Config
  include YAML::Serializable

  property alpine : AlpineConfig = AlpineConfig.new
  property iso : ISOConfig = ISOConfig.new
  property state_dir : String =
    "~/.local/state/alpine.iso/runs"

  def self.read(path : String) : Config
    from_yaml(File.read(path))
  end
end

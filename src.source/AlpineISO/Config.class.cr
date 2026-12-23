include YAML::Serializable
include Validate
include Packages

property alpine : AlpineISO::AlpineConfig =
  AlpineISO::AlpineConfig.new
property iso : AlpineISO::ISOConfig = AlpineISO::ISOConfig.new
property state_dir : String =
  "~/.local/state/alpine.iso/runs"

def self.read(path : String) : AlpineISO::Config
  from_yaml(File.read(path))
end

require "yaml"

class AlpineConfig
  include YAML::Serializable

  property arch : String = "x86_64"
  property branch : String = "v3.25"
  property mirror : String =
    "https://dl-cdn.alpinelinux.org/alpine"
  property packages : Array(String) = [] of String
  property services : Hash(String, Array(String)) =
    {} of String => Array(String)
  property modules : Array(String) = [] of String

  def initialize
    @arch = "x86_64"
    @branch = "v3.25"
    @mirror = "https://dl-cdn.alpinelinux.org/alpine"
    @packages = [] of String
    @services = {} of String => Array(String)
    @modules = [] of String
  end
end

include YAML::Serializable
include Validate
include ValidateServices

property arch : String = "x86_64"
property branch : String = "v3.25"
property mirror : String =
  "https://dl-cdn.alpinelinux.org/alpine"
property packages : Array(String) =
  ["font-terminus", "kbd"]
property services : Hash(String, Array(String)) =
  {"boot" => ["consolefont"]}
property modules : Array(String) = [] of String

def initialize
  @arch = "x86_64"
  @branch = "v3.25"
  @mirror = "https://dl-cdn.alpinelinux.org/alpine"
  @packages = ["font-terminus", "kbd"]
  @services = {"boot" => ["consolefont"]}
  @modules = [] of String
end

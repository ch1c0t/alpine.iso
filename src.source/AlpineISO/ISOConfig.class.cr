include YAML::Serializable
include Validate

property tag : String = "v3.25.1"
property output_dir : String = "~/Downloads/ISOs"
property filename : String = "alpine-custom.iso"
property profile : String = "virt"
property hostname : String = "alpine"
property aports_repository : String =
  "https://gitlab.alpinelinux.org/alpine/aports.git"
property aports_branch : String = "3.25-stable"
property checksum : Bool = true
property offline : Bool = false

def initialize
  @tag = "v3.25.1"
  @output_dir = "~/Downloads/ISOs"
  @filename = "alpine-custom.iso"
  @profile = "virt"
  @hostname = "alpine"
  @aports_repository =
    "https://gitlab.alpinelinux.org/alpine/aports.git"
  @aports_branch = "3.25-stable"
  @checksum = true
  @offline = false
end

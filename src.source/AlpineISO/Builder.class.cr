include Build
include Environment
include Aports
include InstallScripts
include Mkimage
include Report

def initialize(@config : Config, @config_path : String)
  @run_dir = ""
end

def run : String
  Doctor.check!(@config.iso.checksum)
  @run_dir = Paths.unique_run_dir(Paths.expand(@config.state_dir))
  Workspace.new(@config, @config_path, @run_dir).write
  build
  iso_path
rescue error
  write_report("failed", error.message || "build failed") unless
    @run_dir.empty?
  raise error
end

private def iso_path : String
  File.join(Paths.expand(@config.iso.output_dir), @config.iso.filename)
end

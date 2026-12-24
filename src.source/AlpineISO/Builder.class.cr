include Build
include CachePaths
include OfflinePackages
include OfflineBootPackages
include OfflinePackageIndex
include Environment
include Aports
include InstallScripts
include Mkimage
include Report

def initialize(@config : AlpineISO::Config, @config_path : String)
  @run_dir = ""
end

def run : String
  AlpineISO::Doctor.check!(@config.iso.checksum)
  @run_dir = AlpineISO::Paths.unique_run_dir(
    AlpineISO::Paths.expand(@config.state_dir)
  )
  AlpineISO::Workspace.new(@config, @config_path, @run_dir).write
  build
  iso_path
rescue error
  write_report("failed", error.message || "build failed") unless
    @run_dir.empty?
  raise error
end

private def iso_path : String
  File.join(
    AlpineISO::Paths.expand(@config.iso.output_dir),
    @config.iso.filename
  )
end

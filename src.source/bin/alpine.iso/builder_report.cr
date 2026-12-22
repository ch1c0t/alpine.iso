class Builder
  private def write_report(status : String, message : String)
    return if @run_dir.empty?
    report = "status: #{status}\n"
    report += "run_dir: #{@run_dir}\n"
    report += "message: #{message.inspect}\n"
    report += "iso: #{iso_path}\n"
    File.write(File.join(@run_dir, "report.yml"), report)
  end

  private def update_latest
    latest = File.join(Paths.expand(@config.state_dir), "latest")
    File.delete(latest) if File.exists?(latest)
    File.symlink(@run_dir, latest)
  end
end

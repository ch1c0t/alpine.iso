class Builder
  private def build : Nil
    output = Paths.expand(@config.iso.output_dir)
    Dir.mkdir_p(output)
    output_link = File.join(@run_dir, "output")
    File.symlink(output, output_link)
    env = build_environment(File.join(@run_dir, "home"))
    log_path = File.join(@run_dir, "build.log")
    puts "Build log: #{log_path}"
    File.open(log_path, "w") do |log|
      prepare_key(env, log)
      checkout_aports(env, log)
      run_mkimage(env, output_link, log)
    end
    raise Exception.new("ISO was not created: #{iso_path}") unless
      File.file?(iso_path) && File.size(iso_path) > 0
    write_report("succeeded", iso_path)
    update_latest
  end
end

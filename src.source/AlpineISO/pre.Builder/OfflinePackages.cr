private def prepare_offline_repository(env, log)
  files = cached_package_files
  if files.empty?
    message = "Offline APK cache is missing or empty. "
    message += "Run one successful online build first."
    raise message
  end
  write_package_index(files, env, log)
end

private def save_offline_packages(env, log)
  source = File.join(@run_dir, "work")
  paths = Dir.glob(File.join(source, "**", "*.apk"))
  Dir.mkdir_p(package_cache_dir)
  paths.each do |path|
    target = File.join(package_cache_dir, File.basename(path))
    File.copy(path, target)
  end
  files = cached_package_files
  write_package_index(files, env, log) unless files.empty?
  log.puts("Cached #{files.size} APK packages for offline builds.")
rescue error
  log.puts("Warning: could not refresh offline APK cache: #{error.message}")
end

private def cached_package_files : Array(String)
  Dir.glob(File.join(package_cache_dir, "*.apk"))
end

private def write_package_index(files, env, log)
  index = File.join(package_cache_dir, "APKINDEX.tar.gz")
  args = [
    "index",
    "--description", "alpine.iso offline package cache",
    "--rewrite-arch", @config.alpine.arch,
    "--output", index,
  ]
  args.concat(files)
  AlpineISO::CommandRunner.run!("apk", args, log, env)
  AlpineISO::CommandRunner.run!("abuild-sign", [index], log, env)
end

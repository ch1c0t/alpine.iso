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
  cache_boot_packages(env, log) unless @config.iso.offline
  files = cached_package_files
  write_package_index(files, env, log) unless files.empty?
  log.puts("Cached #{files.size} APK packages for offline builds.")
rescue error
  warning = "Warning: could not refresh offline APK cache: "
  log.puts(warning + (error.message || "unknown error"))
end

private def cached_package_files : Array(String)
  Dir.glob(File.join(package_cache_dir, "*.apk"))
end

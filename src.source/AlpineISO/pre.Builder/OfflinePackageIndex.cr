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

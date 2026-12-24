private def aports_dir : String
  File.join(@run_dir, "aports")
end

private def checkout_aports(env, log)
  cached = aports_cache_dir
  if File.exists?(File.join(cached, ".git"))
    update_aports_cache(cached, env, log) unless @config.iso.offline
  else
    raise "Offline aports checkout is missing: #{cached}" if
      @config.iso.offline
    clone_aports_cache(cached, env, log)
  end

  args = ["clone", "--shared", cached, aports_dir]
  AlpineISO::CommandRunner.run!("git", args, log, env)
  install_scripts
end

private def clone_aports_cache(path, env, log)
  Dir.mkdir_p(File.dirname(path))
  iso = @config.iso
  log.puts("$ git clone #{iso.aports_repository}")
  args = ["clone", "--depth", "1", "--branch", iso.aports_branch]
  args += [iso.aports_repository, path]
  AlpineISO::CommandRunner.run!("git", args, log, env)
end

private def update_aports_cache(path, env, log)
  branch = @config.iso.aports_branch
  fetch = ["-C", path, "fetch", "--depth", "1", "origin", branch]
  AlpineISO::CommandRunner.run!("git", fetch, log, env)
  reset = ["-C", path, "reset", "--hard", "FETCH_HEAD"]
  AlpineISO::CommandRunner.run!("git", reset, log, env)
end

private def source_date(env, log) : String
  args = ["log", "-1", "--format=%ct"]
  AlpineISO::CommandRunner.capture!(
    "git", args, env, aports_dir, log
  )
end

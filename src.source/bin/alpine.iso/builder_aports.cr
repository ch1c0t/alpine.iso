class Builder
  private def aports_dir : String
    File.join(@run_dir, "aports")
  end

  private def checkout_aports(env, log)
    iso = @config.iso
    log.puts("$ git clone #{iso.aports_repository}")
    args = ["clone", "--depth", "1", "--branch", iso.aports_branch]
    args += [iso.aports_repository, aports_dir]
    CommandRunner.run!("git", args, log, env)
    install_scripts
  end

  private def source_date(env, log) : String
    args = ["log", "-1", "--format=%ct"]
    CommandRunner.capture!("git", args, env, aports_dir, log)
  end
end

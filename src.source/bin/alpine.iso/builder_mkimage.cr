class Builder
  private def run_mkimage(env, output, log)
    iso = @config.iso
    args = ["scripts/mkimage.sh", "--tag", iso.tag]
    args += ["--outdir", output, "--workdir", File.join(@run_dir, "work")]
    args += ["--arch", @config.alpine.arch]
    repo = @config.alpine.mirror + "/" + @config.alpine.branch
    args += ["--repository", "#{repo}/main"]
    args += ["--repository", "#{repo}/community"]
    args += ["--profile", "alpineiso"]
    args << "--checksum" if iso.checksum
    epoch = source_date(env, log)
    build_env = env.merge({"SOURCE_DATE_EPOCH" => epoch})
    log.puts("$ sh #{args.join(" ")}")
    CommandRunner.run!("sh", args, log, build_env, aports_dir)
  end
end

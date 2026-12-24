private def cache_boot_packages(env, log)
  packages = case @config.alpine.arch
  when "x86", "x86_64"
    %w(syslinux grub-efi)
  when "ppc64le"
    %w(grub-ieee1275)
  when "aarch64", "arm", "riscv64", "loongarch64"
    %w(grub-efi)
  else
    [] of String
  end
  return if packages.empty?
  root = File.join(@run_dir, "work", "apkroot-#{@config.alpine.arch}")
  args = ["--root", root, "fetch", "--recursive"]
  args += ["--output", package_cache_dir]
  args.concat(packages)
  AlpineISO::CommandRunner.run!("apk", args, log, env)
end

private def build_environment(home : String) : Hash(String, String)
  userdir = File.join(home, ".abuild")
  Dir.mkdir_p(userdir)
  File.chmod(home, 0o700) if Dir.exists?(home)
  File.chmod(userdir, 0o700)
  {
    "HOME" => home,
    "ABUILD_USERDIR" => userdir,
    "ABUILD_USERCONF" => File.join(userdir, "abuild.conf"),
  }
end

private def prepare_key(env, log)
  log.puts("$ abuild-keygen -a -n")
  AlpineISO::CommandRunner.run!("abuild-keygen", ["-a", "-n"], log, env)
  key = Dir.glob(File.join(env["ABUILD_USERDIR"], "*.rsa")).first?
  raise "abuild-keygen did not create a private key" unless key
  raise "abuild-keygen did not create a public key" unless File.file?("#{key}.pub")
  env["PACKAGER_PRIVKEY"] = key
end

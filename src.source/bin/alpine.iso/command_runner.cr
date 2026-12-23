module CommandRunner
  def self.run!(
    name : String, args : Array(String), log : IO,
    env : Hash(String, String)? = nil, chdir : String? = nil
  ) : Nil
    status = Process.run(name, args, env: env, chdir: chdir,
      output: log, error: log)
    return if status.success?
    raise Exception.new("#{name} exited with #{status.exit_code}")
  end

  def self.capture!(name, args, env, chdir, log) : String
    output = IO::Memory.new
    status = Process.run(name, args, env: env, chdir: chdir,
      output: output, error: log)
    raise Exception.new("#{name} failed") unless status.success?
    output.to_s.strip
  end
end

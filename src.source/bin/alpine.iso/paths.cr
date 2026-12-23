module Paths
  def self.expand(path : String) : String
    home = ENV["HOME"]? || "."
    File.expand_path(path.sub(/^~/, home))
  end

  def self.unique_run_dir(base : String) : String
    Dir.mkdir_p(base)
    name = "#{Time.utc.to_unix_ms}-#{Process.pid}"
    path = File.join(base, name)
    suffix = 0
    while File.exists?(path)
      suffix += 1
      path = File.join(base, "#{name}-#{suffix}")
    end
    Dir.mkdir_p(path)
    File.chmod(path, 0o700)
    path
  end
end

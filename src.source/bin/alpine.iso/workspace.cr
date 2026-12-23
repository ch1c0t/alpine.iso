class Workspace
  getter path : String

  def initialize(
    @config : Config,
    @config_path : String,
    directory : String
  )
    @path = Paths.expand(directory)
  end

  def write : Nil
    Dir.mkdir_p(path)
    File.copy(@config_path, File.join(path, "config.yml"))
    profile = Profile.new(@config).script
    overlay = Overlay.new(@config).script
    write_script("mkimg.alpineiso.sh", profile)
    write_script("genapkovl-alpineiso.sh", overlay)
  end

  private def write_script(name : String, content : String)
    file = File.join(path, name)
    File.write(file, content)
    File.chmod(file, 0o755)
  end
end

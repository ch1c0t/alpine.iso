class Profile
  def initialize(@config : Config)
  end

  def script : String
    iso = @config.iso
    String.build do |io|
      io << "profile_alpineiso() {\n"
      io << "  profile_#{iso.profile}\n"
      io << "  title=\"Custom Alpine\"\n"
      io << "  desc=\"Built with alpine.iso\"\n"
      io << "  image_name=\"alpine-custom\"\n"
      io << "  output_filename=\"#{iso.filename}\"\n"
      io << "  apks=\"$apks"
      @config.packages.each { |name| io << " #{name}" }
      io << "\"\n"
      io << "  apkovl=\"genapkovl-alpineiso.sh\"\n"
      io << "  hostname=\"#{iso.hostname}\"\n"
      io << "}\n"
    end
  end
end

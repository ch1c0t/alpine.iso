class Builder
  private def install_scripts : Nil
    scripts = File.join(aports_dir, "scripts")
    names = %w(mkimg.alpineiso.sh genapkovl-alpineiso.sh)
    names.each do |name|
      source = File.join(@run_dir, name)
      File.copy(source, File.join(scripts, name))
    end
  end
end

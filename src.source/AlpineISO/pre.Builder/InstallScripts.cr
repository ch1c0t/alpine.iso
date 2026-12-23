private def install_scripts : Nil
  scripts = File.join(aports_dir, "scripts")
  names = %w(mkimg.alpineiso.sh genapkovl-alpineiso.sh)
  names.each do |name|
    source = File.join(@run_dir, name)
    target = File.join(scripts, name)
    File.copy(source, target)
    File.chmod(target, 0o755)
  end
  path = File.join(scripts, "mkimage.sh")
  patched = AlpineISO::APKCompatibility.patch_mkimage(File.read(path))
  File.write(path, patched)
end

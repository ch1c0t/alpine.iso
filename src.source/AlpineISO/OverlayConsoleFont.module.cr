def consolefont(io : IO) : Nil
  return unless @config.consolefont?
  io << "mkdir -p \"$tmp/etc/conf.d\"\n"
  io << "makefile root:root 0644 \"$tmp/etc/conf.d/consolefont\" "
  io << "<<'EOF'\n"
  io << "consolefont=\"ter-124n.psf.gz\"\nEOF\n"
end

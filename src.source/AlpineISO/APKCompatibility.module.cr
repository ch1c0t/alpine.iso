module APKCompatibility
  def self.patch_mkimage(script : String) : String
    script.gsub("add --initdb --no-chown", "add --initdb")
  end
end

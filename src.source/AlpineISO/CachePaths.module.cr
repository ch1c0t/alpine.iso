private def cache_root : String
  File.join(
    AlpineISO::Paths.expand(@config.state_dir),
    "cache"
  )
end

private def branch_key(value : String) : String
  value.gsub(/[^A-Za-z0-9._-]/, "-")
end

private def aports_cache_dir : String
  File.join(
    cache_root,
    "aports",
    branch_key(@config.iso.aports_branch)
  )
end

private def package_cache_dir : String
  File.join(
    cache_root,
    "packages",
    branch_key(@config.alpine.branch),
    @config.alpine.arch
  )
end

require "spec"
require "../src/alpine_iso"

describe AlpineISO::ISOConfig do
  it "defaults to online builds" do
    config = AlpineISO::Config.from_yaml("alpine: {}")
    config.iso.offline.should be_false
  end

  it "accepts offline builds in YAML" do
    config = AlpineISO::Config.from_yaml(
      "alpine: {}\niso:\n  offline: true"
    )
    config.iso.offline.should be_true
  end
end

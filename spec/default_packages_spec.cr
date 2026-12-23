require "spec"
require "../src/alpine_iso"

describe AlpineISO::Config do
  it "includes console font packages when no package list is configured" do
    config = AlpineISO::Config.from_yaml("alpine: {}")
    config.packages.should contain("font-terminus")
    config.packages.should contain("kbd")
  end
end

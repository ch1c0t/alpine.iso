require "spec"
require "../src/alpine_iso"

describe AlpineISO::Config do
  it "includes console font packages by default" do
    config = AlpineISO::Config.new
    config.packages.should contain("font-terminus")
    config.packages.should contain("kbd")
  end
end

require "spec"
require "../src/alpine_iso"

describe AlpineISO::Overlay do
  it "configures the 24px Terminus font at boot" do
    config = AlpineISO::Config.from_yaml("alpine: {}")
    config.validate!
    script = AlpineISO::Overlay.new(config).script
    script.should contain("ter-124n.psf.gz")
    script.should contain("rc_add consolefont boot")
    script.should contain("etc/conf.d/consolefont")
  end

  it "omits consolefont when the service is disabled" do
    yaml = "alpine:\n  services:\n    default:\n"
    yaml += "      - qemu-guest-agent\n"
    config = AlpineISO::Config.from_yaml(yaml)
    script = AlpineISO::Overlay.new(config).script
    script.should_not contain("etc/conf.d/consolefont")
  end

  it "requires font packages when consolefont is enabled" do
    yaml = "alpine:\n  packages: []\n  services:\n"
    yaml += "    boot:\n      - consolefont\n"
    config = AlpineISO::Config.from_yaml(yaml)
    expect_raises(ArgumentError) { config.validate! }
  end
end

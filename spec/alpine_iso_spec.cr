require "spec"

describe "alpine.iso CLI" do
  it "prints its help message" do
    output = IO::Memory.new
    status = Process.run(
      "./bin/alpine.iso", ["--help"], output: output, error: output
    )
    status.success?.should be_true
    output.to_s.should contain("alpine.iso builds custom")
  end

  it "validates the sample ISO configuration" do
    output = IO::Memory.new
    args = ["validate", "examples/alpine-virt-qga.yml"]
    status = Process.run("./bin/alpine.iso", args,
      output: output, error: output)
    status.success?.should be_true
    output.to_s.should contain("Configuration is valid")
  end
end

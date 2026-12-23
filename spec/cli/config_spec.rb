require_relative 'helper'
require 'tmpdir'

describe 'configuration commands' do
  it 'writes a starter configuration' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'image.yml')
      stdout, = cli 'init', path
      expect(stdout.join).to include "Created #{path}"
      expect(File.read(path)).to include 'qemu-guest-agent'
      expect(File.read(path)).to include 'font-terminus'
      expect(File.read(path)).to include 'kbd'
      expect(File.read(path)).to include 'consolefont'
    end
  end

  it 'validates the example configuration' do
    stdout, = cli 'validate', 'examples/alpine-virt-qga.yml'
    expect(stdout.join).to include 'Configuration is valid'
  end
end

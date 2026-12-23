require_relative 'helper'
require 'tmpdir'

describe 'prepare command' do
  it 'writes shell scripts for mkimage.sh' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'prepared')
      cli 'prepare', 'examples/alpine-virt-qga.yml', path
      profile = File.join(path, 'mkimg.alpineiso.sh')
      overlay = File.join(path, 'genapkovl-alpineiso.sh')
      expect(File).to exist(profile)
      expect(File).to exist(overlay)
      expect(File.read(profile)).to include 'profile_virt'
      expect(File.read(overlay)).to include 'qemu-guest-agent'
      expect(system('sh', '-n', profile)).to be true
      expect(system('sh', '-n', overlay)).to be true
    end
  end
end

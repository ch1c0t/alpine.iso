require_relative 'helper'
require 'tmpdir'

describe 'configuration validation' do
  it 'rejects unsafe package names' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'invalid.yml')
      File.write(path, "alpine:\n  packages: ['bad;command']\n")
      _stdout, stderr, status = run_cli('validate', path)
      expect(status.success?).to be false
      expect(stderr).to include 'invalid package name'
    end
  end

  it 'rejects unsupported profiles' do
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'invalid.yml')
      File.write(path, "iso:\n  profile: unknown\n")
      _out, stderr, status = run_cli('validate', path)
      expect(status.success?).to be false
      expect(stderr).to include 'invalid ISO profile'
    end
  end
end

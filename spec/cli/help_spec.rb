require_relative 'helper'

describe 'cli' do
  it 'prints a help message' do
    stdout, = cli '--help'
    expect(stdout.first).to start_with 'alpine.iso builds custom'
  end

  it 'prints the version' do
    stdout, = cli '--version'
    expect(stdout.first).to eq "0.0.0\n"
  end
end

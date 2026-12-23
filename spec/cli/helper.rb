require 'open3'

def run_cli(*arguments)
  Open3.capture3('./bin/alpine.iso', *arguments)
end

def cli(*arguments)
  stdout, stderr, status = run_cli(*arguments)
  unless status.success?
    fail "alpine.iso failed: #{stderr}#{stdout}"
  end
  [stdout.lines, stderr.lines]
end

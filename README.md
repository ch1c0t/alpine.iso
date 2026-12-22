# alpine.iso

A native Alpine Linux ISO builder. It generates a custom aports profile
and apkovl overlay, then runs Alpine's own `scripts/mkimage.sh` on the
Alpine host. Docker and other container runtimes are not used.

## Prerequisites

Run on Alpine Linux and install the host build tools:

~~~sh
doas apk add --no-cache alpine-sdk alpine-conf git grub-efi mtools \
  squashfs-tools xorriso
~~~

The packages include the tools used by the ISO profiles: `abuild`,
`fakeroot`, `update-kernel`, `mksquashfs`, `xorrisofs`, and the
APK signing utilities.

## Build the program

~~~sh
bundle install
shards install
bundle exec rake
bundle exec rspec
~~~

## Build a custom ISO

~~~sh
alpine.iso init qga.yml
alpine.iso doctor
alpine.iso validate qga.yml
alpine.iso build qga.yml
~~~

A complete Alpine 3.25 Virt/QEMU Guest Agent configuration is available
at [examples/alpine-virt-qga.yml](examples/alpine-virt-qga.yml).

## Commands

- `init [CONFIG.yml]` creates a starter configuration.
- `validate CONFIG.yml` validates YAML without requiring Alpine.
- `doctor` checks that the command runs on Alpine and that its
  required build tools are installed.
- `prepare CONFIG.yml DIRECTORY` writes the generated profile and
  overlay scripts without starting a build.
- `build CONFIG.yml` builds the configured ISO.
- Passing a config path directly is equivalent to `build`.

## Build behavior

Each run gets a unique directory under
`~/.local/state/alpine.iso/runs`. It stores the input configuration,
generated scripts, aports checkout, work cache, build log, and report.
The `latest` symlink points to the most recent run.

The signing key is generated under that run's private `HOME`. It is
not installed into `/etc/apk/keys` or written to the user's existing
`~/.abuild` directory. The generated public key is added to the ISO by
`mkimage.sh` so its boot repository can be verified.

The ISO and optional SHA256/SHA512 checksum files are written to
`iso.output_dir`. Network access is required to clone aports and
download Alpine packages.

The `profile` setting selects an upstream base profile
(`virt`, `standard`, or `extended`). Additional packages, OpenRC
services, and kernel modules are configured in the YAML file.

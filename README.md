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

Install Crystal 1.22.3 or newer, Ruby, Bundler, and Shards to build
the CLI from source.

## Build and install as an APK

On Alpine 3.25, install the package build dependencies and build:

~~~sh
apk add --no-cache alpine-sdk crystal binutils gc-static \
  pcre2-static yaml-static
cd packaging
abuild -r
~~~

The APK installs `/usr/bin/alpine.iso`. Crystal and static
libraries are build dependencies; the package declares the Alpine
image-building tools required at runtime.

The APK workflow tests installation in Alpine 3.25. Tagged releases
publish the APK and its signing public key as release assets.
See [docs/APK_RELEASE.md](docs/APK_RELEASE.md) for tagging and
publishing the signed release.


## Build the program

~~~sh
bundle install
shards install
bundle exec rake
~~~

The executable is created at `bin/alpine.iso`.

## Build a custom ISO

~~~sh
./bin/alpine.iso init qga.yml
./bin/alpine.iso doctor
./bin/alpine.iso validate qga.yml
./bin/alpine.iso build qga.yml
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
`iso.output_dir`. The first build needs network access to clone aports
and download Alpine packages. Successful builds retain the aports
checkout and downloaded APK files under `state_dir/cache`.

To build offline after a successful online build, set:

```yaml
iso:
  offline: true
```

Offline mode uses only the cached aports checkout and local APK
repository. It does not fall back to remote mirrors. If either cache
is missing, the build fails. An online build refreshes the caches for
later offline builds.

The `profile` setting selects an upstream base profile
(`virt`, `standard`, or `extended`). When `alpine.packages` is
omitted, the default package list includes `font-terminus` and `kbd`.
An explicit package list replaces those defaults. The default
configuration also sets the console to 24px Terminus with OpenRC's
`consolefont` service in the `boot` runlevel. The overlay writes
`/etc/conf.d/consolefont` with `consolefont="ter-124n.psf.gz"`.
An explicit service list can disable or move the service; enabling it
requires both console font packages. Other packages, services, and
kernel modules are configured in YAML.

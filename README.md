![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/age-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/age-debian)

<img src="age-logo.png" alt="age" width="260" align="right">

# age for Debian and Ubuntu

> Fork of [dariogriffo/age-debian](https://github.com/dariogriffo/age-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts that produce **unofficial** Debian and
Ubuntu packages (`.deb`) of the latest [age](https://github.com/FiloSottile/age)
release, hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz).

age is a simple, modern and secure file encryption tool: small explicit
keys, post-quantum security, no config options and UNIX-style
composability. Encrypt to age keys, SSH keys or a passphrase.

```sh
age-keygen -o key.txt                     # post-quantum key pair (age1pq1...)
age -r age1pq1... -o secret.age secret.txt
age -R ~/.ssh/id_ed25519.pub -a < notes > notes.age
age -d -i key.txt secret.age > secret.txt
age-inspect secret.age                    # recipient types and sizes, no key needed
```

Supported suites: Debian **bookworm, trixie, forky, sid** and Ubuntu **jammy,
noble, questing, resolute, stonking**. Architectures: **amd64, arm64 and
armhf** (upstream's amd64, arm64 and arm builds). Upstream publishes no
i386 or other Linux builds, so none are built here.

## How it is built

- **Upstream's release binaries, repackaged unmodified.** One `.deb` per
  architecture for every suite, versioned `<version>-<build>~griffo`, from
  upstream's `age-v<version>-linux-<arch>.tar.gz`. They are static Go
  binaries and are shipped byte-for-byte (not stripped), so they still
  match the `.proof` files upstream publishes next to each tarball.
- **What's inside**: `age`, `age-keygen`, `age-inspect`, upstream's
  plugins `age-plugin-pq`, `age-plugin-tag`, `age-plugin-tagpq` and
  `age-plugin-batchpass`, and the man pages for age, age-keygen,
  age-inspect and age-plugin-batchpass (from `doc/` at the release tag).
  Upstream has no shell completions.
- **No dependencies.** Third-party plugins (`age-plugin-yubikey`,
  `age-plugin-tpm`...) are found on `$PATH` when installed.
- **Same name as the archive package**: every suite ships an `age`
  (1.0.0 on jammy up to 1.3.1 on stonking). Ours has a higher version, so
  `apt install age` upgrades it in place; no conflicts. Debian forky and
  sid already carry 1.4.0-1, which sorts above `1.4.0-1~griffo`: there apt
  keeps Debian's build of the same release until upstream's next one.
- **Tested before release**: each package is installed on jammy, bookworm,
  resolute and sid (arm64 and armhf under QEMU; over the archive's older
  age), then generates post-quantum and classic keys and round-trips files
  through them, a passphrase (batchpass) and ASCII armor.

### Upgrading from an older age

age 1.4.0 makes `age-keygen` generate post-quantum keys by default and
warns whenever a legacy X25519 key is used; upstream advises generating
new keys and re-encrypting files that were encrypted to legacy ones
([details](https://age-encryption.org/pq-warning)). Hardware plugins must
be updated to decrypt files encrypted to `age1tag1`/`age1tagpq1`
recipients by 1.4.0.

## Install / Update

### The Debian way (apt)

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install age
```

### Manual installation

1. Download the `.deb` for your architecture from the
   [Releases](https://github.com/gaofengnan/age-debian/releases) page.
2. Install it:

```sh
sudo apt install ./age_*.deb
```

## Building locally

Requires Docker and `dpkg-dev`:

```sh
./build_debian.sh 1.4.0 1 all   # -> age_1.4.0-1~griffo_{amd64,arm64,armhf}.deb
./build_src.sh    1.4.0 1       # -> *.dsc / *.orig.tar.gz / *.debian.tar.xz
```

## How releases work

A scheduled workflow (`check-upstream.yml`) compares the latest age release
with the latest release published here and, once upstream's three Linux
tarballs are attached, dispatches `release.yml`. That validates the upstream
licence (BSD-3-Clause), builds the three packages and the source package,
smoke-tests them and publishes a GitHub Release tagged `<version>+<build>`.

## Disclaimer

- This is an unofficial community packaging project, not affiliated with
  the age project. For age itself, see
  [FiloSottile/age](https://github.com/FiloSottile/age).
- This repo is not for age bug reports, only for the Debian packaging.
- Inspired by the packaging approach of
  [neovim-debian](https://github.com/dariogriffo/neovim-debian).

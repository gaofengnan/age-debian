#!/bin/bash
# Build the age binary packages (.deb), one per architecture for every suite,
# from upstream's release tarballs.
#
# Upstream's Linux builds are static Go binaries (CGO_ENABLED=0, no libc
# dependency), so one package per architecture installs and runs on every
# suite. Each tarball nests everything in age/: age, age-keygen, age-inspect
# and the age-plugin-{batchpass,pq,tag,tagpq} plugins. The binaries are
# shipped byte-for-byte as released (not stripped), so they still match
# upstream's .proof files. The man pages are not in the tarball: they come
# from doc/*.1 at the release tag.
#
# Produces: age_<ver>-<build>~griffo_<arch>.deb
#
# Usage: ./build_debian.sh <age_version> <build_version> [amd64|arm64|armhf|all]
set -euo pipefail

age_VERSION="${1:-}"
BUILD_VERSION="${2:-}"
ARCH="${3:-all}"

BINARIES="age age-keygen age-inspect age-plugin-batchpass age-plugin-pq age-plugin-tag age-plugin-tagpq"
MANPAGES="age age-keygen age-inspect age-plugin-batchpass"

if [ -z "$age_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <age_version> <build_version> [architecture]" >&2
    echo "Example: $0 1.4.0 1 all" >&2
    echo "Supported architectures: amd64, arm64, armhf, all" >&2
    exit 1
fi

# Debian architecture -> upstream asset arch (age-v<ver>-linux-<x>.tar.gz)
get_upstream_arch() {
    case "$1" in
        amd64) echo "amd64" ;;
        arm64) echo "arm64" ;;
        armhf) echo "arm" ;;   # GOARM=6, runs on every armhf (ARMv7) system
        *) echo "" ;;
    esac
}

build_architecture() {
    local build_arch=$1 up dir
    up=$(get_upstream_arch "$build_arch")
    if [ -z "$up" ]; then
        echo "❌ Unsupported architecture: $build_arch (age-debian ships amd64, arm64, armhf)" >&2
        return 1
    fi
    dir="age-linux-${build_arch}"

    echo "Building for architecture: $build_arch"
    rm -rf "$dir" && mkdir -p "$dir/man"
    if ! wget -q "https://github.com/FiloSottile/age/releases/download/v${age_VERSION}/age-v${age_VERSION}-linux-${up}.tar.gz" -O "$dir.tar.gz"; then
        echo "❌ Failed to download age-v${age_VERSION}-linux-${up}.tar.gz" >&2
        return 1
    fi
    tar -xzf "$dir.tar.gz" -C "$dir" --strip-components=1
    rm -f "$dir.tar.gz"
    for f in $BINARIES; do
        if [ ! -f "$dir/$f" ]; then
            echo "❌ Unexpected tarball layout: age/$f not found in age-v${age_VERSION}-linux-${up}.tar.gz" >&2
            return 1
        fi
    done
    for m in $MANPAGES; do
        if ! wget -q "https://raw.githubusercontent.com/FiloSottile/age/v${age_VERSION}/doc/${m}.1" -O "$dir/man/${m}.1"; then
            echo "❌ Failed to download doc/${m}.1 at v${age_VERSION}" >&2
            return 1
        fi
    done

    # One package for every suite; ~griffo keeps it below a distro's own build.
    FULL_VERSION="${age_VERSION}-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    docker build . -t "age-$build_arch" \
        --build-arg age_VERSION="$age_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg AGE_RELEASE="$dir"

    id="$(docker create "age-$build_arch")"
    docker cp "$id:/age_$FULL_VERSION.deb" - > "./age_$FULL_VERSION.deb"
    docker rm "$id" > /dev/null
    # docker cp streams a tar; unpacking it leaves the real .deb in place (trap 5)
    tar -xf "./age_$FULL_VERSION.deb"

    rm -rf "$dir"
    echo "✅ Successfully built for $build_arch"
}

if [ "$ARCH" = "all" ]; then
    # Upstream publishes amd64, arm64 and arm (32-bit) Linux builds.
    for build_arch in amd64 arm64 armhf; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="
        build_architecture "$build_arch"
        echo ""
    done
    echo "🎉 All architectures built successfully!"
    ls -la age_*.deb
else
    build_architecture "$ARCH"
fi

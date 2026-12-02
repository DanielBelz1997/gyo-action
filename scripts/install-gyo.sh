#!/bin/sh
set -eu

destination=${1:?usage: install-gyo.sh <destination folder>}
release=${GYO_RELEASE:-}
download_url=${GYO_DOWNLOAD_URL:-https://github.com/DanielBelz1997/gyo-action/releases/download}

fail() {
	echo "install-gyo: $1" >&2
	exit 1
}

if [ -z "$release" ]; then
	fail "this version of the Action pins no gyo release; pin a commit of DanielBelz1997/gyo-action that has a release pinned"
fi
if ! echo "$release" | grep -Eqx 'v[0-9]+\.[0-9]+\.[0-9]+'; then
	fail "pinned release '$release' is not a vX.Y.Z tag"
fi

if [ "${RUNNER_OS:-}" != "Linux" ]; then
	fail "gyo release binaries are built for Linux runners only, not '${RUNNER_OS:-unknown}'"
fi
case "${RUNNER_ARCH:-}" in
X64)
	arch=amd64
	expected=${GYO_SHA256_LINUX_AMD64:-}
	;;
ARM64)
	arch=arm64
	expected=${GYO_SHA256_LINUX_ARM64:-}
	;;
*) fail "no gyo release binary for runner architecture '${RUNNER_ARCH:-unknown}'" ;;
esac
case "$expected" in
*[!0-9a-f]* | "") fail "pinned SHA-256 for linux/$arch is not 64 lowercase hex characters" ;;
esac
if [ ${#expected} -ne 64 ]; then
	fail "pinned SHA-256 for linux/$arch is not 64 lowercase hex characters"
fi

download=$(mktemp)
trap 'rm -f "$download"' EXIT
if ! curl --fail --silent --show-error --location --retry 3 --output "$download" "$download_url/$release/gyo-linux-$arch"; then
	fail "could not download gyo $release for linux/$arch"
fi
actual=$(sha256sum "$download" | cut -d ' ' -f 1)
if [ "$actual" != "$expected" ]; then
	fail "SHA-256 mismatch for gyo $release linux/$arch: got $actual, pinned $expected"
fi

mkdir -p "$destination"
install -m 0755 "$download" "$destination/gyo"
echo "install-gyo: gyo $release linux/$arch verified ($actual)"

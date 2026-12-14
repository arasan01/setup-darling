#!/usr/bin/env bash
set -euo pipefail
source /etc/os-release
if [[ $ID != ubuntu || $VERSION_ID != 24.04 || $(uname -m) != x86_64 ]]; then
  echo 'Expected an Ubuntu 24.04 x86_64 runner' >&2
  exit 1
fi
if [[ -e /opt/darling ]]; then
  echo 'Refusing to replace an existing /opt/darling installation' >&2
  exit 1
fi
work="$RUNNER_TEMP/setup-darling-archives"
mkdir -p "$work"
cd "$work"
base=https://objectstorage.eu-frankfurt-1.oraclecloud.com/n/frkl6trjljgg/b/darlinghq/o/nightly/20261214/darling-20261214-f201526a82
if [[ ${ARCHIVES_RESTORED:-false} != true ]]; then
  curl -fsSL --retry 3 "$base-host-x86_64.tar.xz" -o host.tar.xz
  curl -fsSL --retry 3 "$base-macho.tar.xz" -o macho.tar.xz
fi
sha256sum -c <<'SUMS'
7083f78c6e88b88b77bf6509cf796d702d427e419b0dbc580532ea45c9db6e01  host.tar.xz
5bbe739e580e0bb8f679a36d0d639d82e6e1564b7be4962879f21c792fec80e5  macho.tar.xz
SUMS
sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends libfuse2t64 xdg-user-dirs
sudo tar -xJpf macho.tar.xz -C /
sudo tar -xJpf host.tar.xz -C /
echo /opt/darling/bin >> "$GITHUB_PATH"

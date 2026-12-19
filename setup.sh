#!/bin/bash
# Installs the tools that build images, each at a pinned version.
set -euo pipefail

# The packages as Ubuntu had them at this moment.
snapshot=20261215T000000Z

# What Ubuntu doesn't have, from the projects themselves.
tofu=1.13.12
tofu_sha256=febcebe26ebe2929634b30af516666aa37ca41a96d327c05282180e3f135eaa7
kubectl=1.38.0
kubectl_sha256=1926169e7cc6b4db41157ea544fb523ef2bf610602d2685839e5628fea9c6cdd
helm=4.3.3
helm_sha256=6cdf79e68da335e67f615c89c9ff090ff4733dbfef5ee8fd5f93ffbdd7460656
yq=4.55.1
yq_sha256=6e92be74575f4a03255b0aff9f7fcba37071a26c955387d4f62ca21ed4e190e9

packages=(
  ansible-core python3 git openssh-client
  qemu-utils libguestfs-tools cloud-image-utils # VM images
  buildah podman skopeo                         # container images
  curl jq rsync unzip make
)

export DEBIAN_FRONTEND=noninteractive
systemctl stop apt-daily.timer apt-daily-upgrade.timer apt-daily.service apt-daily-upgrade.service
apt-get update --snapshot "$snapshot"
apt-get install --snapshot "$snapshot" -y "${packages[@]}"

# fetch <address> <sha256> <file>
fetch() {
  curl -fsSL --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum --check --quiet
}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
fetch "https://github.com/opentofu/opentofu/releases/download/v$tofu/tofu_${tofu}_linux_amd64.tar.gz" "$tofu_sha256" tofu.tar.gz
fetch "https://dl.k8s.io/release/v$kubectl/bin/linux/amd64/kubectl" "$kubectl_sha256" kubectl
fetch "https://get.helm.sh/helm-v$helm-linux-amd64.tar.gz" "$helm_sha256" helm.tar.gz
fetch "https://github.com/mikefarah/yq/releases/download/v$yq/yq_linux_amd64" "$yq_sha256" yq
tar -xzf tofu.tar.gz tofu
tar -xzf helm.tar.gz --strip-components=1 linux-amd64/helm
install -m 755 tofu kubectl helm yq /usr/local/bin/

# Each one starts. Avoid piping into head under pipefail, which can fail with SIGPIPE.
first() {
  local out
  out=$("$@")
  printf '%s\n' "${out%%$'\n'*}"
}
first ansible-playbook --version
first tofu version
first kubectl version --client
helm version --short
yq --version
buildah --version
podman --version
skopeo --version
first qemu-img --version

apt-get clean
rm -rf /var/lib/apt/lists/*

# vm-builder

The image of the VM in which [wheels](https://github.com/wheels-labs/wheels) runs the tools that
build other images, such as Ansible. `wheels` starts one for a build, and deletes it at the end.

| For | Tools |
|---|---|
| building | `ansible-core`, `python3`, `git`, `openssh-client`, `make`, `rsync`, `unzip`, `curl`, `jq`, `yq` |
| VM images | `qemu-utils`, `libguestfs-tools`, `cloud-image-utils` |
| container images | `buildah`, `podman`, `skopeo` |
| infrastructure | OpenTofu, `kubectl`, Helm |

Their versions are pinned in `setup.sh`: Ubuntu's packages by a moment of
[its snapshots](https://snapshot.ubuntu.com), the others by version and checksum.

Build it once, after the image it's based on:

```bash
wheels vm build ubuntu-26.04@v0.1.0
wheels vm build builder@v0.0.1
```

# UrBackup Server with guestmount · ARM64

Extends [uroni/urbackup-server](https://github.com/uroni/urbackup-server-docker) with a Debian kernel for supermin, QEMU, FUSE and libguestfs. The upstream entrypoint stays intact. The container kernel is for the appliance only.

## Build and release

[Actions](https://github.com/kid63/docker-urbackup-server/actions/workflows/build.yml) builds on relevant pushes to main, manual dispatch on main and Wednesdays at 06:45 UTC. A disposable ext4 image must mount read-only under software emulation before publication to GHCR. Tags are `latest` and `run-<run_id>-<attempt>`. A failed test leaves the previous latest tag intact.

## Dockhand

1. Save your existing stack, database backup and image digest. Wait for running backups to finish.
2. Use `sudo stat -c %g /dev/kvm` on the Docker host and set KVM_GID in Dockhand. For software emulation omit the KVM device and group_add.
3. Merge [compose.override.yaml](compose.override.yaml) into the existing service, matching its service key. Keep all existing volume paths, environment, networking and restart settings. This file alone does not configure persistent storage. Only grant device access and SYS_ADMIN to a trusted image.
4. Ensure the package is accessible to Dockhand, then pull and redeploy the existing stack. Never run two servers against the same database.
5. Check the server logs and browse a known image through UrBackup. CI tests a raw image as root. The server process may drop supplementary groups. Check its effective device access if KVM is unavailable.

## Local disposable test

Run from the checkout on an ARM64 Docker host after publishing.

```bash
sudo docker run --rm -i --device /dev/fuse --cap-add SYS_ADMIN \
  --device /dev/kvm --group-add "$(stat -c %g /dev/kvm)" \
  --entrypoint /bin/sh ghcr.io/kid63/docker-urbackup-server:latest -s < test-mount.sh
```

For rollback restore the prior stack and pinned image, keeping the data mounts. If a server upgrade migrated the database, restore its matching backup before starting the older version.

## FUSE permissions

The first CI run failed at the FUSE mount with permission denied. The offline test container now runs with AppArmor unconfined and no network or host data mounts. The Compose override keeps the host's default profile. If the local test fails, inspect the host audit log with `sudo journalctl -k -g 'apparmor="DENIED"'`. For a confirmed denial, use a dedicated AppArmor profile allowing the required FUSE mount and unmount operations. Avoid disabling confinement on the production server.

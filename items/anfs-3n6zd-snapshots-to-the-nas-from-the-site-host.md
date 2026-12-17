---
type: item
id: anfs-3n6zd
title: "Snapshots to the NAS from the site host: a truenas share for it, the hosts layer's NFS mount"
kind: task
state: ready
unit: deploy
after: [anfs-dnae]
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T02:04:01+08:00"}
---

# Snapshots to the NAS from the site host: a truenas share for it, the hosts layer's NFS mount

Found doing anfs-dnae (2026-12-18). pcm's `openbao` writes its daily Raft snapshot to
`OPENBAO_SNAPSHOT_DIR`, and cim's `pcm-openbao` kind points that at `snapshots:`, a path on the
site host that must be an NFS mount of the NAS (verify fails otherwise). Nothing makes that mount
yet, and nothing on the NAS can serve it; node2's lab does it by hand (the kind's README, "The
snapshots share"). Postgres's backup (anfs-k85i) needs the same.

Not a pcm volume: pcm allows bind mounts alone (no named or NFS volumes), and rootless podman
cannot mount NFS. So the hosts layer mounts it and the container binds the mount.

## To do

1. **truenas kind**: a share that is not a Proxmox storage (`storage: false`: no `pvesm add`; today
   every share becomes `<entry>-<share>` with `content` defaulted to its name, which `pvesm`
   refuses for `snapshots`), open to the site host (`networks: [<node2>/32]`), writable by its
   account (`mapall_user`/`mapall_group`: rootless podman writes as the account's uid; today
   every share is `maproot root`). For example:
   `shares: {snapshots: {storage: false, networks: [10.40.0.1/32], mapall: root}}`.
2. **The NFS service's address**: it is bound to `storage_address` (10.41.0.20) alone, and node2
   (the backplane) is not on the storage network in the skeleton (`storage_network: role in
   [node, nas]`). Either node2 gets a storage leg, or the NFS service also binds the management
   address. Decide with the person.
3. **hosts layer**: mounts on a host, declared (`hosts.yml` `mounts:` or the service entry's
   `snapshots:` naming `<nas entry>/<share>`), made with `ansible.posix.mount` (in cim's
   collections already): `nfs4`, `_netdev,nofail,x-systemd.automount`; verify: mounted, writable.
4. Then pcm-openbao's `snapshots:` may name the share (`nas/snapshots`) instead of a path, and its
   README's by-hand steps go.

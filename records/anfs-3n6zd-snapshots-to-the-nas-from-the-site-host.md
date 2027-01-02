---
type: item
id: anfs-3n6zd
title: "Snapshots to the NAS from the site host: a truenas share for it, the hosts layer's NFS mount"
kind: task
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-18T02:16:25+08:00"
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

## Log

### 2026-12-18

stack@dda8160 (cim 0.12.0).

- **truenas kind**: a share may be `storage: false` (no `pvesm add`, no `content`), open to its
  `networks:`, with a writer, `mapall: {uid, gid, name}`: the group and the user made when missing
  (`group.create`, `user.create`: no password, `/usr/sbin/nologin`), the dataset theirs
  (`filesystem.setperm`, 0750, `stripacl`), the share's `mapall_user`/`mapall_group` (no
  maproot). A name or id the NAS has otherwise is refused (cim renumbers nothing). Tested: node2's
  by-hand share, user, group and dataset, declared the same way, plan no change.
- **Decided: hosts.yml declares the mounts**, naming the share:
  `nfs_mounts: {/mnt/nas/snapshots: nas/snapshots}` (or `<server>:/<export>`). cim resolves
  `<entry>/<share>` from services.yml (`sh/mounts.sh`: `storage_address`, `/mnt/<pool>/<share>`),
  passed to every play as `cim_nfs_shares` (`-e @nfs-shares.json`) and in the host's
  fingerprint (the NAS's address moving marks the host changed). Not derived from pcm-openbao's
  `snapshots:` (point 4): a service naming a mount the host layer makes is a dependency upward;
  `snapshots:` stays a path.
- **hosts layer** (`roles/nfs_mounts`, play "NFS mounts" after the agents): rpcbind.service and
  .socket masked *before* nfs-common (it never starts), nfs-common, an fstab line (`nfs4`,
  `_netdev,nofail,x-systemd.automount`), daemon-reload, `mount`, a file written as the host's
  account. Verify: mounted (nfs4, its source), writable, rpcbind masked, nothing on :111 (`ss`).
- Point 2 (the NFS service's address): node2 has a storage leg (10.41.0.1), so the share is open
  to `10.41.0.1/32` and mounted from `storage_address`; nothing changed in the bind.
- pcm-openbao: apply makes `snapshots:` (0700) when its parent is the NFS mount; verify still
  requires NFS. README's by-hand steps replaced.
- Tests (cim's Linux bench, a venv): 188/189; the one failing, "the cluster's local storage
  tasks run", flakes on main too (anfs-2bqah).

**Needs the person:** on node2: declare in `~/lab/cim/lab/services.yml` the NAS's `snapshots`
share as it is (`storage: false, networks: [10.41.0.1/32], mapall: {uid: 1000, gid: 1000, name:
node2-snap}`); `cim service plan nas` shows no change on it; node2's
`nfs_mounts: {/mnt/nas/snapshots: nas/snapshots}` in hosts.yml (the hand-written fstab line
removed first), `cim host plan node2`, `cim host apply node2` (nfs-common, rpcbind masked, the
mount); then I4-I6 of the openbao run.
- 2026-12-18, proven on node2 (cim 0.12.0): the snapshots share planned as no change against
  the API-made one; node2's `nfs_mounts` applied (nfs-common installed, rpcbind masked, the fstab
  line, nfs4 4.2 from 10.41.0.20, nothing on :111), writable as 1000:1000; replan no changes.
- 2026-12-19, `after: anfs-dnae` taken out: it was the wrong way round. This item was found doing
  anfs-dnae and made the mount dnae's snapshots need; it never waited on dnae.

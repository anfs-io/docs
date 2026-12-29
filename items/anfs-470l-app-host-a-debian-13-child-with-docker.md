---
type: item
id: anfs-470l
title: "app-host: a debian-13 child with Docker Engine for Kamal"
kind: task
state: ready
unit_id: machine-images
needs: person
name: cobble
created_at: "2026-12-17T15:11:22+08:00"
generated: {by: claude-code, at: "2026-12-17T15:09:49+08:00"}
---

# app-host: a debian-13 child with Docker Engine for Kamal

## Spec

anfs-whxu's #2 (its research, 4.1), with the person's decision (question 4): Docker Engine inside
the VM. `stack/machines/images/app-host/`, `from: debian-13`: Docker Engine from Docker's apt repo,
the image's user in `docker`, what Kamal needs of a host (ssh, Docker, 80/443 open); anything else
only with a reason. `test.sh` offline-safe; `pmm image validate app-host` passes. No pmm changes.

**Needs the person:** build and test it on a host with qemu (a person's Mac, or Sapphire after
`anfs src update` brings stack@1bfe5f9). A child build is a few minutes; the first one pulls
Docker's packages, so it needs network:

```bash
anfs src update                                # stack at 1bfe5f9 or later
pmm image validate app-host                    # stack/app-host ok, 0 errors, 0 warnings
pmm image show app-host                        # from core/debian-13; 10-base.sh, 50-docker.sh, finalize
pmm image build --test app-host                # builds debian-13 first if it is stale; every line "ok  ..."
pmm run app-host --name app-host-try --rm      # optional: look at it
pmm shell app-host-try -- docker info          # as pmm, no sudo
```

`test.sh` expects: dockerd and containerd enabled, the engine up, `pmm` in `docker` and running
`docker info` without sudo, buildx, a container run offline (`/usr/bin/true` imported as an
image, `--network none`), and no input filter (INPUT policy ACCEPT, no nft input drop). When every
line is `ok`, take `needs` off and set `state: done`; a failure is a bug here (log the output).

## Log

### 2026-12-17

- stack@1bfe5f9: `machines/images/app-host/` (image.yml, `provision/50-docker.sh`, test.sh,
  README). Docker's key is checked against its published fingerprint before apt trusts it;
  packages `docker-ce docker-ce-cli containerd.io docker-buildx-plugin` (buildx for Kamal's
  remote builder; no compose: Kamal does not use it), current stable (`build -f` for a newer one).
  `pmm image validate app-host`: ok, 0 warnings. **Not built or booted** (not on this Mac).
- Left out of the research's fuller app-host, each a later item if wanted: nftables (a default
  drop fights Docker's own rules; the cloud image has no firewall, so 22/80/443 are open),
  unattended-upgrades, an OTel collector (wants a per-machine endpoint: `user_data:`). Kamal's ssh
  user defaults to root: the README says to set `ssh: {user: pmm}`.

**Decided:** the person, 2026-12-17: Docker Engine stays, inside the app-host VM only (option 1).
Kamal hard-depends on Docker (no official Podman support; the `docker` alias breaks on
kamal-proxy's startup), and app-host mirrors a stock Kamal production host. Docker never goes on
an anfs host: Podman stays the rule there. Not chosen: kamal_podman (a lagging WIP fork), or
replacing Kamal with rootless Podman + kamal-proxy + Quadlets (that belongs to the deploy design,
anfs-nrjj, if ever).

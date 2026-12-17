---
type: item
id: anfs-tt0e
title: "GitLab as a pcm container in stack (containers/gitlab, GitLab's official image)"
kind: idea
state: draft
unit: pcm
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T10:26:16+08:00"}
---

# GitLab as a pcm container in stack (containers/gitlab, GitLab's official image)

The person, 2026-12-17: "use new pmm skill to create a GitLab image in stack source", then, the
same day: "We could go with GitLab as a container, if that works."

## What it means today

Stack's services are pcm's (`stack/containers/`: postgres, valkey, glitchtip, authentik, n8n,
penpot, ...), each a `compose.yml`, `.env.schema`, `container.yml`, optional `bind`/`unbind` and a
README, written with the `pcm-containers` skill. GitLab is `stack/containers/gitlab/` on GitLab's
official omnibus image (`gitlab/gitlab-ce`, published for amd64 and arm64), all in one container:
it bundles its own PostgreSQL, Redis, nginx and sshd, so it does not use pcm's shared postgres and
valkey (`x-pcm.depends_on` empty), unless that is chosen later (see the questions).

The pmm-machines skill ([anfs-tm7e](anfs-tm7e-a-pmm-machines-skill-define-and-run-vms.md)) stays
its own item; this one no longer waits on it.

**What it needs**, to be checked when it is built (GitLab's own docs for the version pinned):

- **RAM**: GitLab's requirements say 8 GB for its smallest reference size; a memory-constrained
  configuration (fewer Puma workers, Sidekiq concurrency down, Prometheus and its exporters off)
  runs in about 2.5 to 4 GB. On macOS that is the podman machine's memory, not the Mac's: this
  Mac's `podman machine` has 4 GiB (5 CPUs, 100 GB disk), so the container ships the constrained
  settings as its defaults (`GITLAB_OMNIBUS_CONFIG` from `.env.schema`) and the README says how to
  give the machine more.
- **Disk**: the image is a few GB unpacked; data grows with repositories, CI artifacts and the
  registry. Three volumes, as the image documents: `/etc/gitlab`, `/var/log/gitlab`,
  `/var/opt/gitlab` under `${PCM_VOLUMES_HOME}/gitlab/`. `shm_size: 256m` (Prometheus' and
  Puma's shared memory).
- **Ports**: web (container 80, host `${GITLAB_PORT}`, a high port: rootless podman binds no port
  below 1024 without a sysctl), SSH for git (container 22, host e.g. 2222, with
  `gitlab_rails['gitlab_shell_ssh_port']` set to it so clone URLs are right), and `external_url`
  matching the host port. HTTPS through traefik (stack's), not the omnibus' own Let's Encrypt.
- **Its own container registry**: off by default in omnibus; on with `registry_external_url`
  and one more port (5050 by convention). Off in the first version, a setting to turn on.
- **First boot**: several minutes (reconfigure); the healthcheck is `/-/readiness` (or
  `gitlab-ctl status`), and pcm's wait (glitchtip's pattern) holds `bind` until then. The initial
  root password is in `/etc/gitlab/initial_root_password` for 24 hours: `bind` reads it or sets
  `GITLAB_ROOT_PASSWORD` from the schema's secret, and prints how to sign in.
- **Podman on macOS and Debian**: the same `compose.yml` on both (`podman compose`); volumes with
  `:U` for rootless ownership, as glitchtip does. To check on both: omnibus runs as root inside
  and chowns its data dirs, which rootless podman maps; whether `:U` or `:Z` is right for each
  volume, and that the arm64 image is the one pulled on Apple silicon.

## Log

### 2026-12-17

**Decided:** a pcm container (stack/containers/gitlab, GitLab's official image), if it works,
not a pmm VM image (the person: "We could go with GitLab as a container, if that works.").
Retitled from "A GitLab VM image in stack (machines/images/gitlab), made with the pmm-machines
skill", moved from machine-images to pcm, `after: [anfs-tm7e]` dropped. If it does not work as a
container (memory, rootless podman), say why here and go back to the VM.

## Open questions

1. What it is for: the person's own git host (beside GitHub), a site's service under cim, or a
   test fixture for `git account` with a GitLab host? It decides the defaults (registry, runners,
   the memory profile).
2. Its own bundled PostgreSQL and Redis (simplest, the image's way), or pcm's shared postgres and
   valkey through `x-pcm.depends_on` (one backup story, but GitLab pins major versions)?

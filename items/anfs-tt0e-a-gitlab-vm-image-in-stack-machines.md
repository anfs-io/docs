---
type: item
id: anfs-tt0e
title: "GitLab as a pcm container in stack (containers/gitlab, GitLab's official image)"
kind: idea
state: ready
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

## Built (stack@084dd93), not yet run

`stack/containers/gitlab/` (stack/gitlab 0.1.0): `docker.io/gitlab/gitlab-ce:19.6.4-ce.0` (Docker
Hub lists amd64 and arm64 for it, checked 2026-12-17), `memory: 4g`, ports 8929:80 and 2222:22,
volumes `config`, `logs`, `data` under `${PCM_VOLUMES_HOME}/gitlab/` (no `:U`: omnibus chowns its
own trees), healthcheck the image's `gitlab-healthcheck` with a 600s start_period, bundled
PostgreSQL and Redis, no `bind` (nothing depends on it), no `x-pcm.ingress` (it would make
traefik a dependency). `GITLAB_OMNIBUS_CONFIG` in compose.yml is GitLab's memory-constrained
guide line for line (Puma single mode, Sidekiq 10, Prometheus, exporters and KAS off, Gitaly
capped, MALLOC_CONF), `external_url` from `GITLAB_EXTERNAL_URL`, nginx on 80 plain HTTP,
`gitlab_shell_ssh_port` from `GITLAB_SSH_PORT`. `pcm validate gitlab` passes; the rendered
omnibus config passes `ruby -c`. Not started on this Mac (4 GiB podman machine).

**Memory, honestly:** GitLab's constrained guide says 2 GB RAM + 1 GB swap minimum, 2.5 GB + 1 GB
swap optimal, with these settings; its requirements page says 8 GB minimum and 16 GB the
single-node baseline (for real load). 4g is the guide's figure plus headroom for a limit with no
swap; it is a guess until the run below measures it.

## Trying it on Sapphire

1. `anfs src update` (or pull stack through sapphire-main), then `pcm validate gitlab`.
2. Optional: a `.env` beside the schema (or fnox) with a real `GITLAB_ROOT_PASSWORD` and
   `GITLAB_EXTERNAL_URL=http://sapphire:8929` (the name other machines reach it by).
3. `pcm up gitlab`; it waits for healthy (up to 10 minutes on the first boot). Then check:
   - `pcm ps`: `gitlab` `(healthy)`; `podman inspect` the image's `Architecture` is the host's.
   - `pcm logs gitlab`: reconfigure ends without errors (`gitlab Reconfigured!`).
   - `podman stats --no-stream`: memory once idle (10 minutes after healthy) and while step 5
     runs; under 4g with margin, and no OOM kill (`podman inspect` `OOMKilled`, `dmesg`).
   - `pcm exec gitlab -- gitlab-ctl status`: no prometheus, alertmanager, exporters or kas;
     puma, sidekiq, gitaly, postgresql, redis, nginx, sshd run.
4. `curl -s http://localhost:8929/-/readiness` (from inside: `pcm exec gitlab -- curl -s
   localhost/-/readiness`), then the UI from another machine at `GITLAB_EXTERNAL_URL`; sign in as
   root with `GITLAB_ROOT_PASSWORD`.
5. Create a project, add an SSH key, `git clone ssh://git@sapphire:2222/root/<p>.git`, push,
   clone over HTTP; the UI's clone URLs show port 2222 and the external URL.
6. `pcm down gitlab && pcm up gitlab`: comes back healthy with the data (and quicker).
7. `pcm exec gitlab -- gitlab-backup create`: a tar in `data/backups/`.
8. `pcm down gitlab` when done (or keep it, if it is to stay).

## What the run must confirm ("if it works")

Settled without running it: the image and tag exist for amd64 and arm64; the definition
validates; the omnibus config is valid Ruby and is GitLab's own constrained profile; ports clash
with no other stack definition. Only the run can say:

- It boots healthy under rootless podman with the three bind mounts and no `:U` (omnibus' chown
  of `data/` to gitlab-psql, git, gitlab-redis through the user namespace; on macOS through
  virtiofs, untested, and the likeliest to fail there).
- It stays under `memory: 4g` idle and under a push, with no swap inside the limit; else raise
  it (or say the constrained profile is not enough and go back to the VM, as the log's decision
  allows).
- First boot within the 600s start_period on Sapphire's disk.
- `GITLAB_ROOT_PASSWORD`'s default passes GitLab's password rules (if not, root gets none and
  `initial_root_password` is the way in; then change the default).
- SSH on 2222 reaches the container's sshd and clone URLs carry 2222; HTTP clone URLs carry
  `GITLAB_EXTERNAL_URL`.
- Restart keeps the data; `gitlab-backup create` works.

## Log

### 2026-12-17

Built stack/containers/gitlab (stack@084dd93), per "Built" above; `pcm validate gitlab`
passes; not started here. Deviations from "What it means today": no `:U` on the volumes (omnibus
chowns its own trees), no `bind` hook (nothing depends on it; the root password is
`GITLAB_ROOT_PASSWORD`), no `x-pcm.ingress` yet, omnibus settings in compose.yml's
`GITLAB_OMNIBUS_CONFIG` with the tunables in `.env.schema`. Open question 2 answered for now
as the bundled PostgreSQL and Redis. Next: the Sapphire run above.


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

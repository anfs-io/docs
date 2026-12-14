---
status: draft
objective: Decide the five commands where pcm and pmm do not obviously share a meaning
---

# 04 — The open commands

From `03-cli-parity`'s review with the person (2026-12-14). Each needs a decision before code.

| Command | The question | Recommendation |
| --- | --- | --- |
| `logs` | pcm's is a container's stdout. `pmm logs` would show the console log pmm already writes (boot, cloud-init): a different thing. | add it, saying in its help what it shows |
| `run` | pcm: a one-off container from a service (`compose run`); pmm: a machine made from an image (`docker run`, `tart run`) | keep both: each matches its underlying tool |
| `provision` | pcm: a dependency's hook for a consumer on the host (makes a database); pmm: the provision steps inside the guest | rename pcm's (`grant`/`revoke`, or `connect`/`disconnect`) and keep `provision` for configuring inside |
| `init` | pmm writes a starter `pmm.yml`; pcm has no project file | only if pcm gets project files (a `compose.yml` found upward, as `pmm.yml` is) |
| `network` | pmm has the group; pcm has `PCM_SHARED_NETWORK`, and podman has `podman network` | pmm only, unless project networks (Compose's, both tools) need pcm to list them |

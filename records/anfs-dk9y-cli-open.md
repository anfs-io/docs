---
type: item
id: anfs-dk9y
title: "The open commands"
kind: plan
state: dropped
unit_id: vyc5p2ov6a
created_at: "2026-12-14T09:52:10+08:00"
closed_at: "2026-12-29T15:44:14+08:00"
objective: "Decide the five commands where pcm and pmm do not obviously share a meaning"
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

## Decided (the person, 2026-12-15)

- `logs`: `pmm logs` added, showing the console log (boot, cloud-init); its help says so.
- `run`: both kept, each as its underlying tool means it.
- `provision`: pcm's becomes **`bind` / `unbind`** (the industry's service binding: Cloud Foundry,
  the Open Service Broker API, the Kubernetes Service Binding spec): `pcm bind n8n postgres`;
  `x-pcm.depends_on`'s hook `bind:`. `provision` stays pmm's: configuring inside the guest.
- `init`: **both**. pcm gets project files in this refactor: a `compose.yml` found from the
  current directory upwards (as `pmm.yml`), pcm's keys under `x-pcm` so `podman compose` still
  works on it; the project's name is its directory's (Compose's); instances `<project>/<name>`;
  `pcm init` writes a starter; `-a` widens `list`/`ps` to everything, as pmm's. Sources'
  containers stay the catalog. Any Compose project is a pcm project.
- `network`: pmm only (networks: `records/shqle1y94k-catalog.md`, decided 2026-12-15).

Closed done by the coordinator (2026-12-24, triage of the ready items): Built on main: pmm logs, pcm bind/unbind (bind.sh), pcm init, pmm init.

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done by commits without its trailer (the close note names them)

### 2026-12-24

- state: ready → done (claude-code)

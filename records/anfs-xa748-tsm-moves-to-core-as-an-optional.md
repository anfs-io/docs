---
type: item
id: anfs-xa748
title: "tsm moves to core as an optional extension, with Headscale as a second control server"
kind: plan
state: draft
unit_id: umbxis6sgz
needs: person
tags: [fleet]
name: sprinkle
created_at: "2026-12-21T21:42:50+08:00"
generated: {by: claude-code, at: "2026-12-21T21:42:43+08:00"}
---

# tsm moves to core as an optional extension, with Headscale as a second control server

The person and Claude, 2026-12-21, during the Tailscale walkthrough.

**Decided:** (the person, 2026-12-21)
1. tsm moves from stack to core as an optional extension (`anfs package install core/tsm`), not
   part of the base install; this reverses "tsm stays ppm" (anfs-vlxf0). anfs's network is a
   tailnet, as its bus is NATS: a choice of concrete infrastructure, not a stack or harness name.
2. tsm supports Headscale (self-hosted, the normal Tailscale client) as well as Tailscale's own
   control server, a per-tailnet setting, so an organisation can run its own.
3. The move is mechanical and queues after vrm's tap step (anfs-vlxf0), on Sonnet.

Open (the person asked for more, not decided): what of the person's tailnet setup stays the
person's (the per-host values in their source's layer, the policy file's owner); how dvm uses tsm
when it is installed and works without it. Also open from the walkthrough: `tsm policy apply`
from a file in the lab-as-code repo (anfs-j0v8) now, Terraform through the `blueprints/` kind
(anfs-mnbg) later.

## Step 1 done: the move (2026-12-21)

core da9b5d9 (packages/tsm, 0.7.1 as it was; versions bump at the push) and stack 6449296 (packages/tailscale
removed; stack's last commit for it was 75bd1c3). Merged ff-only, core first. No push.

- core/tsm is not in `core/system`; install it with `anfs package install core/tsm`. No `depends:`.
- dvm's adapter is `dvm.d/tsm/tailnet` now (the link and the dir follow the package name); dvm itself
  is unchanged and still finds one adapter under `dvm.d/*/tailnet`.
- The ui's install hint, core's AGENTS.md and docs, the skills and the tests say core/tsm. stack's
  AGENTS.md lost tsm from its tool lists; it had no tsm rows in its keys table, so none moved.
- `tests/layering.sh` no longer lists tsm among stack tools; the 11 `.layering-allow` lines for it are
  gone, none added.
- Tests (temp HOME, PCM_* unset, stubs): core packages/tsm tests 60 (3 new), anfs rpc-declared and work
  bats, tests/layering.bats, system.bats, the ui's phone_test; stack's fnox values.bats (the
  onepass test). cim's grafana.socket test only skipped (no cim venv here); only a message changed.

## Proposals

1. Name: `tsm` (core's packages are named by their tool). `tailscale` would fit the client better;
   if the person prefers it, the rename is one directory, one link and the layer below.
2. Secrets, a change of behaviour forced by layering: tsm named fnox and 1Password in its code
   (stack tools). Core cannot, so tsm.env gained two settings, `TSM_SECRETS_CMD` (a tool with
   `get NAME` and `exec -- CMD...`) and `TSM_SECRETS_FILES` (names beside the config that make tsm
   run under it); `tsm info` shows `secrets`, `secrets_config` where it showed `fnox`,
   `fnox_config`; the adapter reads the same. Empty by default: the key is then the environment's.
   Proposal: when anfs-6g8un item 10's secrets-provider contract exists (`anfs.d/<package>/secret`:
   get, exec), tsm reads it and the two settings go; stack/fnox ships the adapter. Until then
   a host sets them in tsm.local.env (the person's step below).
3. dvm: keep the adapter seam (dvm names no provider; `dvm.d/<package>/tailnet`). Core may now name
   tsm, but the seam is also what a Headscale adapter (step 3) would use, and dvm works without
   tsm. Proposal: dvm does not call tsm directly; revisit if tsm grows a `tsm node facts|approve|remove`
   the adapter would then wrap.
4. The ui still calls `tsm serve list` through the toolkit API's declared `meta.rpc` (tsm is not in
   `ANFS_TOOLS`), now core's own optional tool. Proposal: leave it as is (the declared route is the
   contract any tailnet provider, Headscale's included, would use).
5. The package's own README speaks of "stack" nowhere now; the `~/.config/tailscale/` directory keeps
   its name (the client's config, and the person's layer files live there).

## For the person: this Mac's switch-over

**Needs the person:** until these run, `~/.local/bin/tsm` and `~/.local/lib/tsm` (links into the
removed stack/tailscale) dangle: `tsm` says command not found, the ui's phone card says to install it.
The Tailscale client and its state are untouched by every step: removing the old package runs no
hook and uninstalls nothing (checked below); nothing runs `tailscale up/set/serve/login`.

1. In rjayroach (your repo, not touched here): rename `packages/tailscale` to `packages/tsm`
   (a layer has its base's name), and in its package.yml change `depends: - tailscale` to `- tsm`;
   commit it and `anfs src update`. config.yml and fnox.toml stay as they are.
2. `ppm remove tailscale -y` (removes both layers' links from the record, by name; no brew call, no
   hook, the cask and tailscaled stay).
3. `ppm install tsm -y` (the layer and core/tsm; its post_install runs `tsm serve apply` when
   `~/.config/tailscale/serve.yml` exists, which is the one step that touches `tailscale serve`:
   idempotent, adds only; and `tsm join` only with TSM_AUTOJOIN set).
4. `tsm config set TSM_SECRETS_CMD=fnox TSM_SECRETS_FILES=fnox.toml` (writes tsm.local.env), then
   `tsm info` (Secrets: fnox) and `tsm join -n`.

Rehearsed in a temp HOME with stub tailscale, brew and fnox, sources core (the new) and stack (old,
installed as stack/tailscale + user layer, then the live checkout replaced by the new stack): the
old links dangle, `ppm remove tailscale -y` undoes both from their trackers with no brew call, `ppm
install tsm -y` links tsm, dvm.d/tsm, config.yml and fnox.toml, `tsm info` shows the secrets tool and
`tsm join -n` ran under `fnox exec` and said it would run `tailscale set` (dry run; the stub saw only
version, status and `up --help`). (`ppm install core/tsm` alone does not lay a user layer: install by
the bare name.)

## Next

Step 3 (Headscale, a per-tailnet setting) is not started.

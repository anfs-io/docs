---
type: item
id: anfs-kc4b
title: "Penpot as a pcm container (stack/containers/penpot), on Sapphire over the tailnet"
kind: plan
state: ready
unit_id: uotja1xh2r
name: skillet
created_at: "2026-12-16T11:39:13+08:00"
generated: {by: claude-code, at: "2026-12-16T11:28:09+08:00"}
---

# Penpot as a pcm container (stack/containers/penpot), on Sapphire over the tailnet

anfs-1fws decided Penpot first, self-hosted on Sapphire (32 GB, arm64, podman) as a pcm container,
served on the tailnet like anfs-ui and reviewed on the phone through Penpot's share links. This is
the container and its proof; the Sapphire install finishes it.

## Spec

- [x] `stack/containers/penpot`: compose.yml, container.yml (license MPL-2.0, memory 6g),
      .env.schema (varlock), README.md; `pcm validate penpot` passes
- [x] Penpot's own compose at the current release (2.20.0, 2026-12-09), images pinned
      (`docker.io/penpotapp/{frontend,backend,exporter,mcp}:2.20.0`, amd64 and arm64 on Docker Hub)
- [x] the shared pcm postgres (17) and valkey (9) through `x-pcm.depends_on` (Penpot's compose pins
      postgres 15 and valkey 8.1; 2.20's migrations ran clean on 17, valkey is pub/sub and keys)
- [x] data in pcm's volumes (assets; the database in the shared postgres), kept by `pcm down`
- [x] no SMTP, registration off, the first account by `manage.py create-profile`; telemetry off
- [x] `PENPOT_PUBLIC_URI` a setting (local.env), behind `tailscale serve` on :8444
- [x] the secret key generated, never hard-coded or committed (`./secret-key`, 0600 in pcm's data)
- [x] a backup note: `pg_dump` of `penpot` and a tarball of the assets and key
- [ ] installed on Sapphire, the first account made, a share link opened on the phone

## Installing on Sapphire

For sapphire-main (all git network on Sapphire goes through it). One line each:

1. `anfs src update` (brings stack's `containers/penpot`; say any `N unpushed` it prints)
2. `mkdir -p ~/.config/pcm/containers/penpot && printf 'PENPOT_PUBLIC_URI=https://%s:8444\n' "$(tailscale status --json | jq -r '.Self.DNSName | rtrimstr(".")')" >> ~/.config/pcm/containers/penpot/local.env`
3. `pcm up penpot` (pulls about 4 GB the first time; the API answers about a minute later)
4. `curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9001/` prints 200
5. The person approves and runs `tailscale serve --bg --https=8444 http://127.0.0.1:9001` (tailnet only, never funnel)
6. The person runs `podman exec -it penpot_penpot-backend_1 python3 manage.py create-profile --skip-tutorial --skip-walkthrough` (name, email, password typed in)
7. On the phone: sign in at `https://<sapphire>.<tailnet>.ts.net:8444`, make a file, Share › Get link, open the link: the view mode shows
8. `state: done` here, with what happened in the Log

## Log

### 2026-12-16 — the container and the smoke run (mbp2)

- Commit stack `fb93274` (`containers/penpot 0.1.0`), merged to stack main, not pushed.
- `pcm validate penpot`: valid, no warnings (in a temp HOME on the worktree, then on main).
- Smoke run on this Mac in a temp HOME (its own postgres and valkey data, the real ones untouched;
  the podman machine has 4 GiB and pcm passed the room check at the then 4g): `pcm up penpot`
  started postgres, valkey and penpot in 68 s; the frontend answered 200 on 127.0.0.1:9001; the
  API's `get-profile` 200 after about a minute; `manage.py create-profile` made an account and
  `login-with-password` answered 200; `prepare-register-profile` 400 (registration off);
  `/mcp/stream` reachable (405 to a GET). Idle memory: backend 1.8 GB, exporter 1.1 GB, frontend
  150 MB, mcp 80 MB, so `memory:` went from Penpot's 4 GiB minimum to 6g.
  Then `pcm down`, `pcm remove penpot` (unbind dropped the `penpot` database), postgres and valkey
  removed in the temp HOME, the penpot images deleted, and the `secret-key` that `pcm validate`
  made in the real `~/.local/share/pcm/volumes/penpot` removed: nothing of it left here.
- **Found**: the backend could not reach Valkey: `PCM_VALKEY_URL`'s host `valkey_valkey_1` has
  underscores, which `java.net.URI` rejects, so Lettuce looked up `valkey_valkey_1:6379`. Penpot
  uses the compose alias `valkey` instead (README, "Things to know"); the fix in bind is anfs-0hny
  (`anfs report` could not file it: gh is not logged in here).
- Any pcm command that resolves the schema makes the secret key if it is missing, `validate`
  included (README, "Secrets"): harmless on Sapphire, where the install uses it.

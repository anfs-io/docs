---
type: item
id: anfs-jw4h
title: "Convert the two Raspberry Pis to YAML source lists, rws the one active user source"
kind: task
state: draft
unit_id: v2w88ouq21
blocked_by_ids: [anfs-3p0x, anfs-d7ro]
tags: [fleet]
name: dipper
created_at: "2026-12-16T16:50:23+08:00"
generated: {by: claude-code, at: "2026-12-16T16:50:22+08:00"}
---

# Convert the two Raspberry Pis to YAML source lists, rws the one active user source

## Spec

The person, 2026-12-16: the two Raspberry Pis (RWS's hosts) get the same migration as mbp2 and
Sapphire (anfs-xe2c), later. Written now while the context is fresh. One user source per
machine: on the Pis it is **rws** (the Macs: rjayroach). rws's `user.yml` is already pushed (rws
60466d5): `rws` active, `anfs-dev` inactive. Whether other sources are cloned inactive on the Pis
too (identical clones everywhere) is the person's call at the time.

**Wait for** (set as `after`): anfs-3p0x (`anfs src rename`: a Pi that cloned rws under another
alias, as Sapphire cloned rjayroach as `user`, needs it; by hand it stalled on claims recorded
under the old name) and anfs-d7ro (`ppm install -f core/anfs` replacing a higher layer's link).
Then `ppm upgrade` brings core >= anfs 0.36.1, ppm 0.12.2, pcm 0.16.0, pmm 0.12.0.

**Steps, per Pi** (learned on mbp2 and Sapphire; Linux paths are the same under $HOME):
1. Look first: `anfs src list` (each alias and its directory), `ls -la ~/.config/anfs`,
   `ppm list --status=installed`, `ppm list --status=gone`. Back up `~/.config/anfs`.
2. `anfs src update` (core, stack and rws: rws's pull removes `user.list`, so its link dangles
   until step 4: ppm cannot see rws in between).
3. If rws is cloned under another alias: `anfs src rename -n <old> rws`, then without `-n`.
4. `cd ~/.config/anfs`: replace the `user.list` link with
   `user.yml -> ../../.local/share/anfs/sources/rws/packages/anfs/home/.config/anfs/user.yml`;
   delete `system.list` if it is a plain file.
5. `ppm install -f core/anfs`, then `ppm install -f rws/anfs` (in that order until anfs-d7ro is
   fixed: the first relinks anfs.env to core's).
6. `ppm upgrade`.
7. Stale records (`ppm list --status=gone`): for each, read its record in
   `~/.local/state/ppm/installed/<pkg>.yml`; remove it when it claims no software and no live link
   resolves into it (ppm unlinks only links into the package's own directory); a record another
   package still claims needs `-f` and then reinstalling that package (as pdt/python and
   stack/firstmate on Sapphire).
8. Check: `~/.config/anfs` (system.yml → core, user.yml and anfs.env → rws); `anfs src list`
   ACTIVE true only for rws, stack, core; `wsm ls`, `pcm ls`, `psm list`, `pmm ls`, `anfs bus
   status` exit 0; services the Pi runs still up (`pcm ps`); `ppm list --status=gone` empty.

Over ssh from a Mac (the Pis are RWS's: no rjayroach source on them). Log each Pi's result here.

## Log

- 2026-12-16, survey of **bp1** (Rws-sg-main, read-only): aarch64, Debian 13, 193G free, 15Gi RAM.
  Sources anfs-dev, core, rws, stack, all clean on origin/main but old: core 00c99a7 and stack
  c5669d7 (2026-11-29), rws 76cd50f (2026-12-11), anfs-dev 9a41463 (2026-12-10); **anfs 0.2.19,
  ppm 0.2.10** (current: 0.37.0, 0.12.2). `~/.config/anfs`: anfs.conf and user.list → rws;
  anfs.env and system.list → core (links, not plain files). 29 packages: core 10 (anfsd recorded
  0.3.3, running v0.4.0), stack 17 (incl. op 0.1.6, which later became stack/1password; cim,
  cluster-host-manager, cluster-manager, cloud-infrastructure-manager), rws 2 (git, ssh); none
  gone. No containers; user units anfs-nats, anfsd, anfs-rpc(-write).socket; JetStream 105 msgs,
  last 2026-11-29. git identity set; GitHub ssh as rjayroach. op 2.42.0 installed, **no
  service-account or Connect token**, fnox 1.48.0 (config.toml only), no vsm: 1Password access not
  set up as far as the files show (an `op vault list` ran before a correction arrived: no vaults
  printed, so not signed in). No tailscale. The user source is already aliased `rws` (no rename).
- 2026-12-16, **bp1 upgraded, unattended** (Rws-sg-main; the person AFK). Not an implode (it would
  remove Claude Code, which the agent runs on): git pull of the sources, then core's install.sh
  `--skip-deps --no-shell --repo <rws>` over the top, then `ppm upgrade` one package at a time.
  Now anfs 0.37.0, ppm 0.12.2; lists YAML (system.yml → core, user.yml and anfs.env → rws);
  ACTIVE rws, stack, core; 19 packages upgraded; stack/1password 0.7.3 and stack/vsm 0.9.0
  installed (no sudo text printed); nats and anfsd restarted and active; authorized_keys and
  ~/.ssh/config identical to the backup; GitHub ssh ok. Backups: ~/anfs-upgrade-backup on bp1.
  Snags, each filed or logged: pre-psm skill dirs in ~/.claude/skills in the way (moved to the
  backup; anfs-9q1t); the backplane record's `before:` naming stack/op (edited to stack/1password;
  anfs-9q1t); a rerun of install.sh conflicting on rws's anfs.env (link moved aside; anfs-d7ro);
  `install.sh` and `ppm install -f core/anfs` relinking anfs.env to core (then `ppm install -f
  rws/anfs`); install.sh's warnings "rws-anfs's anfs package lists no source for the repo itself"
  and "user.yml stays a plain file" were both wrong (rws's user.yml lists rws; it is a link).
  Left for the person: stack/claude at 0.1.2 (0.1.7 available; not upgraded under the running
  session), linger off (`loginctl enable-linger rws`), Tailscale, the 1Password service account
  (forwarded from a Mac; to test then). Gone, kept: stack/cim, cluster-host-manager,
  cluster-manager, stack/op. Same as mbp2: anfsd package 0.7.1 runs binary v0.6.1; dispatch's 2
  invalid rules. Next: the other Pi, after the person checks bp1.

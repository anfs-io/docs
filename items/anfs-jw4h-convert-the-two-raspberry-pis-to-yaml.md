---
type: item
id: anfs-jw4h
title: "Convert the two Raspberry Pis to YAML source lists, rws the one active user source"
kind: task
state: draft
unit: config
after: [anfs-3p0x, anfs-d7ro]
created: 2026-12-16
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

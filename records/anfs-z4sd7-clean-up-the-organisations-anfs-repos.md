---
type: item
id: anfs-z4sd7
title: "Clean up the organisations' .anfs repos: old source lists, core/ and stack/ names, also:"
kind: task
state: done
unit_id: v2w88ouq21
created_at: "2026-12-22T12:36:41+08:00"
closed_at: "2026-12-22T15:15:09+08:00"
generated: {by: claude-code, at: "2026-12-22T12:36:19+08:00"}
---

# Clean up the organisations' .anfs repos: old source lists, core/ and stack/ names, also:

The person, 2026-12-22: anfs-anre3 adds README, `AGENTS.md` and `organization.yml` to each
organisation's `.anfs`; nothing removes what anfs-25m4x makes obsolete. Found (2026-12-22):

- rws: `packages/anfs/home/.config/anfs/user.yml` (an old source list it ships); `also: [rws]`
  twice in `spaces/space.yml` (gone since anfs-mtsyn; `source:` entries now); `stack/<name>` and
  `core/ui` in `stacks/backplane/stack.yml`.
- cnfs: `stack/chorus`, `stack/ux-design`, `stack/ruby-ui` in its spaces' space.yml (cnfs-dev,
  appwork, partitia); `stack/postgres` in `packages/rails/tests/cnfs.bats`.
- lgat: `stack/solana`, `stack/txtx`, `stack/surfpool` in `machines/lgat-solana` and
  `containers/surfpool/README.md`.
- roteoh (maxcole): nothing found.
- rjayroach and anfs-io's `.anfs` are anfs-25m4x's own.

What: in lgat, cnfs, rws and roteoh, on a branch in each (prepared in parallel with anfs-25m4x, not
pushed before its cut, since other hosts still read today's names):
1. Remove what the new design makes obsolete (old source lists a package ships; `also:`, `links:`,
   `active:`), or convert it to the new form (`organizations.yml`'s shape; `resolve:`; `source:`).
2. Rewrite every `core/<name>` and `stack/<name>` to `anfs/<name>`, and every reference to the
   organisation's own resources to `./<name>` where anfs-y7ii0 applies (shared files).
3. Add what anfs-anre3 lists (README, `AGENTS.md`, `organization.yml` with `name:` where the name
   differs from the GitHub organisation: roteoh), placeholders where there is nothing yet.
4. Report anything that looks obsolete but is not clearly so (the `orig` spaces in cnfs, lgat and
   anfs-dev, for example) instead of deleting it.

anfs-anre3 then merges and pushes these branches after the cut.

**Decided:** for this change, writing in cnfs-io's and rws-io's `.anfs` is allowed (the person,
2026-12-22, as in anfs-anre3).

## Prepared

Branch `z4sd7` in each, worktrees `~/work/z4sd7-<label>`, not pushed or merged. Each got `README.md`,
`AGENTS.md` (placeholders) and `organization.yml` (`sources: {anfs: {origin: .anfs}}`).

### lgat (lgat-io/.anfs) 42f385b

- `stack/{solana,txtx,surfpool}` to `anfs/...` (machine.yml, 20-lgat.sh, surfpool README); twenty's
  `x-pcm.depends_on` `postgres`/`valkey` to `anfs/postgres`, `anfs/valkey`.
- machine.yml's volume `${ANFS_SOURCES_HOME}/lgat` to `.../lgat/anfs` (the new checkout place);
  20-lgat.sh now `anfs organization add lgat /src/lgat` (a local path as an organisation's origin:
  untested, the design only says origin is a GitHub organisation).
- Removed the three commented `#depends:` lines in spaces (the key is gone since wsm 0.17).
- Reported, not deleted: `spaces/orig` (clones maxcole/lgat; its comment says `spikes/orig`, and
  the other spaces' comments name paths that no longer match their folders).

### cnfs (cnfs-io/.anfs) 22c6871

- `stack/{chorus,ux-design,ruby-ui}` to `anfs/...` in three space.yml; `cnfs/cnfs-audit` to
  `cnfs/cnfs-audit` (unchanged); rails `depends: [ruby]` to `anfs/ruby`; `stack/postgres` in `cnfs.bats` (a stub's
  data).
- Reported, not deleted: `spaces/orig` (clones cnfs-io/gems and cli-gems).

### rws (rws-io/.anfs) fea348f

- Removed `packages/anfs/.../user.yml`: **Decided:** removed, not converted. The file only listed rws
  itself (which the machine already has, or the package would not be here) and anfs-dev inactive; the
  machine's `organizations.yml` is written only by the commands, so a package must not ship one.
- space.yml: `stores.also` and `guard.also` (`also: [rws]`) replaced by `{source: rws, path: anfs}`.
- backplane stack: `stack/<n>` to `anfs/<n>`, `rws/<n>` kept in full, `core/ui` to `anfs/ui`
  (comment); anfs.env comment `core/anfs` to `anfs/anfs`; tmuxinator `chorus` to `anfs/chorus`.
- Reported, not changed: tmuxinator `depends: [pcs, pim]` name no package in any source (they are
  directories of the infra repo): dangling, still bare.

### roteoh (maxcole/.anfs) da0d340

- Nothing to rewrite. `organization.yml` has `name: roteoh`.

### Validation

`yq` parses every touched YAML. `cnfs.bats` (temp HOME, PCM_* unset): 108 ok, all skipped
("anfs's libraries are not installed"), so it proves nothing here. Only after the cut: wsm install
of the `cnfs/cnfs-audit` skills and the `{source: rws}` entry, ppm of `rws/anfs rws/git rws/ssh` and `anfs/<n>`,
pcm of twenty's `anfs/postgres`, the lgat-solana provision script.

**Decided:** (coordinator) no `./<name>` on these branches: it resolves only once anfs-y7ii0 is built, after the cut. Own-organisation references are written in full (`cnfs/cnfs-audit`, `rws/anfs`, `rws/git`, `rws/ssh`); y7ii0's rewrite turns them into `./` later. Follow-up commits on each branch.

## Log

### 2026-12-22

- state: ready → done (claude-code)

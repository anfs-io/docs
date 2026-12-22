---
type: item
id: anfs-z4sd7
title: "Clean up the organisations' .anfs repos: old source lists, core/ and stack/ names, also:"
kind: task
state: ready
unit: config
created: 2026-12-22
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

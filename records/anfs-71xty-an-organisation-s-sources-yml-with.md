---
type: item
id: anfs-71xty
title: "An organisation's sources.yml with repositories:, read in place (no links in ~/.config/anfs)"
kind: plan
state: dropped
unit_id: v2w88ouq21
name: myrtle
created_at: "2026-12-27T02:31:40+08:00"
closed_at: "2026-12-27T02:49:41+08:00"
generated: {by: claude-code, at: "2026-12-27T02:31:33+08:00"}
---

# An organisation's sources.yml with repositories:, read in place (no links in ~/.config/anfs)

**Needs the person:** 

The person, 2026-12-27: naming matters for keeping context. An organisation's default source
holds `organization.yml` (`name:`, `sources:`, `organizations:`), which every machine reads through
a link, `~/.config/anfs/organizations/<org>.yml`, made by `anfs source pull`. The file was once
`source.yml`, renamed because its key `sources:` read oddly beside the file's name. space.yml, the
similar file that also clones repositories, calls its list `repositories:`.

## Questions

Asked (answered below):

1. **The file is `sources.yml` and its list is `repositories:`,** as space.yml's: each entry one
   repository of the organisation (a source, in the glossary's words). `organization.yml` goes;
   the term organisation stays (the namespace every address starts with). Rec: yes.
2. **Its `organizations:` key** (the other organisations it resolves, with priorities) keeps its
   name for now; a better word is its own question when one is proposed. Rec: yes.
3. **No links in `~/.config/anfs/organizations/`:** config holds what the person declares, and an
   organisation's file is the organisation's, at a fixed place already
   (`~/.local/share/anfs/sources/<org>/anfs/sources.yml`, its default source); readers read it
   there. `~/.config/anfs` is then `anfs.env`, `anfs.local.env`, `columns.yml`, `machine.yml` and
   `tools/`. Rec: yes.

## Steps

1. The readers (about 20 files in kernel and extensions name `organization.yml`) and `anfs source
   pull`; every organisation's default source renamed (anfs, cnfs, lgat, rjayroach, roteoh, rws:
   their `.anfs` repos), no compatibility with the old name (nothing is in production).
2. The glossary and docs; the links removed on this Mac.

**Decided:** (the person, 2026-12-27) closed: what is settled stays (`organization.yml`, its
`sources:` and `organizations:` keys, the links in `~/.config/anfs/organizations/`); none of Q1-4 is
taken.

## Log

### 2026-12-28

- Alias tailor renamed myrtle (pasture Q13's note, filed as walnut, anfs-wzp7s: an alias is never reused): tailor had been given again to anfs-f0rz0, which keeps it, this item being closed and named nowhere by it.

### 2026-12-27

- state: draft → dropped (claude-code)

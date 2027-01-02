---
type: item
id: anfs-w3tnj
title: "Deferred: every repository has one stable id; names like core and stack become labels"
kind: idea
state: draft
unit_id: shqle1y94k
name: shark
created_at: "2026-12-19T16:36:06+08:00"
generated: {by: claude-code, at: "2026-12-19T16:36:05+08:00"}
---

# Deferred: every repository has one stable id; names like core and stack become labels

From the organisation design (anfs-ici0c), the person (2026-12-19): repositories are named three
ways today and the weakest, source aliases (`core`, `stack`), has caused real problems (e.g.
anfs-xyil, the magic `user` alias). wsm's ids (`anfs-dev/runtime`) are better; document stores need a
stable id (their SQLite index is named by it); items already have stable ids (`anfs-7k3q`). So:
every repository gets one stable id, and every name becomes a label.

The model is /etc/fstab's move from device names to `UUID=`: identity by an id that never
changes, readability by `LABEL=` and the `/dev/disk/by-id` / `by-label` links.

- **Identity:** an id generated once, stored in the repo itself (the way space.yml carries `id`),
  never changed; renames, moves between spaces or hosts, and new remotes change nothing.
- **Labels for people:** `core`, `stack`, `anfs-dev/runtime` stay as what you type and see, and
  as directory names; unique on a machine (checked), renamable freely; a tool resolves a label to
  the id and records the id.
- **Tools store ids:** install records and trackers (ppm, psm), agm's guarded repos, dsm's
  indexes, references across stores, the event log. Hand-written config may use labels.
- **Paths stay readable:** clones keep label-named directories; a by-id view (links named by id)
  is for tools.
- **One shape everywhere:** space id, repo id, item id; an item id's prefix is a store's label.
- **Migration:** ids generated for existing repos (one commit each); labels accepted wherever ids
  are, for a window; state rewritten to ids as tools touch it.
- **Edge:** a fork or second clone carries the same id (fine for a per-machine cache; a fork that
  becomes its own repo takes a new id).

## Where the id lives (open, 2026-12-19)

The person accepted the format (the 10-char one space ids use) and paused on where it lives.
Options weighed: a `.anfs/id` file in every repo (travels with clones; forks and templates copy
it, foreign repos cannot carry one, old commits lack it, one commit per repo); the root commit's
hash (free, identical in every clone, works for foreign repos; forks share it, shallow clones lack
it, a history rewrite from the root changes it). Recommendation: the root commit by default, an
optional `.anfs/id` to override, and the machine's registry recording id, remote and label to
catch duplicates and identify shallow clones.

Deferred by the person (2026-12-19) until the id strategy is decided; not urgent. Org step 1 (anfs-49apq) uses `.anfs/id` in document stores only, behind one function, so nothing else depends on it yet.

## The same weakness, seen again (the person and Claude, 2026-12-22)

Discussing anfs-pydub's move of spaces under `~/spaces/<org>/`: what would break is everything that
names a space or a repo by its label or its path instead of an id. Spaces already have generated
ids (anfs-dev's `tkj76y3nfx`), but repo ids are built from labels (`<source>/<space>/<repo>`, e.g.
`lgat/next/docs`, `anfs-dev/docs`), and agm's guarded repos, the ui's `?repo=` links, `dsm
--repo`, agents' briefs and cnfs's instructions use those labels or absolute paths. The person:
references should use the id, with paths relative to the organisation (or the space's id), since
names change. Proposed for when this item is taken up (not decided):
- a reference is `<org>/<space id or relative>/<repo>`; the org is the GitHub owner (with its
  numeric id to notice a rename); a sibling inside a space.yml is named relative to its space;
- paths are never written down: they are asked for (`wsm path <space>`, which exists), so an
  instruction says "run `wsm path cnfs-dev`", not `~/spaces/cnfs/...`;
- labels stay for people to type and read; tools resolve them to ids and store the ids.

The person, 2026-12-22: will ids show up in what the person reads? Answer (Claude): no. Ids live in
files the tools write and read (references in space.yml, agm's settings, the sources files);
prose, reports, briefs and the ui show labels, resolved by the tools. Item ids (`anfs-pydub`) stay
as they are: short, and already what people quote.

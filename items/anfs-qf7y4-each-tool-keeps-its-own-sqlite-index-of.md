---
type: item
id: anfs-qf7y4
title: "Each tool keeps its own SQLite index of its records, as dsm does, if a command gets slow"
kind: idea
state: draft
unit_id: toolkit-api
name: weaver
created_at: "2026-12-24T08:17:21+08:00"
generated: {by: claude-code, at: "2026-12-24T08:17:21+08:00"}
---

# Each tool keeps its own SQLite index of its records, as dsm does, if a command gets slow

The person's idea (2026-12-25), filed for when a command's speed calls for it, not to build now:
since each tool is the one interface to its kind (anfs-860hm), each could keep a SQLite index of
its records and their relations, as dsm does for its store: wsm for the space tree (parents,
sections, repos, the stamp), ppm for installed packages and claims, agm for jobs and leases. The
files stay the truth (a person may edit a space.yml or make a directory by hand at any time); the
index is a cache, rebuilt from them when a file's stamp changes, never the other way.

What to weigh when one is due: the cost a cold cache pays (dsm's rebuild is ~150 s at 20k items);
the schema's version and its rebuild; that only the kind's tool writes it (the ownership check);
and whether `--json` plus jq in one call is already enough (wsm ls --json is 0.6 s for every
space). The benchmark history (anfs-vez6n) says when.

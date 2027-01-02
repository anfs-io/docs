---
type: item
id: anfs-sxirx
title: "End users' repositories and releases: keeping their sources and stores up when a format changes"
kind: idea
state: draft
unit_id: i1bzyccu4i
blocked_by_ids: [anfs-lje1i]
needs: person
tags: [opening-night]
name: locust
created_at: "2026-12-29T14:39:52+08:00"
generated: {by: claude, at: "2026-12-29T14:39:53+08:00"}
---

# End users' repositories and releases: keeping their sources and stores up when a format changes

**Needs the person:** 

A release can change a format that organisations' own repositories hold: dsm's FORMAT (2 to 3,
anfs-gzh5w), a package's package.yml, a space.yml key, a stack or a resource's schema. Today the
anfs sources (kernel, extensions, events, runtime) move in lockstep at release tags (anfs-lje1i,
2026-12-29), but an end user's own sources (rjayroach/anfs, rws's, cnfs's) and their document
stores follow their own main: a host that upgrades to a new release can find its user repositories
in the old format, refused (as dsm refuses a store below FORMAT 3) or silently misread.

The person, 2026-12-29: rjayroach/anfs stays out of the 0.52.0 release; this item settles how end
user repositories keep up.

Questions to settle:
1. What a release must say: every format it changes, in its notes and a machine-readable list
   (chisel's manifest), with the migration that moves a repository forward.
2. Who runs a migration and when: `anfs upgrade` (after the packages, before the services come
   back), `anfs migrate` (its passes), each tool's own (`dsm migrate --to 3`), or the repository's
   owner by hand; on every host that has a clone, or once where the repository is written and
   pushed (another host then pulls a migrated repository).
3. A repository on two hosts at two releases: refused, read-only, or read through the old format.
4. How a user's repository says the format it is in (`.anfs/store.yml format:`, a package's
   `format:`), and what `anfs validate` reports when it is behind.
5. Rollback: a release rolled back on a host whose repositories were migrated.
6. anfs/anfs (anfs-io/.anfs: the organisation anfs's organization.yml, its spaces' space.yml, its
   containers, images and machines): tagged with each release, released on a cadence of its own,
   or not tagged at all. Today it has no tags, so a host off the development branch keeps it where
   its install cloned it (the updater's hold, kernel 5fa31404); 0.52.0 ships it that way (the
   person, 2026-12-29: decided here, later).

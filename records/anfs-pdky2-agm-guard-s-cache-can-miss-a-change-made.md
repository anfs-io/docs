---
type: item
id: anfs-pdky2
title: "agm guard's cache can miss a change made while it is rebuilt (nurse's race)"
kind: bug
state: draft
unit_id: 4oxn1ouk65
name: journey
created_at: "2026-12-31T14:57:24+08:00"
generated: {by: claude, at: "2026-12-31T14:57:25+08:00"}
---

# agm guard's cache can miss a change made while it is rebuilt (nurse's race)

## Why

nurse (anfs-nwl8r, kernel 2d586724) found dsm's stores cache stamped with the time it was written, so a change made while it was being built stayed hidden; fixed by stamping the time the scan began (`touch -r`). agm guard.sh's `_ag_fresh` has the same pattern and likely the same race: a repository added to a space while the guard's cache is rebuilt could go unguarded until the next change.

## Fix

The same fix (stamp at the scan's start), with a test that changes a space.yml during the rebuild.

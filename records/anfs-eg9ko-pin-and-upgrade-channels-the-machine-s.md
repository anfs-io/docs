---
type: item
id: anfs-eg9ko
title: "Pin and upgrade: channels, the machine's pins, anfs upgrade, and the ui's automatic-upgrade switch"
kind: plan
state: draft
unit_id: shqle1y94k
needs: person
tags: [fleet, security, opening-night]
name: valve
created_at: "2026-12-22T04:07:22+08:00"
generated: {by: claude-code, at: "2026-12-22T04:06:52+08:00"}
---

# Pin and upgrade: channels, the machine's pins, anfs upgrade, and the ui's automatic-upgrade switch

**Needs the person:** 
The person, 2026-12-22: the tap ships the tool with its sources (anfs-io.yml: core, stack); how
does a machine stay on a release instead of main (latest, sometimes broken), move to the next
release, and upgrade itself over time, as macOS does (the ui's logo menu: automatic upgrades on or
off, install now)? Check the requirement is covered.

## What exists

- `ref:` on a source (`anfs src set-ref core v0.50.0`; `src update` checks the tag out): pinning
  works today, by hand.
- vrm's releases are lockstep: one version, one tag per repo (`v0.50.0`), every package in it at
  that version. A checkout is one commit, so a pin is per repo, not per tool.
- anfs-lje1i (deferred): two channels, edge (main) and stable (the last release); hosts other than
  this Mac follow stable. anfs-dd5r: self-syncing hosts sync to it.
- The tap's formula installs distro/ at a release's tag; `ppm install` checks `meta.anfs.min`.

## Gaps

1. Where a pin lives in the new layout (anfs-pydub): a machine's choice, so in the machine's file
   (`~/.config/anfs/priorities.yml`), never in the org's linked declaration. apt's preferences hold
   both a version pin and a priority: the file holds `ref` and `priority` per repo.
2. A channel that moves: `stable` must name the newest release without anyone editing a pin. A
   moved tag is not refetched by git; a branch is. Proposed: vrm's record step fast-forwards a
   `stable` branch to the release's commit; a machine on stable follows `ref: stable`; `edge` is
   main. A fixed tag stays possible (`ref: v0.51.0`, held).
3. Defaults: the shipped `anfs-io.yml` declares the default channel, stable; a developer's machine
   pins core and stack to main (edge) in its priorities file.
4. One upgrade command: `anfs upgrade` = sources on their channel to the new commit, `ppm upgrade`
   of what is installed, the migrations (wsm, dsm), the containers whose image changed restarted
   (the ui), and `brew upgrade anfs` so distro/ and the sources agree (the same release). It
   records the previous commit per repo: `anfs upgrade --rollback`.
5. Automatic upgrades: a machine setting `upgrade: auto | notify | off` (default notify). A check
   on a timer (anfsd, or launchd/systemd) looks for a new commit on the channel: notify publishes
   an event (the ui's logo shows a dot; the menu has "Install now" and the automatic switch);
   auto runs `anfs upgrade` at a quiet moment (no agent running, no dirty checkout in the way),
   and reports what it did. Failure: stop, roll back, say so.
6. Holding one tool back while the rest moves (apt's hold) is not possible with one checkout per
   repo (packages are linked from it). Proposed: not offered; hold the repo instead.

## Questions

1. The machine's file holds pins (`ref`) and priorities: keep the name `priorities.yml`, or
   `pins.yml` (apt calls both pinning)?
2. `stable` as a branch vrm moves at each release (not a moved tag)?
3. Default for most machines: stable, `upgrade: notify`; this Mac: edge?
4. `anfs upgrade` doing all of item 4, `brew upgrade anfs` included, with a rollback?
5. Automatic upgrades through anfsd's timer and a bus event the ui shows (the logo menu), auto
   off by default?
6. No per-tool hold: agreed?

Relates: anfs-lje1i (channels, deferred), anfs-dd5r, anfs-s1gc3 (vrm), anfs-bj4pp (the tap),
anfs-pydub (the sources files).

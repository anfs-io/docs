---
type: item
id: anfs-0mi2s
title: "BP1 pulls rws/anfs unattended: watch the updater with it unpullable, then the GitHub App"
kind: task
state: draft
unit_id: 4s0uotm6r0
blocked_by_ids: [anfs-bjxsp]
needs: person
tags: [security]
name: yoga
created_at: "2026-12-29T18:06:01+08:00"
generated: {by: claude, at: "2026-12-29T18:06:01+08:00"}
---

# BP1 pulls rws/anfs unattended: watch the updater with it unpullable, then the GitHub App

**Needs the person:** 

## Goal

BP1 (172.31.1.11, rws's backplane) pulls rws/anfs unattended. Today it has no GitHub credential of its own: rws/anfs (`git@github.com:rws-io/anfs`, private) was cloned through the person's forwarded agent (`ssh -A`, 2026-12-29), so the updater cannot pull it. anfs's own sources are public over https and are fine.

## First: watch the updater with one source it cannot pull

The person (2026-12-29): before any credential, see what the updater does tonight (install=tonight, the 03:00 window) when one of its sources is not pullable: does it skip rws/anfs and go on, say so in `anfs updates show` and the notification, or fail the whole run? Record what happened here (its run's log: the updater's runs under `~/.local/state/anfs-updater/runs/`, `anfs updates show`, `journalctl --user -u anfs-updates`), and file a bug if one unpullable source stops the rest or goes unsaid.

## Then: the credential, with the GitHub App

Under anfs-bjxsp (an app per organisation: automation never acts as the person), BP1 pulls rws's private repos with rws's GitHub App's installation token, not the person's key. The interim choices if the app is not ready: a read-only deploy key on rws-io/anfs (generated on BP1, its .pub added under the repo's Deploy keys), or `gh auth login` on BP1. The person does this (their credentials), probably 2026-12-30.

## Done when

The updater's run on BP1 pulls rws/anfs unattended, through the app's token (or an interim key, named here), and the run's result is recorded.

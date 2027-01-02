---
type: item
id: anfs-uue6h
title: "Web Push keys on this computer: the VAPID pair in the secrets manager and ANFS_SECRETS_CMD"
kind: task
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-mhofg]
needs: person
tags: [fleet, security]
name: orbit
created_at: "2026-12-27T11:45:35+08:00"
generated: {by: claude-code, at: "2026-12-27T11:45:27+08:00"}
---

# Web Push keys on this computer: the VAPID pair in the secrets manager and ANFS_SECRETS_CMD

From [pocket](anfs-mhofg-evaluate-the-phone-with-anfs-shortcuts.md) Q1 (**Decided:** the person,
2026-12-27: the push keys are the person's step, in their secrets manager). Push is built but off
on this computer: `anfs notify show` reports no VAPID key, because `ANFS_SECRETS_CMD` is unset.

**Needs the person:** the steps of the kernel guide `docs/guides/dashboard-app.md`, "Once per
computer: the key pair" (your hands: secrets are involved; no agent generates or handles the keys):

1. Make the pair with the guide's openssl lines (they print two lines and write nothing to disk).
2. Put both values in your secrets manager as `ANFS_NOTIFY_VAPID_PRIVATE_KEY` and
   `ANFS_NOTIFY_VAPID_PUBLIC_KEY` (`vsm secret add <NAME>`, which asks without showing the value).
3. `anfs config set ANFS_SECRETS_CMD=fnox`, after checking `fnox get ANFS_NOTIFY_VAPID_PUBLIC_KEY`
   prints it from your home directory (anfsd runs `anfs notify` from there). Optionally
   `anfs config set ANFS_NOTIFY_VAPID_SUBJECT=mailto:<you>` (default `https://anfs.io`).
4. `anfs notify show` says `Web push: ready`.

Then an agent adds pocket's `anfsd` rules (`message.sent`, `approval.requested`) to this space's
`space.yml` and sets `ANFS_UI_WRITERS`; you tap **Notify me here** on the phone, and `anfs bus
test` tries the whole path.

Done when `anfs notify show` says `Web push: ready` on this computer. Part of fleet: a computer's
keys are its state, so each new host repeats this (or fleet's install flow carries it).

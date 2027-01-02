---
type: item
id: anfs-tb0df
title: "Deferred: from the addressing review: trust, organisations off GitHub, cross-org delegation, knobs"
kind: idea
state: draft
unit_id: v2w88ouq21
blocked_by_ids: [anfs-25m4x]
tags: [security, opening-night]
name: taco
created_at: "2026-12-22T12:00:45+08:00"
generated: {by: claude-code, at: "2026-12-22T12:00:20+08:00"}
---

# Deferred: from the addressing review: trust, organisations off GitHub, cross-org delegation, knobs

From Claude's review of the addressing design (2026-12-22); the person: important, not urgent,
after anfs-y7ii0 and anfs-unabz.

1. Trust: `anfs organization add` means running that organisation's install scripts.
   `resolve: explicit` protects names, not code. Signed tags or commits, or a review before the
   first install, before anfs is offered outside the team.
2. Organisations off GitHub: a source may have a URL, an organisation's `origin` is a GitHub
   organisation; an organisation whose `.anfs` is on GitLab or a private forge cannot be added. Allow
   a URL there, deliberately.
3. Cross-organisation delegation (a firm and its clients: anfs-pydub, anfs-rrwzu): undesigned; the
   next real design pressure.
4. The knobs (three layers, priority, resolve, clone, ref, ui): each justified, about the limit;
   add none without a use case that forces it.

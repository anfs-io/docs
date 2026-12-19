---
type: item
id: anfs-zil8n
title: "Org step 4: the register: notices with RACI, in force, responses through Q&A"
kind: plan
state: ready
unit: chorus
after: [anfs-ivt4w]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T17:13:35+08:00"}
---

# Org step 4: the register: notices with RACI, in force, responses through Q&A

Design: anfs-ici0c ("Announcements instead of promotion", "The register", "Where the register
lives"). `chorus notice publish` writes a self-contained notice (what, summary, pointer to the
canonical document, audience, RACI: Responsible / Accountable / Consulted / Informed spaces,
optional comment period, supersedes, expiry) to the register resolved for the publishing space
(role lookup, step 1), then an event on the bus. Statuses per addressed space (pending,
acknowledged, commented, acting, done); Consulted respond through Q&A (anfs-nvjor); Responsible
act by an item linked to the notice. Views: the register (chronological) and in force (current,
visible to a space). Who may publish: the default from anfs-ici0c (anyone may inform; naming
Responsible or Consulted needs authority or a policy grant). The ui: a Register page (list), a
notice page with its RACI statuses, the answer panel reused.

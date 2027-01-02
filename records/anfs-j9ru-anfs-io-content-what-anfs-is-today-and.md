---
type: item
id: anfs-j9ru
title: "anfs.io content: what anfs is today, and how to install it"
kind: plan
state: ready
unit_id: iqcl717dw4
created_at: "2026-12-16T08:21:50+08:00"
generated: {by: claude-code, at: "2026-12-16T08:21:50+08:00"}
needs: person
tags: [opening-night]
name: twilight
---

# anfs.io content: what anfs is today, and how to install it

## Spec

The site (last commit 2026-03-04) still tells the early story: "ANS", primitives, a CRM primitive, CNFS dogfooding. Rewrite it for the toolkit as it is:

- **Landing**: one sentence of what anfs is (from dotfiles to deployment: sources, and one tool per kind of thing), the install line (`curl -fsSL https://get.anfs.io | bash`, with the telemetry note), and three things it does that a person can try in five minutes (a package, a container, a VM).
- **The tools**: ppm, pcm, pmm, psm, wsm, the stack and the sources model, each a short page drawn from core's AGENTS.md and READMEs (link to the repos for the rest; no second copy of the reference).
- **Agents**: agm, dsm and the bus (a project's work in a docs repo, the ui), as the layer for running agents; the layer stack (ANFS, then Roteoh, RWS, LGAT) only if the person wants it public.
- Drop what is not built (lead capture, the dogfood dashboard, the contributor portal): they are ideas here (anfs-z8v5, anfs-oqlu), not pages.
- Style: the ux-design skill's checklist; light and dark; readable on the phone.

**Needs the person:** the one-sentence pitch and whether the layer stack is public. Draft both for review.

Done when every page describes something that exists, and a reviewer can install from the landing page alone.

- 2026-12-17, the person, for the site's message: "Agent Native Full Stack: it provides and facilitates a chorus of machines singing in unison to GSD." (its vocabulary, since dropped: anfs-yrz1)

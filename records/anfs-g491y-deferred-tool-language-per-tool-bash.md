---
type: item
id: anfs-g491y
title: "Deferred: tool language per tool (bash, Ruby, Rust) for an open-source release"
kind: idea
state: draft
unit_id: 1pu9rakntj
tags: [opening-night]
name: vetch
created_at: "2026-12-19T17:22:41+08:00"
generated: {by: claude-code, at: "2026-12-19T17:22:40+08:00"}
---

# Deferred: tool language per tool (bash, Ruby, Rust) for an open-source release

Deferred by the person (2026-12-19) to when and if anfs is released as open source, when it runs on
other people's machines. Where it stood: about 62k lines of bash (core/anfs 22.4k; ppm, pcm, wsm,
pmm 24.8k; `chorus` 9.2k; cim 6.3k) and 17.6k of Ruby (the ui 13.7k, `chorus`'s ui plugin 3.9k). The
view then: no big-bang rewrite; the bootstrap stays bash (it runs before any runtime); data-heavy
tools to Ruby, starting with the records library (anfs's default language, shared with the ui);
Rust only where a static binary or raw speed is needed; any rewrite keeps the sourced extension
points (`~/.local/lib/<tool>.d/`) or replaces them. Measure per tool first (bugs from bash, speed,
test friction).

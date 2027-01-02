---
type: item
id: anfs-dximz
title: "Every machine brings anfs/gitleaks, so its pre-commit piece runs everywhere"
kind: task
state: done
unit_id: 9s74kxc69o
name: bunting
created_at: "2026-12-30T18:23:18+08:00"
closed_at: "2026-12-30T18:36:14+08:00"
generated: {by: claude, at: "2026-12-30T18:23:19+08:00"}
---

# Every machine brings anfs/gitleaks, so its pre-commit piece runs everywhere

## Why

squash (anfs-vjo8e) put gitleaks in the pre-commit hook as anfs/gitleaks's own piece of core's hook runner (`anfs.d/gitleaks/hooks/pre-commit`, extensions 18b5405): core cannot run it or depend on anfs/gitleaks (core's layer depends on core only, and core never names a stack package: core AGENTS.md, "Layering"). So a machine scans its commits only where anfs/gitleaks is installed. The person asked for gitleaks in every repository's pre-commit hook (2026-12-30).

**Needs the person:** which package brings anfs/gitleaks to every machine. (a) anfs/git depends on anfs/gitleaks (both common; anfs/git is in both onboard profiles, so every machine; it pulls anfs/mise in, which gitleaks needs; anfs/git's onboard tests to check). (b) kernel's onboard-full and onboard-minimal stacks list anfs/gitleaks. (c) leave it to each machine. Rec: a.

On this machine anfs/gitleaks is installed, but its new link (`~/.local/lib/anfs.d/gitleaks`) is made only by `ppm install anfs/gitleaks`, which turns the scan on for every repository here: the person's go (it changes every commit on the machine).

**Decided:** (the person, 2026-12-30) Q1 a: anfs/git depends on anfs/gitleaks, so every machine with git anfs's way gets the scan ("then everybody gets it"), this Mac on its next install.

## Log

### 2026-12-30

- state: draft → done (claude): built: extensions 963ea87
- Done: anfs/git depends on gitleaks (extensions 963ea87, merged, not pushed); this Mac reinstalled anfs/git and anfs/gitleaks: the pre-commit scan is live here; this commit went through it.

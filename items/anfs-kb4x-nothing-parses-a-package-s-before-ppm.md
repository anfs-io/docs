---
type: item
id: anfs-kb4x
title: "Nothing parses a package's `package.yml` before ppm does"
kind: idea
state: draft
unit: ppm
alias: [ballot]
created: 2026-12-11
---

# Nothing parses a package's `package.yml` before ppm does

**Nothing parses a package's `package.yml` before ppm does**: `chorus` 0.1.0 shipped one that was
not YAML (`cd12759`). A check in stack's tests or the validator (dev-process Thread 2).

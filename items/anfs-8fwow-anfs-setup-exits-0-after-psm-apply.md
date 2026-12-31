---
type: item
id: anfs-8fwow
title: "anfs setup exits 0 after psm apply reports failures; install.sh then says complete"
kind: bug
state: draft
unit_id: docs-cleanup
name: rampart
created_at: "2027-01-01T00:30:35+08:00"
generated: {by: claude, at: "2027-01-01T00:30:35+08:00"}
---

# anfs setup exits 0 after psm apply reports failures; install.sh then says complete

## What (found fixing report 9b14d9a3, kernel 349a9c1e; the epic anfs-az85u)

On a new host, `anfs setup --dev` printed "psm apply reported failures" and still exited 0, so install.sh said "Installation complete". A step that fails makes setup exit non-zero, and install.sh names the failed step and the command that finishes it (`anfs setup --dev`), never "complete".

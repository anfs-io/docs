---
type: item
id: anfs-8fwow
title: "anfs setup exits 0 after psm apply reports failures; install.sh then says complete"
kind: bug
state: done
unit_id: docs-cleanup
name: rampart
created_at: "2027-01-01T00:30:35+08:00"
closed_at: "2027-01-01T10:25:30+08:00"
generated: {by: claude, at: "2027-01-01T00:30:35+08:00"}
---

# anfs setup exits 0 after psm apply reports failures; install.sh then says complete

## What (found fixing report 9b14d9a3, kernel 349a9c1e; the epic anfs-az85u)

On a new host, `anfs setup --dev` printed "psm apply reported failures" and still exited 0, so install.sh said "Installation complete". A step that fails makes setup exit non-zero, and install.sh names the failed step and the command that finishes it (`anfs setup --dev`), never "complete".

## Log

### 2027-01-01

- state: draft → done (claude)
- goblin (kernel d284723f, job goblin-open): ppm install fails when a callback fails (ppm_callback_run returns 1, the run exits 1); psm's callback returns 1 when psm apply fails; setup's toolkit step names the stm/ppm install that failed; install.sh on setup's failure says 'Installation not complete', setup's exit, the command that finishes it (the clone's anfs setup --dev --door <door> ...), writes no rc line and opens no ui. Tests: setup.bats, install-brew.bats, ppm callbacks.bats, psm skills.bats (each a new test, failing before).

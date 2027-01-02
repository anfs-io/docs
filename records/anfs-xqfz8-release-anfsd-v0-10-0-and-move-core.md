---
type: item
id: anfs-xqfz8
title: "Release anfsd v0.10.0 and move core/anfsd's pin; then anfs-dev's notify: person rules"
kind: task
state: draft
unit_id: 4oxn1ouk65
needs: person
name: lamp
created_at: "2026-12-20T09:55:08+08:00"
---

# Release anfsd v0.10.0 and move core/anfsd's pin; then anfs-dev's notify: person rules

From anfs-hgiui step 3 (2026-12-20). runtime@a36c097 is anfsd v0.10.0: `notify: person` rules,
delivery through core's `anfs notify`, the hub tells of every host's (anfs-9i7j). It includes
v0.7.0 to v0.9.0, none tagged (anfs-jk4ju waits on the same tag). core@d31b454 (anfs 0.49.0,
anfsd 0.12.0) and stack@ce83b4a (`chorus` 0.36.0) are merged on local main and work with the
pinned v0.6.1 meanwhile; core/anfsd's README already says "from anfsd v0.10.0".

**Needs the person:** push, in this order: core main, stack main, runtime main, then tag
runtime v0.10.0 and let its release workflow build the assets. Then, in core:
`packages/anfsd/tests/pins --print`, `version: v0.10.0` and its sums in pins.yml, core/anfsd's
version bumped (an agent can do this once the release exists). On each host, `ppm upgrade`
reinstalls `stack/chorus`, whose post_install removes the old `chorus-notify` service (loaded on
this Mac: until then it restarts into a `chorus notify` that no longer exists).

Until a space adds rules, nothing notifies: the old defaults (anfsd: approval.requested,
run.resolved; `chorus-notify`: report.filed, report.closed, site.failed) are gone (decision 8).
Q1 asks which anfs-dev turns on; then its space.yml gets the rules (wsm validate, then `anfs bus
notify-test`). 

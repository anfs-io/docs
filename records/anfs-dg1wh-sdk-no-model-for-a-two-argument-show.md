---
type: item
id: anfs-dg1wh
title: "sdk: no model for a two-argument show; create's params left out; errors.message on a non-attribute"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: jackdaw
created_at: "2026-12-30T19:29:21+08:00"
closed_at: "2026-12-30T23:14:34+08:00"
generated: {by: claude, at: "2026-12-30T19:29:25+08:00"}
---

# sdk: no model for a two-argument show; create's params left out; errors.message on a non-attribute

## Why

rws/technical (report 82a2ab9a, 2026-12-30), building rws-io/console on ctm; neither blocks them.

1. The model generator makes no model for a noun whose show takes two arguments (`ctm instance show <tenant> <name>`) or that has no show, and leaves out create's own params: those are written by hand.
2. anfs-model: `errors.message` raises NoMethodError when the refused field is not an attribute of the model.

Each fixed with a test; after sagebrush-q5 (the SDK's Store object) lands in anfs-model.

## Log

### 2026-12-30

- state: draft → done (claude)
- Fixed, each with its test (job jackdaw-fix). sdk: the model generator makes a model of a two-argument show (its last argument the key, one before it a parent kept as scope), of a noun with no show (found by its list, no Anfs:: alias), and takes create's own params as attributes; refusals (Anfs::Model::Refusal): a field that is no attribute goes on base with the field named, no code is invalid; SENSITIVE (as WRITE_IF) and SDK.mask, secret attributes masked; NotFound (66) and NoStore (68), find raises RecordNotFound and StoreNotReachable. kernel: core's ANFS_EX_NOTFOUND 66 and ANFS_EX_NOSTORE 68 (log.sh, AGENTS.md, rpc.discover's errors), dsm and wim use them; the ui's SDK and models vendored again. The other tools' not found: anfs-2080u.
- Joined by cnfs (report d12e0294, 2026-12-30), none blocking: (3) anfs-model's refuse (persistence.rb:134, quire/persistence.rb:63) calls error.field_code.empty? and RemoteError#field_code is nil for a refusal with a field but no code: NoMethodError; (4) the SDK has no table of x-anfs-sensitive params (as it has WRITE_IF), so a consumer can't mask without a lookup per method; (5) not found and no store have no error code of their own (exit 1 both), so a page can't tell them from other failures.

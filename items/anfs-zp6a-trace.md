---
type: item
id: anfs-zp6a
title: "vsm secret trace"
kind: plan
state: draft
unit: vsm
tags: [fleet]
alias: [juice, vsm/06]
created: 2026-12-12
objective: "When a command gets a value the person didn't expect, one command walks the chain (wrapper, name, file, reference, account, item, what the command received, the cache) and shows where it went another way, without ever showing a value"
v1_status: "draft 2026-12-12 (asked by the person); not a blocker for anything else (tsm, cli, setup go ahead without it)"
---

# Plan 06: vsm secret trace

The person, 2026-12-12: "what if I want to check the values that are actually being set by the
wrapped commands … say I expect the anthropic key to be some value but it's some other value". The
backend (op, bw) is a conduit, vsm manages credentials, fnox does the wrapping: today each link is
checked by hand with its own tool (`type pi`, the wraps file, `fnox list --sources`, the values
file, `imports.d/vsm.toml`, `op`, the daemon), and the value itself can never be printed.

The missing piece is recognising a value without showing it: its length, a short hash, and a
vendor's public prefix. That alone would have caught 2026-12-12's Anthropic key, stored with
`ANTHROPIC_API_KEY=` in front (prefix `ANTHROPIC_API…`, not `sk-ant-`).

## The command

`vsm secret trace NAME --for CMD [--dir PATH] [--expect -] [--json]`

```
STEP        RESULT
wrapper     pi is wrapped (stack/pi declares ANTHROPIC_API_KEY)
name        ANTHROPIC_API_KEY (no PI__ANTHROPIC_API_KEY at this scope or nearer)
file        ~/.config/fnox/secrets.toml (yours; no project scope here)
reference   op://rjayroach-dev/Anthropic/credential, provider personal
account     personal → my.1password.com (signed in)
item        Anthropic in rjayroach-dev, field credential, updated 2026-12-12
received    108 chars, prefix sk-ant-api03, sha256 3f9a1c2e
cache       served from fnox's cache, fetched 2h ago (ttl 8h)
```

- **`received` is what the command really gets:** the real wrapper runs (`_fnox_wrap_run` with the
  command's own wrap, in `--dir`'s directory), with the command swapped for a stub that only
  fingerprints the variable it is given. Same path, so it can't disagree with what pi gets.
- **Fingerprint:** length; sha256's first 8 hex; the prefix only when it matches a known public
  form (`sk-ant-api03`, `sk-ant-oat01`, `nvapi-`, `ghp_`, `github_pat_`, `sk-proj-`, …, a table in
  vsm), else none; a warning when the value has whitespace, quotes or a `NAME=` in front.
- **`--expect -`** reads the expected value on stdin (never argv), compares hashes: `match` or
  `differs`, and when it differs, which step is the likely cause (a different name, a project's
  file winning, another account, another item, a stale cache).
- **cache:** whether fnox's daemon served it and its age (`fnox --if-missing error daemon status
  --verbose`: the wrapper's daemon, secrets/03's finding), with `fnox daemon clear` as the fix for
  a stale value.
- Each step that fails stops the walk with its fix (not wrapped: no package declares it; no
  resource; account not signed in; item missing).

## Who owns what

- **stack/fnox**: running the wrapper with a fingerprinting stub (`fnox_trace <cmd> <VAR>`, a shell
  function beside `fnox_wrap`, or a small script); it knows the wrapping. Prints only fingerprints.
- **vsm**: `secret trace`, the steps around it (file, reference, account, item via the plugin's
  `ref_parse` and `item_list`), the presentation, `--expect`. Works for any backend (Bitwarden
  later) with no new plugin function.

## Tests

stack/fnox: the fingerprint of a wrapped command with a plain-value secret (length, hash, prefix,
the `NAME=` warning), a project scope winning, a `CMD__` name winning; never the value in output
or a trace log. stack/vsm with the fake plugin: each step, each stop with its fix, `--expect`
match and differs, `--json`. Only `timeout 400 bats packages/{fnox,vsm,op}/tests </dev/null`.

## Open questions

1. Is a short hash safe to show? (8 hex of sha256 of a high-entropy key: yes; a short password:
   no.) Show the hash only for values of 20+ characters?
2. `trace` without `--for`: every command that reads NAME, one walk each?

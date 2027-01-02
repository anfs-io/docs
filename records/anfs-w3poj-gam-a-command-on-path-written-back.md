---
type: item
id: anfs-w3poj
title: "gam: a command on PATH, written-back credentials kept, profiles (roteoh's GAM7 eval)"
kind: bug
state: draft
unit_id: dzgujhsh3o
tags: [fleet]
name: keystone
created_at: "2026-12-30T11:35:08+08:00"
generated: {by: claude, at: "2026-12-30T11:35:09+08:00"}
---

# gam: a command on PATH, written-back credentials kept, profiles (roteoh's GAM7 eval)

## Why

roteoh/technical's evaluation of GAM7 against `extensions/packages/gam` (0.1.4) found six gaps and three more (note 834b836c; the findings: roteoh/technical's store, `rote-vo7y` findings, W1-W6 and rec 5). Roteoh's Google Workspace runs by gam after fleet (the person); these come before that.

## The gaps (rote-vo7y W1-W6)

1. **W1** The wrapper is a shell function (`~/.config/sh/20-tools/gam7.sh`): scripts, mise tasks and cron run the bare `gam` and fall back to files that are, by design, not there. Wanted: a command on PATH.
2. **W2** GAM writes credentials back (`oauth2.txt` on `oauth create`/`update`; `oauth2service.json` on `update serviceaccount`, `create`/`rotate sakey`, `create`/`use project`); under injection they land in the temp dir and are lost, and `rotate sakey` locks GAM out. Wanted: those commands detected and their written files handed back to the secrets manager (or refused under injection, saying how).
3. **W3** It needs all three references or falls back silently to plaintext files. Wanted: only what a call needs, and no fallback to files.
4. **W4** One credential set, all scopes. Wanted: profiles (a read-only one for agents: its own `gam.cfg` section and `config_dir`, `GAMCFGSECTION`).
5. **W5** Its traps are INT and TERM only, set on the caller's shell then reset to defaults, clobbering the caller's and missing EXIT. Gone with W1's command.
6. **W6** `op read` needs a signed-in desktop session: no Debian host or cron. Wanted: whatever sardine (anfs-ftkl4) gives an organisation's secrets on a node; not a 1Password service account by hand.
7. Also: mise `version = "latest"` (GAM releases every few days: pin it); the README's post-install runs a full-scope `check serviceaccount`; `mise_fix_gam7` works around a uvx symlink bug not rechecked.

When: the Plan comes when Roteoh's gam work starts (after fleet), its secrets through sardine.

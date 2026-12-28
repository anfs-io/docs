---
type: item
id: anfs-1sw5
title: "simplify, or keep flexible (a review)"
kind: plan
state: draft
unit: secrets
tags: [fleet]
alias: [polo, secrets/04]
created: 2026-12-12
objective: "A sanity check, with real use behind it, on whether the fnox config chain is simplified (a static config, fewer generated files) or kept flexible as built"
v1_status: "draft 2026-12-12 (asked by the person); consider only after Bitwarden (vsm/05), tsm and remote-agents (herdr) are built and in use"
---

# Plan 04: simplify, or keep flexible (a review)

The person, 2026-12-12: vsm has taken over most of the scene (backends as plugins on the source
side, fnox as the drain), so is the rest ceremony? If vsm generated `secrets.toml` and
`imports.d/vsm.toml`, and the user added their own secrets in a custom file, the generated
`config.toml` could be a static list of known files. Not now: a check once Bitwarden, tsm and
herdr have exercised the chain, so the decision rests on use, not on guesses.

## As built (secrets 01–03, vsm 01–04)

| File | Owner | What |
| --- | --- | --- |
| `<source>/packages/fnox/.../secrets.toml` → `~/.config/fnox/secrets.toml` | the person (vsm edits lines) | the secrets: names, references, providers |
| `$XDG_STATE_HOME/fnox/imports.d/vsm.toml` | vsm, generated | providers, one per account, cache settings |
| `$XDG_STATE_HOME/fnox/config.toml` | stack/fnox, generated at shell start | imports `~/.config/fnox/*.toml` and `imports.d/*.toml` (first import wins) |
| `$XDG_STATE_HOME/fnox/wraps` | stack/fnox, generated after ppm runs | commands and their variables, from `meta.fnox.wrap` |
| `~/.config/fnox/config.toml` | stack/fnox, shipped | daemon settings |

## The options

1. **Keep as built.** Any package or source may drop a fnox file in; order is alphabetical.
2. **Static config, `secrets.toml` stays the person's** (recommended going in): stack/fnox ships a
   config with a fixed import list: `secrets.toml`, vsm's providers file, and an optional
   `~/.config/fnox/local.toml` the person owns for anything else. No generation at shell start;
   order fixed.
3. **Static config, vsm generates `secrets.toml` too** from its own YAML: the person never edits
   fnox's format; hand-written extras go in `local.toml`.

## What's lost with 2 or 3

- **Drop-ins**: a package or another source adding its own fnox file (today only rjayroach/tailscale,
  which the tsm rewrite removes). Check what Bitwarden, tsm and herdr ended up needing.
- **With 3 only**: writing fnox's own format in the committed file. Whatever vsm's YAML doesn't model
  (other provider types: age, keychain, plain; profiles; another `env` mode) goes to `local.toml`. A
  second format to maintain, for a small gain (`vsm secret add` and `vsm item mv` already edit
  `secrets.toml` in place).
- **The custom file must not be stack's `config.toml` overridden by layering**: a whole-file
  replace would copy stack's imports and daemon settings and stop receiving stack's changes. Hence
  a separate, optional `local.toml`.
- **fnox without vsm** has no providers either way (already true since secrets/03); with 3 it has
  no secrets either.

## Facts to check first

1. Does fnox 1.52 (or the version then) fail on an import that doesn't exist? A fresh machine has
   none of the three files. If it fails, a static list needs fnox to tolerate it, or generation stays.
2. Does fnox expand `~` or `$XDG_STATE_HOME` in import paths? If not, a static file can't name
   vsm's providers file portably (vsm could write it at a fixed path relative to the config).

## The review, when it comes

Look at what Bitwarden, tsm and herdr used: did anything drop a fnox file in, did anyone need fnox
features vsm doesn't model, did the alphabetical order ever bite. Then pick 1, 2 or 3 with the
person and write the build plan.

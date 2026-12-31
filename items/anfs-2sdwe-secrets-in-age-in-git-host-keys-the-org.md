---
type: item
id: anfs-2sdwe
title: "Secrets in age-in-git: host keys, the org's secrets.toml, anfs secret, agents' wraps"
kind: task
state: draft
unit_id: platform
name: market
created_at: "2026-12-31T15:16:59+08:00"
epic_id: anfs-az85u
generated: {by: claude, at: "2026-12-31T15:17:00+08:00"}
---

# Secrets in age-in-git: host keys, the org's secrets.toml, anfs secret, agents' wraps

## What (sardine anfs-ftkl4, Q1-Q4 and Q10 decided; the epic anfs-az85u)

Agents' secrets without 1Password: age-in-git.
1. An `age` package (age, age-keygen) and `vsm key create`: this host's age key, once, a 0600 file in the paths register's place; `vsm key show` prints the public key only.
2. The organisation's `secrets/secrets.toml` in its `.anfs`: a fnox config, the age provider, the hosts' public keys as readers, values inline as ciphertext.
3. The contract: `anfs secret get <org>/<name>`, `anfs secret exec <names> -- <cmd>`, `anfs secret set <org>/<name>` (the value from the terminal or stdin, never an argument, encrypted to the readers), `anfs secret reader add|remove <org> <host-or-pubkey>` (re-encrypts); exits 0, 1 not found, 69 unavailable, 77 locked, 64 usage; a bare name is the person's own file; never a prompt, never a hang (a timeout).
4. fnox's wraps for opencode and claude read the organisation's file through the contract (after newt anfs-ecylx lands: its bounded, non-interactive resolve stays).
5. For setup and join (the epic's pieces 2 and 3 wire it): one call each, "make this host's key and the organisation's empty file" and "add this host as a reader".

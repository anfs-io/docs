---
type: item
id: anfs-qopfp
title: "Agents ssh to fleet hosts with their own key and a narrow account, not the person's 1Password"
kind: plan
state: draft
needs: person
tags: [fleet, security]
name: sailor
created_at: "2026-12-26T08:03:02+08:00"
generated: {by: claude-code, at: "2026-12-26T08:03:02+08:00"}
---

# Agents ssh to fleet hosts with their own key and a narrow account, not the person's 1Password

The person (2026-12-26): agents must be able to ssh to any host in the fleet without a password
or a prompt. Today every ssh goes through 1Password's agent (`~/.ssh/config.d/99-op.conf`) with
the person's own key: it prompts, needs 1Password unlocked, and makes an agent act as the person,
against anfs-bjxsp's first decision (automation never uses the person's account).

## Proposal

- **Automation gets its own ssh identity**, as it gets a GitHub App for git (anfs-bjxsp,
  anfs-4tfzx): one key per controlling machine (this Mac, later the dev VM), outside 1Password.
  macOS: a passphrase in the login keychain (`ssh-add --apple-use-keychain`); headless Linux: a
  `0600` file, the TPM later (records/ip0qz2bvxy-push-credentials.md's per-platform table).
- **A narrow account on each fleet host** (`anfs`, say) that holds those public keys, with the sudo
  rules its jobs need and no more; written when a host is made (pmm's `user_data`, the fleet's
  nodes kind in `<org>/.anfs`, anfs-e1qgw), revoked by removing one key.
- **Only agents use it.** The harness's adapter (stack/claude, as anfs-4tfzx's `fgm env`) points
  agents' ssh at the automation key and account for the fleet's hosts (an ssh config `Match` on
  an environment variable, or `-F` with a fleet config); the person's own ssh keeps 1Password.
- **Alternative: Tailscale SSH** on the Linux hosts, keyless, granted by the tailnet policy. It
  cannot tell an agent from the person on the same Mac (one tailnet identity), so it fits the
  person's own access better than automation's.
- **Permission is separate from capability.** The person's AGENTS.md makes acting on other hosts
  tier 3 (a go each time); being able to ssh does not change that, unless the person narrows the
  rule for fleet hosts.

**Needs the person:**

1. Automation's own ssh key per controlling machine and a narrow account on each fleet host, used
   only by agents through the harness; the person's ssh stays on 1Password. Rec: yes.
2. The account's name and its sudo rules: `anfs`, with only the commands the fleet's jobs run.
   Rec: yes.
3. Whether to narrow the tier-3 rule for fleet hosts (reads, say, as tier 1), or keep a go for
   each. Rec: keep the go until the account exists, then decide.

**Decided:** (the person, 2026-12-26) for now, by hand: the person makes one key pair for agents,
copies its public key to each host (sapphire, node2, bp1) and adds the hosts to the ssh config;
agents use that key. This item's packages (Q1-3) wait for the fleet work, built in its context, not
before.

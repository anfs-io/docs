---
type: item
id: anfs-ftkl4
title: "vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user"
kind: plan
state: draft
unit_id: 9s74kxc69o
blocked_by_ids: [anfs-mrzy0]
needs: person
tags: [fleet, security, opening-night]
name: sardine
created_at: "2026-12-28T10:26:22+08:00"
generated: {by: claude-code, at: "2026-12-28T10:26:08+08:00"}
---

# vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user

**Needs the person:** answer Q1 to Q9 (below; Q1 to Q8 are the first slice's, rws's App on this Mac), and silo (anfs-4tfzx) Q1 with Q6.

## Spec

vsm, anfs's credentials tool, redesigned within the fleet epic (the person, 2026-12-28). It came
from the days when the end user and the machine were mixed; the redesign starts from the three
actors who would use one credentials layer:

- **a fleet owner**: an organisation, or a person, owning several machines (fleet's actor);
- **an individual**: a laptop and a phone;
- **an end user**: someone who only uses the package manager.

Its backends today: Bitwarden, 1Password and fnox (a package). silver (anfs-t11yo) names one
secrets contract for core as its third plug-first candidate (three shapes today; anfs-6g8un item
10; silo, anfs-4tfzx, Q4); that candidate is this item's, not silver's to build. Related: crocus
(anfs-c3tc, agent credentials by proxy), sailor (anfs-qopfp, agents' own ssh keys), orbit
(anfs-uue6h, the push keys).

From silver (anfs-t11yo), the person's amendments of 2026-12-28: silver's Q14 third (one secrets
contract for every core tool: a command with `get NAME` and `exec -- CMD`, exit codes for not found
and locked) and Q16's choice (a: a discovered adapter, `ANFS_SECRETS_CMD` the machine's override;
b: `ANFS_SECRETS_CMD` alone for every tool; the review's Rec a, core discovers, never names) are
now this item's own, kept in view here.

To do: the review and its questions, when the fleet epic is laid out.

## Review (2026-12-31): the GitHub Apps first

Narrowed to what the organisations' GitHub Apps need first; the rest kept for the fleet epic:
[the review](anfs-ftkl4-vsm-redesigned-for-three-actors-a-fleet.review.md). Read only.

- **The store**: an organisation's secrets in `secrets/secrets.toml` of its `.anfs`, fnox's age
  provider (a provider a set of readers, each value age ciphertext, the names readable); each host
  reads with its own age identity (a 0600 file of the register's state base), on this Mac and a
  headless node alike; a node's first copy comes with `fleet join` (mesa Q2 a).
- **The contract**: `get NAME`, `exec [NAME...] -- CMD`; exits 0, 1 not found, 69 unavailable,
  77 locked, 64 usage; `ANFS_SECRETS_CMD`, else the one `~/.local/lib/anfs.d/<package>/secret`
  (vsm's); the helper's only way to the App's key.
- **The key**: the forge tool's `app create <owner>` runs GitHub's manifest flow on a loopback
  callback, the pem from GitHub's answer piped straight into the store; the person clicks Create
  and Install. A .pem read once and removed is the fallback.
- **The first slice** (the review's section 4): core's contract, vsm's organisation scope's
  minimum (`key create`, `secret reader add`, `secret set|get|exec`), the forge tool's credential
  and app commands, then this Mac's key, rws's App, and rws's agents pushing as `rws-io-anfs`.

## Questions

The first slice's first.

1. The store's format: a) fnox's age provider, one `secrets/secrets.toml` an organisation, a
   provider a set of readers; b) SOPS with age; c) plain age files, one a secret. Rec: a.
   Reverses: parade Q2's "SOPS" (age stays).
2. Where an organisation's secrets file lives: a) its `.anfs` (the default holder, as fleet's and
   people's); b) a repository it flags (`instances: true`); c) a repository of its own
   (`rws-io/secrets`). Rec: a.
3. A host's age identity, one a host for every organisation, a 0600 file, made by a) vsm (`vsm key
   create`), b) dvm beside the bus key, c) fleet join only; an `age` package for `age-keygen`.
   Rec: a. Reverses: parade Q3's "made at fleet join" becomes "recorded at fleet join".
4. The contract: `get NAME`, `exec [NAME...] -- CMD`; exits 0, 1 not found, 69 unavailable, 77
   locked, 64 usage; `<org>/<name>` the organisation's, a bare name the person's; the command
   `ANFS_SECRETS_CMD`, else the one `anfs.d/<package>/secret` (silver Q16 a). Rec: yes.
5. Making an App's key: a) the manifest flow, straight into the store, the client and webhook
   secrets dropped; b) the web recipe, the .pem read once and removed; c) pasted. Rec: a, b the
   fallback if GitHub refuses a loopback redirect.
6. The first slice builds the forge tool as silo recommends (silo Q1 `fgm`, Q2 one forge file, Q3
   `core/github`). Rec: yes.
7. An agent's push as the App: a) unattended, its job's branches only; b) each push the person's
   go, run by the agent as the App; c) unchanged, the person's key. Rec: b now; a once rulesets
   guard default branches.
8. Readers of rws's App key in the first slice: this Mac alone; nodes at their join; no operator or
   break-glass recipient yet (a lost key is regenerated in GitHub). Rec: yes.
9. The rest of sardine (the review's "Kept for the fleet epic") waits for the fleet epic. Rec: yes.

**Decided:** (the person, 2026-12-31) Q10, short and sweet: age-in-git is the backend (one `secrets/secrets.toml` per organisation in its `.anfs`, a fnox config with the age provider, values inline as ciphertext; found through anfs's contract, never a path in a space; a bare name the person's own). OpenBao deferred completely, till much later. A recovery reader deferred too (Q8 stands: no break-glass reader yet).

**Decided:** (the person, 2026-12-31, "y all") Q1 a: fnox's age provider, one `secrets/secrets.toml` per organisation; Q2 a: in its `.anfs`; Q3 a: one host age key per host, a 0600 file made by `vsm key create`, recorded at fleet join, an `age` package; Q4: the contract (`anfs secret get|exec|set`, `anfs secret reader add`; exits 0, 1 not found, 69 unavailable, 77 locked, 64 usage; `<org>/<name>` the organisation's, a bare name the person's); Q9: this secrets slice joins the Fleet on Sapphire epic (anfs-az85u) and is built now; the GitHub App (Q5-Q8) is the next slice.

## Log

### 2026-12-31

- Review written (narrowed to the GitHub Apps first: the store, the contract, the key's way in, rws's first slice); Q1-Q9 to the person

### 2026-12-30

- Next after the GitHub App credential helper (the person, 2026-12-30): the organisations' GitHub Apps wait for this store; each app's private key is created straight into its organisation's store; rws's nodes the first consumer (coast anfs-s4i38, yoga anfs-0mi2s).

### 2026-12-28

- Keeps its alias sardine; the closed anfs-qqh1n, which had it first, is now buzzard (pasture Q13's note, walnut anfs-wzp7s: aliases never reused).

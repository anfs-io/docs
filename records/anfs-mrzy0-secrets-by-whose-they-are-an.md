---
type: item
id: anfs-mrzy0
title: "Secrets by whose they are: an organisation's in a store it owns, never the person's vault"
kind: plan
state: done
unit_id: 9s74kxc69o
tags: [security, fleet, opening-night]
name: parade
created_at: "2026-12-30T06:02:09+08:00"
closed_at: "2026-12-30T07:04:04+08:00"
generated: {by: claude, at: "2026-12-30T06:02:10+08:00"}
---

# Secrets by whose they are: an organisation's in a store it owns, never the person's vault

## Goal

The person (2026-12-30): vsm, with its 1Password and Bitwarden plugins, comes down to the person's
own credentials (rjayroach storing his own); the earlier plan put machines' service accounts in
1Password too, and with fleet and organisations an organisation's secrets need another strategy.
A review, then the person's answers, then the build items.

## What the review found

The review is this item's attachment: [the review](anfs-mrzy0-secrets-by-whose-they-are-an.review.md). Read only: no code
changed, no value read.

- Only the person's secrets have a designed home (vsm, fnox, the person's vaults), and it works.
- An organisation's sit in the person's 1Password account (anfs's Cloudflare token in `shared`,
  each space's service account, the tailnet's clients; roteoh's GAM credentials by the package's
  example in Private; OpenBao's seal key planned for Private), in a tool's state on one host (cim's
  Proxmox token, pcm's `state.env`), or nowhere (a node's bootstrap credential, GitHub automation).
- infra's reference `op://shared/...` with an account-less provider resolves in whichever
  1Password account signed in last.
- Gaps: a second admin, a new node's first secret, a node at boot without a person, rotation,
  audit, agents acting as the person, six ways for a tool to reach a secret.
- The recommendation: whose a secret is decides where it lives; an organisation's in SOPS with age
  in its operations space's repository (recipients: the nodes that read it and its operators),
  OpenBao where an organisation's tools write or mint secrets (rws), minted scoped credentials
  wherever a provider offers them; vsm stays the person's tool and gains an organisation scope;
  tools name `<org>/<name>`, never a manager's reference.

## Needs the person

**Decided:** (the person, 2026-12-30, "yes to all") Q1: four holders (the person, an organisation, a host; an agent uses its organisation's identity), an organisation's secret never in a person's vault; Q2 d: layered (SOPS/age for every organisation, OpenBao where tools write or mint, minted credentials where offered); Q3: a fleet node's bootstrap credential is its own age key, made at `fleet join`; Q4: tools name `<org>/<name>`, resolved through the organisation's secrets map (in the repository that holds it: wombat anfs-imyze's holds:, not a space's name); Q5 a: vsm with an organisation scope; Q6: the space scope retired (opm, `kind: space` vaults, op-001's forwarding, oven's per-space service account); Q7: the first move (Cloudflare, the tailnet's clients, GAM, the seal key's copy) out of the person's account and rotated, after Q2-Q5 are built, each its own tier-3 go; Q8: rotation and audit in the map, validate warns when due; Q9: unattended runs read only their organisation's secrets; Q10: this is sardine's (anfs-ftkl4) review step, sardine keeps the build, blocked by this item; Q11: *organisation secret*, *secrets map*, *secrets manager*, *manager account*.

The questions as asked:

1. The rule: four holders (the person, an organisation, a host; an agent uses its organisation's identity); an organisation's secret never in a person's vault. Rec: yes.
2. The organisation's store: a hosted manager, OpenBao, SOPS/age, or layered. Rec: d, layered (SOPS/age for every organisation, OpenBao where tools write or mint, minted credentials where offered).
3. A fleet node's bootstrap credential is its own age key, made at `fleet join`. Rec: yes.
4. Tools name `<org>/<name>`, resolved through the organisation's secrets map in its operations repository. Rec: yes.
5. Who manages an organisation's secrets: vsm with an organisation scope, a fleet noun, or a new tool. Rec: a, vsm.
6. Retire the space scope: opm, `kind: space` vaults, op-001's forwarding, oven's per-space service account. Rec: yes.
7. The first move: Cloudflare, the tailnet's clients, GAM, the seal key's copy out of the person's account, each rotated (tier 3, each its own go). Rec: yes, after Q2 to Q5 are built.
8. Rotation and audit recorded in the map; validate warns when due. Rec: yes.
9. Unattended runs read only their organisation's secrets, through the run's profile. Rec: yes.
10. This is sardine's (anfs-ftkl4) review step; sardine keeps the build, blocked by this item. Rec: yes.
11. The words after Q1 to Q5: *organisation secret*, *secrets map*; vsm's "backend" and "account" said as *secrets manager* and *manager account* (the glossary avoids backend; its account is NATS's). Rec: yes.

## Bears on

sardine (anfs-ftkl4), hemlock (anfs-y6ptp), badger (anfs-gu7u9) Spec 3, bellows (anfs-30gku),
oboe (anfs-mh1cm), wombat (anfs-imyze), talc (anfs-xd0jk), summit (anfs-kb17o), cheese
(anfs-w1k16), silver (anfs-t11yo), starling (anfs-bjxsp), yoga (anfs-0mi2s), sailor (anfs-qopfp),
crocus (anfs-c3tc), alley (anfs-j9te), trumpet (anfs-qnx7), syrup (anfs-0pj3), pastry
(anfs-2ee4), sushi (anfs-f1fr3), oven (anfs-uhva), monkey (anfs-qddyy), bittern (anfs-dwzba).

## Log

### 2026-12-30

- Q4's 'the repository that holds it' is wombat's (anfs-imyze, built 2026-12-30) instances: true, not holds:: the secrets map is an instance directory of a flagged repository, declared in vsm's package.yml (meta.instances) when sardine (anfs-ftkl4) builds it, found through wsm repo find.
- state: draft → done (claude): the review decided (Q1-Q11); the build is sardine's (anfs-ftkl4)

---
type: item
id: anfs-h9tvx
title: "Set up the organisation rjayroach in the final shape, then start its agent (after fleet lands)"
kind: task
state: draft
unit_id: wsm-spaces
blocked_by_ids: [anfs-imyze, anfs-gu7u9]
needs: person
tags: [fleet]
name: ledge
created_at: "2026-12-30T10:24:13+08:00"
generated: {by: claude, at: "2026-12-30T10:24:14+08:00"}
---

# Set up the organisation rjayroach in the final shape, then start its agent (after fleet lands)

## Why

The person (2026-12-30): set up the organisation rjayroach the way we have described organisations (oboe anfs-mh1cm: `.anfs` holds the organisation, sources hold definitions, a space holds its resources; wombat anfs-imyze: resources beside a space's `space.yml`; talc anfs-xd0jk: publishers apart from private repositories), after the fleet work lands, so it starts in the final shape rather than being migrated twice.

## Today

rjayroach is an organisation already (`anfs organization ls`: `rjayroach`, layer 1, auto), its `.anfs` (`~/.local/share/anfs/sources/rjayroach/anfs`) holding `organization.yml`, `packages/`, `containers/`, `machines/`, and no spaces. oboe's audit (`items/anfs-mh1cm-*.review.md`, rjayroach's row: 3 stay, 10 to a source, 2 to a space's repository, 3 unclear) found it mixing the person's own config, tools (pjm, reminders-to-md) and fleet values (ssh's 30-hosts.conf, the tsm tailnet config). parade (anfs-mrzy0) makes rjayroach's secrets the person's own (vsm, fnox), never an organisation's.

## rjayroach is the substrate (the person, 2026-12-30)

rjayroach owns what every other organisation is built on: the internal network (the UniFi router and switches rws runs on), and the accounts: Tailscale, Cloudflare, AWS and other services; and the GitHub account that owns every GitHub organisation (anfs-io, cnfs-io, rws-io, lgat-io, maxcole). The other organisations are created on top of it. So rjayroach's resources include those accounts (pim targets) and the network, and an organisation's deployments (anfs.io's zone, its records) use a credential rjayroach grants it, scoped to what is theirs (parade's minted credentials). Open, for this item and aspen (anfs-yctw): how Cloudflare is split per organisation (zones in rjayroach's account with a token scoped per zone, or an account per organisation with rjayroach a member), and whether the tailnet deployment is rjayroach's rather than an operations repository's (badger anfs-gu7u9).

## Steps

1. When the blockers land: **the person** creates or reshapes the organisation by the commands (`anfs organization` / `wsm create`, the person's end-to-end test, never by hand), its root space and the spaces they want, and starts a coordinator agent for it (rjayroach's own; anfs's coordinator does no work in rjayroach's repositories: kb17o).
2. **rjayroach's coordinator** then works oboe's audit rows for rjayroach: definitions to a source of rjayroach's, resources beside their spaces, the person's own config where it belongs, the unclear three asked.

**Needs the person:** step 1, when wombat and badger have landed.

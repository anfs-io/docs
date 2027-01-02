---
type: item
id: anfs-5sio4
title: "SSH signing and pushes without a prompt every few minutes, for the Mac and the dev VM"
kind: idea
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [fleet, security]
name: thunder
created_at: "2026-12-21T13:57:47+08:00"
generated: {by: claude-code, at: "2026-12-21T13:57:39+08:00"}
---
# SSH signing and pushes without a prompt every few minutes, for the Mac and the dev VM

The person, 2026-12-21: git's SSH access (signing and pushes through 1Password's agent) asks for
approval about every five minutes, which is unhelpful, and the dev VM (anfs-c5s5e's target
layout) will need the same access forwarded from the Mac. To be solved for the long haul; on the
person's own list.

**Needs the person:** say when to look into it; nothing is decided. Directions to weigh then:
1Password's agent settings (how long an approval lasts, per application), forwarding the Mac's
agent into the dev VM (`ssh -A`, or a socket shared in), a key per purpose (signing separate
from pushing), and pushes by a GitHub App where automation does them (anfs-bjxsp).

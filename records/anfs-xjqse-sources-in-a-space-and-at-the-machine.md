---
type: item
id: anfs-xjqse
title: "Sources in a space and at the machine: the words and space.yml's keys, after XDG and node settings"
kind: idea
state: draft
unit_id: shqle1y94k
blocked_by_ids: [anfs-46eb9, anfs-r43pk]
name: cascade
created_at: "2026-12-24T01:03:59+08:00"
generated: {by: claude-code, at: "2026-12-24T01:03:59+08:00"}
---

# Sources in a space and at the machine: the words and space.yml's keys, after XDG and node settings

Tabled by the person, 2026-12-24: come back once the XDG move (anfs-46eb9), delegation and
policies (anfs-r43pk) and the node settings have landed; much of the structure is still moving.

What was raised: a space.yml's `repositories:` holds both clones (`url:`, the space's own work,
wsm's) and sources (`source:`, linked from anfs's clone, anfs's), two owners and lifecycles under
one key (anfs-mtsyn put them together, 2026-12-22); and the default source plays a second role
(it holds organization.yml and the spaces' space.yml files), which the glossaries do not say.
Start fresh from the structure as it is then, with a short, plain proposal.

**Decided:** (the person, 2026-12-24) the default source's label stays as it is (`.anfs` maps to
the organisation's name), already settled.

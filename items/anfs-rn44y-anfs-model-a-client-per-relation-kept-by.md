---
type: item
id: anfs-rn44y
title: "anfs-model: a client per relation, kept by its records, associations and writes"
kind: plan
state: draft
unit_id: toolkit-api
name: vintage
created_at: "2027-01-01T13:58:45+08:00"
generated: {by: claude, at: "2027-01-01T13:58:45+08:00"}
---

# anfs-model: a client per relation, kept by its records, associations and writes

Report 33a9f15b from cnfs/technical (claude:5d0f0601): anfs-model has one client per model class (base.rb: `@client || Model.client`), and `Model.client=` is process-wide, so an app that reads several sites' anfs cannot say which one `Anfs::Item.where(...)` asks. RWS's console is the first such app (it routes in its own transport for now).

Wanted: a client on the relation that its records, associations and writes keep. cnfs builds on it: cnfs-dak1 (linden).

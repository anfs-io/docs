---
type: item
id: anfs-0dbpx
title: "anfs-model: a found stm stack has no key (its show answers rows): destroy sends nil"
kind: bug
state: draft
unit_id: docs-cleanup
name: jester
created_at: "2027-01-01T15:48:19+08:00"
generated: {by: claude, at: "2027-01-01T15:48:20+08:00"}
---

# anfs-model: a found stm stack has no key (its show answers rows): destroy sends nil

Found by anfs-dxjx7's fix (2027-01-01): `Anfs::Model::Stm::Stack`: stm.stack.show answers rows of resources, not a record, so a stack found by find has no `stack` value and a destroy after find sends nil. generated_test.rb's new key test skips shows that answer rows.

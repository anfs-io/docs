---
type: item
id: anfs-wkrn
title: "anfs-ui's rpc_spec not run for cli/09"
kind: idea
state: draft
unit_id: 88snwjneq8
tags: [toolkit]
name: raft
created_at: "2026-12-15T19:32:15+08:00"
---

# anfs-ui's rpc_spec not run for cli/09

**anfs-ui's rpc_spec not run for cli/09** (2026-12-15): the new example ("shows an action's
JSON lines ... as the lines a person reads") and `Anfs::RPC.line` were checked only with `ruby
-c` and by hand. The gems are not installed on the Mac where cli/09 ran. Run `bundle exec
rspec spec/anfs/rpc_spec.rb && bundle exec rubocop` in the dev image.

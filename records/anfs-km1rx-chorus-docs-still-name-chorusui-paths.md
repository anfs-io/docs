---
type: item
id: anfs-km1rx
title: "chorus docs still name ChorusUi::Paths and ROUTE_* (gone, anfs-n5llj); ui needs core/ui 0.16"
kind: task
state: done
unit_id: mwuwe6que9
created_at: "2026-12-18T14:19:30+08:00"
repo_names: [extensions]
generated: {by: claude-code, at: "2026-12-18T14:18:47+08:00"}
---

# chorus docs still name ChorusUi::Paths and ROUTE_* (gone, anfs-n5llj); ui needs core/ui 0.16

## Spec

anfs-n5llj (chorus 0.20.1, core/ui 0.16) replaced `ChorusUi::Paths` and the `ROUTE_ID`,
`ROUTE_UNIT`, `ROUTE_DOC` constants with the plugin's Roda matchers (`:item_id`, `:unit`,
`:doc_path`) and paths (`item_path`, `unit_path`, `items_path`, `docs_path`, `decisions_path`,
`doc_path`), declared in `ui/plugin.rb`, and made writes `PATCH /items/:id`. Outside `ui/` (left
alone then, another session was changing it) three places still name the old ones:

- `packages/chorus/README.md` "Items in the ui": "every URL is built by `ChorusUi::Paths` and every
  route matches its constant"; and "chorus 0.19 needs core/ui 0.15": it needs 0.16 now (`matcher`,
  `path`, `plugin_act`).
- `packages/chorus/FORMAT.md` 2.9.7: the URL mapping cites `ChorusUi::Paths, ui/lib/docs.rb`: now
  `ui/plugin.rb`'s `path` declarations.
- `home/.local/lib/chorus/format/format.sh` (`_fmt_url`'s comment): the same.

The URLs themselves did not change. Acceptance: no `ChorusUi::Paths` or `ROUTE_` outside history.

## Log

### 2026-12-18

- (claude-code, with anfs-krb5q) Done in chorus 0.20.2 (stack b02c1cb): README's Items in the ui,
  FORMAT.md 2.9.7 and format.sh's `_fmt_url` comment name `ui/plugin.rb`'s matchers and paths;
  chorus 0.20 needs core/ui 0.16. format.sh's comment also cited FORMAT.md 2.10 for the mapping,
  which is 2.9.7. `bin/plugin-spec` 67 examples, RuboCop clean, JS tests pass.

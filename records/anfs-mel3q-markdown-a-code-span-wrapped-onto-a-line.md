---
type: item
id: anfs-mel3q
title: "Markdown: a code span wrapped onto a line starting <word> turns the rest of the doc into raw text"
kind: bug
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T07:51:45+08:00"
generated: {by: claude-code, at: "2026-12-19T07:51:39+08:00"}
---

# Markdown: a code span wrapped onto a line starting <word> turns the rest of the doc into raw text

Found while checking anfs-zc5w2 (2026-12-19). core's `docs/architecture/overview.md` line 79-80
hard-wraps a code span: "`` `anfs show `` / ``<stack>` says what is declared``". In the Resource hub
(`/resources/architecture/overview`, `Views::Markdown`, kramdown GFM) everything after it renders
as one paragraph of raw markdown text (`## Spaces`, `**space**`, tables, links as their source),
on desktop and phone. A line that starts with `<stack>` is read as the start of an HTML block, so
the code span never closes and the HTML block (shown as its text, as the cleaning does) swallows
the rest. GitHub renders the same file right. Fix in `Views::Markdown` (a span across a wrap that
starts a line with `<word>`), not by rewrapping the doc; a spec with this case.

## Log

- 2026-12-19: the doc fixed (core docs/architecture/overview.md rewrapped so no line starts with
  `<stack>`). Not a renderer bug: CommonMark reads blocks before inline code, so a line starting
  with a tag opens an HTML block. Writers: never wrap a code span so a line starts with `<`.

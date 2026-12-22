---
type: item
id: anfs-9s6kb
title: "Eval: Starlight (Astro) for core/docs, published at docs.anfs.io and served in the ui under /help"
kind: idea
state: draft
unit: docs-cleanup
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T15:12:00+08:00"}
---

# Eval: Starlight (Astro) for core/docs, published at docs.anfs.io and served in the ui under /help

The person, 2026-12-22, after herdr's docs (https://herdr.dev/tui/docs/agents/: Starlight 0.36 on
Astro 5, Pagefind search; a sidebar of sections, "On this page", a version picker): the same copy
published at docs.anfs.io and deployed inside the ui. Our website repo is already Astro 5.

**Decided:** (the person, 2026-12-22)
1. One source: core/docs's Markdown in the kernel. Two builds of it: the public site, and the ui's
   copy, served from the ui's container under `/help` (static HTML and a Pagefind index: offline on
   the tailnet, no docs code in the ui).
2. Help is split by who reads it: newcomers see Start here (getting started), Guides, Concepts,
   What's new; the admin mode adds Architecture and Reference (anfs-ky0g6's admin mode).
3. A Getting started tutorial, built on `anfs organization new` and its ui form (anfs-fdmwe).
4. Action links: a page links into the ui where the reader does the thing. One that needs the
   current organisation uses `/~/<kind>/...`; the ui resolves `~` to the current organisation (the
   cookie that remembers it, anfs-ky0g6) and redirects; none selected: the switcher first, then on.
   The ui build keeps them live; the public build renders them as "In your anfs ui: ..." with the
   command beside it, never a dead link. Every action link shows its CLI equivalent.

The eval (project-eval): Starlight against VitePress, Docusaurus, MkDocs Material, Fumadocs, on:
Mermaid; versioned docs per release; building from kernel/docs without copying into the website
repo; two builds from one source (action links); being served by the ui (Roda) under `/help` and
matching its look; the newcomer and admin split; Pagefind offline; build time and toolchain
(declared software, mise); the docs skill's shape (anfs-6j6jt). Numbered recommendations for the
person.

**Decided:** the website and the docs standardise on one framework (the person, 2026-12-22): the
eval also judges each candidate for the website (landing pages, a blog, our own design), and whether
the two are one project or two sharing the framework and a theme.

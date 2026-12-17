---
type: item
id: anfs-18cb
title: "Forms for the person's config files: space.yml first, from a schema that validates and asks"
kind: plan
state: draft
unit: wsm-spaces
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T11:07:25+08:00"}
---

# Forms for the person's config files: space.yml first, from a schema that validates and asks

The person, 2026-12-17: "We should be able to edit, e.g., a space.yml as a space: fields instead
of raw text. That applies to the things a user uses: in a space they specify the repositories,
the skills, that sort of thing."

A plan of its own rather than a task of [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md)
(which has T005 pointing here): most of the work is not the ui's. It is a schema for `space.yml`
that wsm validates with, a writer that keeps the file's comments, and the terminal's editing from
the same schema; the ui page is the last and smallest part.

## Spec

What there is today: `space.yml` has no schema. wsm reads it with one yq (`_meta_load`,
`WSM_MF_EXTRA` in core `packages/wsm/home/.local/bin/wsm`): `repositories:`, `skills:` (an
address or `{repo, skills}`), `links:` (`{src, dest}`), `containers:` and `machines:`
(references), with the dropped keys (`depends:`, `files:`, a repository's `ref:`) refused by hand
as E rows; the file's documentation is a help topic (`wsm help space.yml`). The ui shows spaces but
cannot edit one; the person edits the YAML.

- The person's config files shall each have one schema (JSON Schema, the form the ui and editors
  read; `space.yml` first), with each field's label, help, default, choices and constraints, and
  the file shall be validated against it by the tool that reads it (`wsm`), the dropped keys' "is
  gone" messages included.
- When the person edits a space in the ui, the ui shall show the schema's fields as a form
  (repositories, skills, links, containers, machines; dispatch when it lands in `space.yml`), with
  the choices filled from what there is (sources' repositories, skills, pcm's containers, pmm's
  machines), and write the file only through the tool.
- The terminal shall edit the same fields from the same schema (`wsm edit <space> -i`, or the
  existing `wsm repo`/`wsm skill` commands asking from it): one source, two renderings, as decided
  on [anfs-5993](anfs-5993-onboarding-as-a-wizard-in-the-ui-anfs.md) and anfs-2ywq on 2026-12-17.
- A write shall keep the file's comments, key order and keys the schema does not know (kept and
  shown as "not edited here", never dropped): the file in git stays the source of truth, and a
  form's save is a small diff a person would have made.
- After `space.yml`, the other files the person edits by hand, one at a time, by how often they
  are edited (psm's `example.yml`-shaped config, a `pmm.yml`, `stack.yml`'s `setup:`).

## Tasks

- [ ] T001 The schema for `space.yml`, from `wsm help space.yml` and `WSM_MF_EXTRA`; wsm validates with it (its messages unchanged)
- [ ] T002 A comment-keeping write: yq's in-place edit (`yq -i` keeps comments and order in most cases: the tests say where not) behind one wsm command, tests for comments, order and unknown keys
- [ ] T003 The terminal: editing a space's fields from the schema (`-i`)
- [ ] T004 The ui's form (anfs-2ywq T005), from the schema and anfs-2ywq T001's form renderer
- [ ] T005 The next file (decided then)

## Depends on

- forms from declarations: [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md) T001
- `space.yml` as it is: [anfs-w4gw](anfs-w4gw-skills-and-links.md) (skills, links), [anfs-iu9f](anfs-iu9f-space-yml-s-map-form-still-used-so-kept.md) (the map form)

## Open questions

1. A schema file is a second place a field is declared, beside a command's `cli_*`
   declarations: is the schema generated from wsm's declarations, or the declarations from it?
   (The one-source rule needs one of them to be the source.)
2. Where the schema lives and is published: in wsm's package (`space.schema.json`), and also at a
   URL so an editor's YAML language server validates `space.yml` as the person types?

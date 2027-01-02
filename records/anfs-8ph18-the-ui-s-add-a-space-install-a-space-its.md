---
type: item
id: anfs-8ph18
title: "The ui's Add a space: install a space its organisation offers, with no terminal"
kind: task
state: done
unit_id: 8mw2aomzbf
name: hamster
created_at: "2026-12-31T08:54:58+08:00"
closed_at: "2026-12-31T09:58:23+08:00"
generated: {by: claude, at: "2026-12-31T08:54:59+08:00"}
---

# The ui's Add a space: install a space its organisation offers, with no terminal

## Why

confetti (anfs-11wbv), the person (2026-12-31): on her own laptop Melissa (marketing, not a terminal person) installs anfs, then joins anfs/marketing, launches a Claude Code agent there (rugby anfs-0pksx) with Remote Control so she talks to it from her phone. The ui can reinstall a space that is installed (space page's Reinstall: `wsm install <space>`), but cannot add one that isn't: she would need the terminal.

## What

The ui's "Add a space": from the organisations' Home (and an organisation's page), the spaces its sources offer that aren't installed here (the CLI's list of them first, `wsm` with a read for it if it lacks one), each with an Add button running `wsm install <org>/<space>` through RPC (a write, the person's click its consent), its progress and its outcome in plain words (cloning can take a minute), then the space's page. Installing a space installs the root space above it (wombat R13). A failure says what to do in plain words (no access to a private repo: ask its owner).

## Log

### 2026-12-31

- state: draft → done (claude): merged in kernel b4d71ae5 and sdk e6db833, live; not pushed
- Built: wsm's description and R13 install, the SDK regenerated, the ui's Add a space; merged, live
  - wsm (kernel 3d75eaf5): space.yml's `description:` (top, after id; wsm ls --json's and wsm show's
    `description`); `wsm install` installs the spaces above a space that are not installed, the root
    first (wombat anfs-imyze R13, which nothing had built: wombat's branch need not); a clone that
    fails says why in plain words after git's own (no access: ask its owner; host not reached; host
    key unknown). The read was there already: `wsm ls --space <org> --state='not installed' --json`.
  - sdk (e6db833): the schema exported again and regenerated (wsm's description; agm's harness check
    and session open came with it); vendored into the ui (kernel f92a3b05).
  - ui (kernel b4d71ae5): Add a space on an organisation's Home (a section) and its own page
    `/<org>/spaces/new` (the Spaces list's header links it, with the count): each offered space,
    its description, Add (the spaces kind's install through Views::RowAction: `POST /<space>/install`,
    wsm install by RPC as Reinstall does); while it runs "Adding…", what it does and its last line
    (the page follows the job's output); after, "<name> is added." with Open <name> (the space's
    page: a button, not an automatic visit, which would need JS in the ui-kit); a failure says why
    in wsm's words ("anfs-io/sales: No access to it ...: ask its owner for access, then Try again.")
    with Try again. Home's Spaces list the installed ones only.
  - Tests: wsm install/list/manage/skills/ids/move/validate/repos/sections/scope and others, plus
    the other packages' files that run wsm install (agm, core source, dsm stores, fleet, wim
    records): pass; the fails seen are main's too (wsm migrate.bats 1 and 4, run.bats cd, stm
    stacks.bats 50, `anfs tool validate wsm`'s grammar: space.completed). The ui suite: 466 runs,
    the 4 failures main has (app_test 595 and 774, help_contents, kinds' stm stack list); RuboCop
    clean on the files changed. sdk: 106 runs, 0 failures (its RuboCop's 2 offenses are main's).
  - Checked headless (Playwright's chromium-headless-shell) on a preview over fakes at 1440x900 and
    390x844, light and dark: Home, /anfs/spaces/new (idle, adding, failed, just added), Spaces'
    header link; no page errors, no horizontal overflow. Live after `anfs ui restart`:
    /lgat/spaces/new lists lgat/orig with Add (not clicked). Screenshots: the item's .screens/.
  - Open: anfs/marketing's space.yml (anfs/anfs, anfs-io/.anfs) has no description yet, so Melissa
    sees "No description yet." beside it: a line `description: ...` there before Friday. Nothing pushed.

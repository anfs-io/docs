---
type: item
id: anfs-6jk9
title: "Skills: live source skills, npx for the rest"
kind: plan
state: done
unit: resources
aka: [resources/03]
created: 2026-12-14
objective: "One model for skills: a source's skills are live links, everything else is npx, and whoever asks for a skill sets its scope; psm records every install"
v1_status: "done"
---

# 03 — Skills: live source skills, npx for the rest

Decided with the person on 2026-12-14 (`../units/resources.md`, "Decided"). Today's behaviour is in
`anfs-3yf4-inventory.inventory.md` §4 and §5.

## The model

1. **Two origins, one address syntax.**
   - **A source's skill is live.** `<source>/<name>` (`skills/<name>/SKILL.md` in an anfs source)
     is installed as a link to its directory in the source checkout, never through npx. Editing it
     in a source changes every install at once, with nothing to update, as ppm's stowed packages do.
   - **Every other skill is npx's.** An address npx takes, such as `owner/repo` or
     `owner/repo:skill`, is installed by `npx skills add`, and psm wraps the call.
   - **psm intercepts.** An address that names a source skill is always linked, even when it is
     also on npx. Skills are developed only in a source, as packages are, so psm has no local
     skills directory of its own, and `~/.config/psm/*.yml` repos go.
2. **Link the skill's directory, never its files,** so a file added to the skill is there too.
   This is the one-link rule of `links: [<dir>/]` (core AGENTS.md, "Linking").
3. **Whoever asks sets the scope.** A skill has no scope of its own.

   | Who asks | Declared in | Scope |
   | --- | --- | --- |
   | The person, everywhere | a stack in their user source (`stack.yml` `skills:`, the scope rule) | user, on every host that applies the stack |
   | A space | `space.yml` `skills:` | that space's directory |
   | A package (to decide: below) | `package.yml` `skills:` | user, while the package is installed |
   | By hand | `psm add <addr>` | user, this host; recorded, so it can be listed and removed |

   A space never asks for a user-scope skill: a space acts only on its own directory.
4. **psm keeps its own record** (`$PSM_STATE_HOME`): each install's address, scope (user, or the
   directory), how it was installed (`link` or `npx`) and who asked (person, a space, a package,
   by hand). npx's lock file doesn't know about linked skills, and `npx skills update` leaves them
   alone, as intended. `remove` and `prune` take away only what nobody still asks for: a skill
   asked for by both the person and a package stays until both let it go.

## Harnesses: where links go

npx puts a skill in `~/.agents/skills/<name>` and links it into each harness's own folder. For a
linked skill psm does both itself, from a declaration: each harness's package declares its skills
folder beside `meta.agent` (e.g. stack/claude: `~/.claude/skills`, plus a project-relative
`.claude/skills`), so a new harness changes no psm code, as with the adapters (stack AGENTS.md,
"Harness adapters"). Today npx's installs into `~/.claude/skills` are links already, so harnesses
follow links. Check each harness (claude-code, opencode, pi) for a linked directory in both scopes.

## Project scope (spaces)

A link in a space's `.agents/skills/<name>` (and the harnesses' project folders) points to an
absolute path on this host. If the space's repo committed it, it would break everywhere else. wsm
makes these links the way it makes the space's other links, and lists them in the repo's ignore
file (`.git/info/exclude`, or the space's `.gitignore`, to decide). npx installs at project scope
are unchanged (`skills-lock.json` stays the space's).

## Names

- A source skill and an npx skill with the same name: the source wins (the interception).
- The same name in two sources: the higher-priority source wins (whole-directory shadowing, as for
  containers; a lower one is listed as shadowed).
- `npx skills add` run by hand over a linked skill replaces psm's link: `psm status` reports it
  (`replaced`), and `psm install` puts the link back.

## Live means the checkout's branch

Every session sees whatever branch a source's main checkout is on, as for packages. Work is done
in worktrees (chorus), so a skill changes everywhere when its branch is merged. Write this into
psm's docs.

## Adopting a remote skill (optional)

`psm adopt <addr> <source>` copies an npx skill into `<source>/skills/<name>`, removes the npx
install and links it: the one step from "use it" to "change it".

## Settled for this plan (2026-12-14, by the scope rule; the person may override)

- **The person's list is a stack's `skills:`** (user scope is a stack's: `../units/resources.md`,
  "the scope rule"); no new file. `psm add` by hand is this host's, recorded only in psm's record.
- **A space's skill links are ignored through `.git/info/exclude`**, which changes no tracked file.
- **Package-attached skills are not built here** (step 5 waits for the person); `psm install
  <source>/` stays until they are.

## Was open

- **Package-attached skills** (`package.yml` `skills:`): recommended, so a skill about a tool
  arrives and leaves with it (pcm-containers with pcm, pmm-images with pmm, anfs-bug-report with
  anfs). Then `psm install <source>/` (every skill in a source) is no longer needed, and goes.
- **Per host vs per user:** with the person's source on every host, `psm add` (host only) is for
  trying something out; promote it by putting it in the user source's list.
- The user source's list's file and shape; whether wsm's `skills:` and psm share one parser (they
  should: `lib/skill.sh`).

## Steps (a sketch, once the above is settled)

1. psm's record, and address parsing in `lib/skill.sh` (source skill vs npx address), shared by
   psm and wsm.
2. Linking: `~/.agents/skills/<name>` plus each harness's declared folder; the declarations in
   stack/claude, the opencode and pi packages.
3. The person's list in the user source; `psm add|remove|status|prune` against the record;
   `~/.config/psm/*.yml` and the repo commands go (an `example.yml` migration note).
4. wsm: a space's `skills:` take the same addresses; links made and ignored; npx for the rest.
5. Package `skills:` (if decided) through ppm's hooks.
6. Docs: core AGENTS.md (psm, wsm), the pmm-images/pcm-containers skills' homes, tests per step.

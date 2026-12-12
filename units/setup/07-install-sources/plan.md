---
objective: install.sh takes local checkouts for its sources (--sources DIR), so a test or a person installs an unpushed anfs on a fresh machine with install.sh's own options and nothing invented around it
status: draft 2026-12-13 (the person); to review once machines/02's plans (03-06) are built, against the standards they set
---

# Plan 07: install.sh --sources

## Why

Testing an install means testing install.sh itself, with its own options: `--repo` for a user's
repo, none for a newcomer (onboarding's main case: no git repos, maybe no GitHub account). The one
thing the round trips and the VM scripts invent is pre-linking core and stack from `/src/<alias>`
into `~/.local/share/anfs/sources/` and writing `user.list`, so install.sh uses the working trees
instead of cloning GitHub's (2026-12-13, `~/scratch/vm-mac/install-anfs*.sh`).

## Sketch

```sh
install.sh --sources /src                          # a newcomer, no repo
install.sh --sources /src --repo /src/rjayroach    # with a user repo
```

- `--sources DIR` (or `ANFS_INSTALL_SOURCES`): for each source install.sh would clone (core, and
  `system.list`'s), use `DIR/<alias>` when it exists, linked as the source (read-only is fine), no
  clone; the rest as usual. The person's or a test's choice, documented as for unpushed work.
- `--repo` unchanged; it may be a path under DIR.
- The round trips and VM test machines then run install.sh with documented flags only, plus sudo's
  askpass for unattended runs.

## Why after machines/02

`/src` is today the anfs-test-macos image's (`/etc/synthetic.conf`). machines/02 makes a share's
guest path the machine file's to say (question 3) and moves test specifics out of images
(question 4), so `/src` becomes configuration of a test machine. This plan then compares against
those standards: the path is whatever the machine file mounts, and install.sh just takes it.

## Related

- The `--repo` finding being checked 2026-12-13 (the repo's own `user.list` names it `rjayroach`,
  not `user`): install.sh's own path, a bug if it reproduces; fixed on its own, not here.
- `units/setup/06-revisit` (onboarding) uses the same flags.

## Open: `--repo <local path>` and updates (2026-12-13)

After `--repo /src/rjayroach`, the repo's own `user.list` names it by its GitHub URL while
`sources/rjayroach` is a link to the local checkout, so `anfs src update` runs `git pull` in the
person's working copy (in the VM it fails harmlessly: the mount is read-only). Decide here with
`--sources`: a local source is never pulled (as a `local` status source), or pulled only when it is
clean and on its upstream branch.

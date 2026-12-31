---
type: item
id: anfs-sgokm
title: "The ui serves repo and source files read-only on the tailnet, and a URL for any local path"
kind: task
state: done
unit_id: ui
name: piston
created_at: "2026-12-31T11:58:53+08:00"
closed_at: "2026-12-31T13:02:58+08:00"
generated: {by: claude, at: "2026-12-31T11:58:54+08:00"}
---

# The ui serves repo and source files read-only on the tailnet, and a URL for any local path

## Why

roteoh/technical (note 0863a146, 2026-12-31): the person reads from a remote Mac, so every link an agent gives must be a tailnet URL. The docs store's files serve at `https://<host>.<tailnet>.ts.net/<org>/<space>/docs/<path>`, but a file in a space's code repos (roteoh/technical's infra: `deployments/workspace.yml`) or in a source (roteoh/extensions: `blueprints/cloud-project/google/main.tf`) has no ui page: agents fall back to local paths the person can't open, or GitHub links that miss unpushed work and need a login for private repos.

## What

The ui serves a repo's files, read-only, on the tailnet as the rest of it:
- `/<org>/<space>/repos/<repo>/<path>`: a file of a space's repository (`wsm repo list`'s name);
- `/<org>/sources/<source>/<path>`: a file of a source (`anfs source ls`);
- a directory lists its entries; Markdown renders; code is shown with line numbers (`#L12` anchors), a raw link beside it.
- **Only git-tracked files** at the working tree's current state (`git ls-files`): never an untracked or ignored file (.env, local.env, credentials), never outside the repo; and a file a secrets check would flag is refused with a note.
- One path helper the ui and agents use (`anfs url <path>`, or `wsm`'s, given a local path, prints its tailnet URL), so an agent turns any local path into a link the person can open.

## Log

### 2026-12-31

- state: draft → done (claude): merged to kernel main (ddaa504f, de040412), the live ui restarted and checked
- Built: anfs file show and anfs url in core, the ui's sources/ and repos/ pages; security review and checks below
  Built (kernel ddaa504f, de040412): `anfs file show [path] --source <org>/<label> | --repo <space>/<repo>` (lib/anfs/tracked.sh; `anfs.file.show`, a read) and `anfs url <path>`; the ui's `/<org>/sources/<label>/<path>` (root space only) and `/<org>/<space>/repos/<repo>/<path>` (views/tracked_file.rb) read it over the toolkit API and only render. `sources` and `repos` are `resource core` lines of reserved-names; kinds `tracked-files` and `ui-urls` (state).

  **Decided:** the read is core's (`anfs file show`, not wsm's): it spans sources and space repositories, so one tool; wsm (repository dirs) and dsm (the ui's address, a docs store's page) are called when installed, listed under anfs-1jel4. The ui's address is `ANFS_DSM_UI_URL`, what the docs store's links already use; nothing calls tailscale. gitleaks is not used: core may not name an extensions package (the layering ratchet), so the secrets check is core's own: name patterns (`.env*`, `*.env`, `*.pem`, `*.key`, `*key*`, `*credential*`, `*secret*`, `id_*`, `.netrc`, `*.tfvars`, `*.tfstate`, `.ssh/`, `.gnupg/`...) and content patterns (private key headers, AWS, GitHub, Slack, Stripe, Google, Anthropic, GitLab, Tailscale, npm tokens). `*key*` over-refuses (a `keyboard.md`) by design.

  Security review of the routes (read against the code, then tried live and in file.bats):
  - **Path traversal**: the path is checked before git sees it: a leading `/`, a control character, a `.`, `..` or `.git` segment is 64 (no path in the clone), which the ui answers 404; `%2e%2e` and `../` tried live: 404. The root must be the clone's `git rev-parse --show-toplevel`, so a source or repository dir that is a subdirectory of another repository is refused (69). Git runs with GIT_DIR, GIT_WORK_TREE, GIT_INDEX_FILE and the other repository variables unset, `core.fsmonitor=false` (a clone's config cannot run a program on a read), `core.quotePath=false`, and the path as a `:(literal)` pathspec (no globs or magic).
  - **Only tracked**: one `git ls-files -s -z` decides: an exact entry is a file, entries under it a directory, nothing 66 (the same answer for untracked, ignored and missing: the page cannot tell which exists). file.bats: a temp repo with a tracked file, an untracked `.env` and an ignored `build.log`: only the tracked is served or listed; `.env` and `build.log` are 66.
  - **Symlinks**: a tracked link (mode 120000) is refused and never followed; a submodule is refused. Every segment of the path is checked on disk to be no link, and its parent's canonical path to be inside the root, so a tracked directory swapped for a link out of the clone after commit is refused (file.bats). Listings name links and submodules, unlinked.
  - **Secrets**: a secret's name is refused before the file is opened; content is read only below `ANFS_FILE_MAX` (1 MiB) and refused when a pattern matches: the bytes never reach the page or `--json`. Listings show a secret's name marked "not shown", unlinked. Tried live: anfs.env refused with its note; roteoh/technical's infra `.env` 404.
  - **Raw**: `?raw=1` serves text as `text/plain; charset=utf-8`, an image as its type, anything else as an attachment, all with `X-Content-Type-Options: nosniff`, `Cache-Control: private, no-store` and `Content-Security-Policy: default-src 'none'; img-src 'self' data:; style-src 'unsafe-inline'; sandbox` (an SVG or HTML file runs nothing). Rendered Markdown goes through Views::Markdown's sanitizer, as the docs store's.
  - **Left as is**: a check-then-read race (a file swapped for a link between the check and `cat`) needs a local writer in the clone, who can read it anyway; the ui is the tailnet's, so any tailnet viewer of the ui can read any tracked, unflagged file of every source and space repository on this host, as they already read the docs stores; the secrets check is patterns, not a guarantee (a token in a format it does not know is shown).

  Checked: file.bats 10/10; the ui's organizations_test.rb (7 new tests) 50 runs 0 failures, the full rake 473 runs with the same 4 failures as main; RuboCop clean on the changed files; layering, ownership and calls ratchets pass. Headless (Playwright's chromium-headless-shell, a trial ui on :9393 running the job's app) at 1440x900 and 390x844, light and dark: a directory listing, README.md rendered, a code file with `#L40` (marked, cleared of the top bar), a refused file's note, roteoh/technical's infra listing: 200, no horizontal overflow, no console errors; the phone showed the code table as cards (the panel style) until the rows were made table rows again. Live after `anfs ui restart`: roteoh/technical's `infra/deployments/workspace.yml` page 200 with numbered lines, its raw 200 text/plain; `.env` 404.

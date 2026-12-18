---
type: roadmap
title: "Roadmap: images, one API, deployment"
---

# Roadmap: images, one API, deployment

Written 2026-10-13, after the pim audit. The order to take the units in, what each step needs
from you first, and what is still undecided. Update the Status column as steps finish.

The direction in one paragraph: `pmm` owns machines and their images (pim goes away), `pcm` gets
the same commands, the toolkit gets one API so apps ship as containers, a deploy tool puts
images on targets, and hardware installs from the same image definitions.

## The checklist

The master list: what is next, in the order it will be done. Tick a line when it is done. The
table below it says what each unit is; the plans say how.

### Now (order of 2026-12-15; finish the main tools, then VMs)

**Order (with the person, 2026-12-15; replaces 2026-12-14's):** finish the main tools first, then
move to VMs for the final development and test of onboarding and tailscale on an isolated machine.
**Top (the person, 2026-12-16): the queue in the ui.** `items/anfs-skck-a-linear-style-ui-over-chorus-items-for.md`:
chorus format fixes and its write path, then a first cut of the ui's plugin seam with the Items
plugin (a Linear-style view of the queue: list, board, item page, waiting on you). Before the
order below.

1. ~~**cli/09**: actions' `--json` (JSON Lines) and the tool kit catching up~~ (done 2026-12-15: core 34a03cd, stack f9705dd; log.md).
2. ~~**vsm: Bitwarden** (`vsm/05`): the vsm plugin and the real `bw` integration~~ (done
   2026-12-15: stack 12c839b 5aa601f, vsm 0.8.0, bitwarden 0.3.0; log.md). Live login/unlock
   tested by the person: the steps are log.md's "Live test".
3. **Smaller items**: wsm→psm passing `--by space:<id>` (moved to chorus, 2026-12-15: it comes
   with psm's space scope, `units/chorus.md` decision 15);
   `residue-remove.sh`; ~~ppm remove restoring stale backups and psm's spurious note on a gone
   package~~ (done 2026-12-15: core a03c420, ppm 0.11.1, psm 0.5.2; BACKLOG).
4. **pmm / machines** (`units/machines.md`): 04's open commands, profiles as YAML, the machine file
   in Compose's terms, cloud-init, agents driving machines, `space.yml` stanzas, `ppm vm` retired;
   then `setup/07` (`install.sh --sources`). Before it starts, the decisions its plans rest on:
   machines/04, resources 3/4/6 (the one lookup library), the wsm-spaces review's (space.yml).
   Plans `machines/06`-`10` in order: ~~06 the one lookup library~~ (done 2026-12-15: core
   6ca4f4b; log.md); ~~07 the machine file, networks and pcm's project files~~ (done 2026-12-15:
   core 43d1cad, pmm 0.5.0, pcm 0.10.0; log.md), ~~08 the commands and
   space.yml~~ (done 2026-12-15: core c2e28fb, pcm 0.11.0, pmm 0.6.0, wsm 0.17.0; log.md), 09 cloud-init
   (Linux half done 2026-12-15: core 86e17ae, pmm 0.9.0, qemu 0.1.3; log.md; the macOS half in
   BACKLOG), 10 `ppm vm` retired (drafts, each with open points for the person).
   ~~`setup/07` `install.sh --sources`~~ (done 2026-12-15, ahead of 09/10: core 73fe8e0, anfs
   0.26.0; anfs-dev e16c6c6, dev 0.1.24; log.md): the round trips and `ppm container|vm install`
   run `install.sh --sources /src`; a linked source is never pulled. The round trips not run yet
   (machines/10, with the person).
5. **On VMs, near the end:** onboarding (`setup/06`'s open items: apply wording, `--help` length,
   the Bitwarden secret at apply, answers files in the user repo, the old `setup:` runner, the VM
   test of `--answers`), then a tailscale onboarding profile and **tsm** (`tsm/01`,
   `items/anfs-n9lr-tailnet-ui.md`), then the phone (`remote-agents`).
6. **The simplification reviews**, as a **wheel audit** (the person, 2026-12-15): for each tool, one
   paragraph on what it adds over what it wraps and what deleting it would lose; then keep it thin,
   slim it, or replace it with the upstream tool. Build where anfs composes across tools, gives
   agents a contract, or nothing exists; wrap thinly where a mature tool exists; delete a wrapper
   that only renames. First candidates: vsm (fnox and the OS keychain; `items/anfs-1sw5-simplify.md`), pmm
   (against Lima and tart, more so after cloud-init), ppm's dotfiles half (against chezmoi, stow,
   home-manager). Likely to pass: pcm, psm, cim. And what 1-5 taught.
7. **chorus**, as revised 2026-12-15 (`units/chorus.md` decisions 12-20). **M8's first slice moved
   ahead** (the person, 2026-12-15): ~~`items/anfs-l00k-one-bus.md`~~ (built 2026-12-15, not pushed;
   log.md).
   - It gives two Macs one bus: NATS leaf nodes as a star, `host` on every event (spec 1.3.0),
     `chorus notify` and `anfs report show --host`.
   - The two-server test passed on this Mac.
   - The live test on the two Macs, and anfsd v0.5.0's release, wait for the person (the plan,
     "Needs the person").

   The rest of chorus: the user-level agent
   layer, built on the VMs: psm's space scope, then 03 harness layer, 04 workflow, 05 agent
   tooling moved in, 06 status, 07 next and note, 08 status line. ~~Decision 20, the base and the
   `chorus` stack~~ (done 2026-12-15, ahead of the rest: core cce5b7b, anfs 0.28.0, core/system
   0.2.0, pcm 0.13.0, ui 0.4.0; stack af71f22): the base runs no background process, `anfs
   install chorus` scales up; the report plan moved to the workflow package (`units/workflow.md`).
8. **cim and ctm** (`notes/cim-eval.md`, 2026-12-15): settle the cim / ctm / deploy / metal
   boundary (after reading backplane's cim docs), cim to anfs's conventions with its apply bug and
   fingerprints, the node and cluster plays, then ctm's contract and ctm.
   Progress: cim to anfs's conventions, the apply bug and the fingerprints done 2026-12-15
   (stack 990fac5, cim 0.5.0; `notes/cim-eval.md` "Done"); the boundary, the plays and ctm wait
   for the person.

- [ ] `chorus` (`units/chorus.md`, from `dev-process/README.md` Thread 1): chorus becomes an
      agent-first project manager in `stack/chorus`, outside the projects it manages
  - [x] `items/anfs-ko1r-guard.md` — merged and installed 2026-12-11 (see `log.md`): projects, `chorus check`/`brief`/`skip`, the Claude
        Code adapter, the skill, chorus out of obsidian (git hooks: 03)
  - [x] `items/anfs-bl0i-harnesses.md` — merged and installed 2026-12-11 (with 02b, see `log.md`): the OpenCode and Pi adapters
  - [x] decision 20 (2026-12-15): the base (`core/system`, no background process) and the
        `chorus` stack (`stack/stacks/chorus`: the bus, the dashboard, chorus); see `units/chorus.md`
  - [ ] revised 2026-12-15 (the agent layer; the workflow apart; anfs's agent tooling moves in):
        psm's space scope, then `03-harness-layer`, `04-workflow`, `05-agent-tooling`,
        `06-status`, `07-next-and-note`, `08-statusline`
  - Paused 2026-12-11 after 02: chorus is used on the next two units first; what goes wrong
    there shapes 03 and 04
- [x] stack/opencode and stack/pi pinned to their majors (2, 1); pi's `ANTHROPIC_API_KEY` from fnox
      (rjayroach/pi's `pi.toml`, the item avante uses) (2026-12-11). Pi's default provider is set
      after the person's first 1Password approval
- [x] `shell-frameworks` (`units/shell-frameworks.md`): stack/oh-my-zsh out of stack/zsh,
      stack/oh-my-bash on stack/bash; the first unit chorus manages in use. Decided 2026-12-11:
      p10k goes with oh-my-zsh; every zsh and bash file works without a framework
  - [x] `items/anfs-08jy-oh-my-zsh.md` — merged and installed 2026-12-12: plain zsh stands alone;
        stack/oh-my-zsh with p10k; history in `$XDG_STATE_HOME/zsh/history`
  - [x] `items/anfs-jg01-portable.md` — merged and installed 2026-12-12: one `sh/` file per
        package, `ANFS_SHELL`, `anfs_complete`, band-major loading (core, stack, cnfs, rjayroach);
        bash has everything zsh has. core/pmm not reinstalled (its old `05-pmm.conf`, a loose end)
  - [x] `items/anfs-lp0r-oh-my-bash.md` — merged and installed 2026-12-12: stack/oh-my-bash on
        stack/bash; our aliases win, noclobber off
- [ ] `secrets` (`units/secrets.md`): providers from the person's accounts, stack/fnox wraps, a package
      declares what its tool reads (`meta.fnox.wrap`), the person's source holds only values (one
      file per source), a per-command value by prefix (`PI__VAR`). Decided 2026-12-12; 01 and 02
      built (unmerged); 03 ready
- [ ] `vsm` (`units/vsm.md`): a generic vault and secrets manager on fnox, a plugin per backend
      (stack/1password ships 1Password's; opm goes). User scope first; spaces and ssh later. Decided
      2026-12-12. Order: vsm/01, vsm/02, then secrets/01–03, items/anfs-d2h7-item.md now (before secrets/03), items/anfs-wlms-secret.md after secrets/03
- [ ] `cli` 03–05 (`units/cli.md`): help in sections and colour for every tool (cim's), the
      status summary and NEXT convention, `-i` reviewed at a terminal. Then `items/anfs-eysi-revisit.md`
      (onboarding redone; op's steps removed 2026-12-12). Asked by the person 2026-12-12
- [ ] `tsm` (`units/tsm.md`): rewritten as guided Tailscale onboarding for dev hosts and the
      phone (`setup`, `join`, `doctor`, `device ls`); servers are Ansible's. Decided 2026-12-12;
      01 drafted, after secrets and vsm are both done
- [ ] `remote-agents` (`units/remote-agents.md`): herdr mobile from the phone to herdr-core on the
      Macs and Linux hosts: tsm, SSH per platform, herdr-core in stack/herdr, keep-awake. After tsm/01
- [ ] `prompts` (`units/prompts.md`): bash's prompt as polished as p10k's (oh-my-bash themes, or
      Starship in both shells), and one prompt owner per shell. An idea, 2026-12-12; to come back to
- [ ] `items/anfs-1sw5-simplify.md`: review after Bitwarden, tsm and remote-agents: simplify fnox's config
      chain (static imports) or keep it flexible
- [ ] `docs-cleanup` (`units/docs-cleanup.md`): anfs-dev's docs true again, the untracked work
      since 2026-10-24 brought in
- [ ] `harnesses` (`units/harnesses.md`): drop-in instructions, hooks and status line per harness,
      owned by each harness's package; chorus/07 after it

### Then: tooling

- [x] `items/anfs-rshe-work.md` — the `anfs <name>` seam, the tools as `anfs <resource>` commands,
      `anfs hooks`, `anfs work`. Merged into main in core, anfs-dev and docs 2026-10-19 (see
      `log.md`); `anfs-dev/dev` reinstalled here. VM and box checks deferred to "Last"
- [x] Two jobs at once through `anfs work`, its first real test (2026-10-19: 6 and 12 minutes, merged):
  - [x] `items/anfs-ps91-move.md` — the rest of the move (the package and the docs space are done)
  - [x] `items/anfs-gizn-one-shape.md` — psm without `skills`, `wsm repo`, every list in one shape
- [x] Remove the old worktrees under `~/anfs-dev` (merged) and the directory (2026-10-19; the
      leftovers archived in `~/.local/state/anfs-repair-2026-10-19/anfs-dev-leftovers.tgz`)
- [x] CLAUDE.md becomes AGENTS.md in core, stack and anfs-dev (2026-10-19); each CLAUDE.md is
      `@AGENTS.md`, since Claude Code reads only CLAUDE.md

### Then: the linker, then wsm on it (no stow)

Moved ahead of the rest of stacks and setup (2026-10-21).

- [x] `items/anfs-r88t-link-library.md` — merged 2026-10-21 (see `log.md`; VM checks deferred)
- [x] `wsm-spaces` (`units/wsm-spaces.md`, decided 2026-10-21; replaces "wsm without levels"),
      ahead of linker 02–04:
  - [x] `items/anfs-lkuz-spaces.md` — merged 2026-10-21 (see `log.md`; by-hand steps there) — a space is a directory with `space.yml`, ids are paths, no
        tracker, `wsm status` folded into `wsm list`
  - [x] `items/anfs-g662-repo-lib.md` — merged 2026-10-21 — `lib/anfs/repo.sh` shared by `anfs src` and `wsm repo`
  - [x] `items/anfs-w4gw-skills-and-links.md` — merged 2026-10-21 — `lib/anfs/skill.sh` (psm on it), `wsm skill`, `links:`
- [x] `items/anfs-iy80-links-and-files.md` — merged 2026-10-22 (see `log.md`; by-hand steps run) — `links:`, `files:`, `platforms:` in package.yml and space.yml; relative links; directory links; before config/03
- [x] `config` (`units/config.md`, decided 2026-10-21): per-tool settings, `<tool> config`, `ANFS_WORK`
  - [x] `items/anfs-obvd-tool-env.md` — merged 2026-10-22 (see `log.md`) — `~/.config/<tool>/<tool>{,.local}.env`; `anfs.conf` goes
  - [x] `items/anfs-9tgz-config-command.md` — merged 2026-10-22 (see `log.md`) — `lib/anfs/config.sh`: `<tool> config list|get|set|unset`,
        `anfs config list --all`
  - [x] `items/anfs-ca1h-work-switch.md` — merged 2026-10-22 except the user repo's pjm branch (waits for the person; see `log.md`) — `ANFS_WORK=<job>` runs a job's tools on live data (after linker/02)
  - [x] `items/anfs-j4ba-pcm-local-env.md` — merged 2026-10-22 (see `log.md`) — `~/.config/pcm/containers/<name>/local.env`; `env/` goes
  - [x] `items/anfs-51ww-xdg-rule.md` — merged 2026-10-22 (see `log.md`) — CONFIG/STATE/DATA/CACHE/RUNTIME in AGENTS.md; the audit's fixes
- [x] `items/anfs-mxxo-move.md` — merged 2026-10-22 (see `log.md`) — `lib/anfs/move.sh` (checks, the move with its history, one cli helper);
      `ppm move` and `wsm move` written in each tool; anfs-dev's `move.sh` goes (2026-10-22; after the config unit)
- [ ] Next (asked 2026-10-22 from the cnfs session, which is working through its tickets):
  - [x] `items/anfs-7ez6-anfs-report.md` — merged 2026-10-22 (see `log.md`; by-hand steps run) — `anfs report`: diagnostics plus the issue, filed where
        `ANFS_REPORT_TO` says (`github`, the shipped default, or a file: here
        `~/spaces/anfs-dev/docs/BACKLOG.md` in `anfs.local.env`); an `anfs-bug-report` skill in core
        that only runs it
  - [x] `items/anfs-9ozx-run.md` — merged 2026-10-22 (see `log.md`; smoke test run here) — `pcm run <service> -- <cmd>`: a one-off container from a service's
        definition (image, env, network, mounts, labels), removed on exit unless `--keep`;
        `pcm-containers` says plain `podman run --rm` is right for a stock image; also fixes
        `pcm show`'s mounts format on podman 6 (from Last)
- [x] `items/anfs-8cgg-repo-push.md` — merged 2026-10-22 (see `log.md`) — `anfs src push` and `wsm repo push` on `repo.sh` (asked 2026-10-22)
- [ ] `agents` (`units/agents.md`, `AGENT-NATIVE.md`, decided 2026-10-23): the A in ANFS; ahead
      of setup and deploy, which are redesigned around spaces as agent homes
  - [x] `items/anfs-fg1v-events.md` — merged 2026-10-23 (see `log.md`; anfs-dev has its id, the others wait) — space ids; `lib/anfs/events.sh` (`anfs_emit`, the JSONL log in
        STATE by space id); `wsm events ls` and `anfs events ls` (`-f`, `--once`); `anfs report`
        emits `report.*`
  - [x] `items/anfs-6gjf-daemon.md` — 02a, 02b, 02c merged 2026-10-23 (the bus and podman events live here; anfsd from source until runtime v0.3.0 is pushed and pinned; anfs-dev's dispatch rules committed disabled; 02d "safe to turn on dispatch" merged and installed 2026-10-24; the rules stay off until the person turns them on) — the bus is NATS + JetStream: `core/nats` (nats-server and the nats
        CLI as pinned release binaries, localhost, JetStream store in STATE, launchd / systemd
        --user); `core/anfsd` (Go, `anfs-io/runtime` `go/`, prebuilt and pinned) ships the JSONL
        spool into it, runs dispatch rules and supervises agents (not a broker); `access:` in
        `space.yml` given to the harness at dispatch
  - [x] `items/anfs-ghqz-ui.md` — merged and running here 2026-10-23; accepted by the person 2026-10-24 (installs and removes from the ui, live events, sortable tables 0.3.2) — anfs-ui on events and `podman events`, its polling a slow reconcile; the
        person's first acceptance test of the bus
  - [ ] `items/anfs-yaem-inbox.md` — 04a merged and installed 2026-10-24 (landing, the policy in force, `anfs inbox`, anfs-dev's rules `land: [merge, install]`; see `items/anfs-yaem-inbox.04a-log.md`); 04b (the ui's inbox) next — approvals as events; `anfs inbox`; per-space `approvals:` (the ui shows them)
  - [x] `items/anfs-orrt-spec.md` — 05a and 05b merged and installed 2026-10-24 (anfs-io/events public, v1.0.0 tagged; v1.1.0 written, untagged) — our CloudEvents 1.0 profile (types, extensions, NATS subjects) as a
        standalone, language-neutral spec (`anfsv: 1`) with
        conformance examples (event files any implementation must accept and produce), type namespaces
        per layer (`io.anfs.*`, `io.cnfs.*`, `io.lgat.*`) and the spool as a way in for any language; what cnfs's
        Rails component (on cnfs's roadmap) builds against
    - [ ] `items/anfs-604g-coordinator.md` — 06a, 06b, 06b2 (hooks in the user scope), 06c (notifications, the ui's coordinator column) and the status line merged and installed 2026-10-24; polish (root-only candidates, `anfs report ls`, inbox total) in progress — a lease per role and space, `wsm listen`, the Claude Code adapter
  - Retiring today's improvisations (in the plans named): the BACKLOG grep watcher → a dispatch
    rule on `report.filed` (done in 02b: anfs-dev's `fix-core-report` and `fix-stack-report`,
    committed `enabled: false` until the person turns them on; then the grep session ends);
    "cnfs must SendMessage anfs-dev" → the role's inbox (02/04, the rule withdrawn then); `anfs
    report wait`'s git polling → `wsm events ls -f --once` (event route in 01, polling removed in
    02a); BACKLOG.md stays as a view the bus writes, `ANFS_REPORT_TO` naming the sink (done in
    02b: the records in STATE, anfsd's sink renders them; report ids unique per space, which ends
    the r-YYYYMMDD-N collision)
- [x] `stack/go` — merged 2026-10-23 (`items/anfs-0xhf-stack-go.log.md`; go1.27.3 here) — Go through mise, like `stack/ruby`; pulled in by `anfs-dev/dev` (for agents/02)
- [ ] `items/anfs-vyne-owned-files.md` — `anfs mv`, `anfs owner`, `anfs status`; what becomes of
      `ppm move` (and its tests) to be discussed first
- [ ] `linker/06-move-more` — `move` for pcm, pmm and psm (after their suites are back on)
- [x] `items/anfs-b619-pvm-to-ovm.md` — merged 2026-10-21 (see `log.md`); pvm leaves core as `ovm` in `stack/obsidian`; vaults stop being a
      resource (`units/ovm.md`). Independent of the linker; runs beside it (2026-10-21)
- [x] `items/anfs-0o0q-vaults-home.md` — merged 2026-10-22 (see `log.md`; `~/vaults/apex` made by hand until the person's `user/obsidian` layer declares it) — `~/vaults` is the list; no registry or scan (after linker/02 and config/01)
- [x] `items/anfs-r0hj-vault-spaces.md` — merged 2026-10-22 (see `log.md`; apex steps run, its two cnfs links too) — `vault.yml` (spaces_path, exclude, vocabulary); `ovm space`
      replaces `ovm link`; links in `~/.config/ovm/links.yml` (ovm is the only bridge to wsm)
- [x] `items/anfs-2ekh-workflow-init.md` — merged 2026-10-22 (`ovm sync`/`update`, psm's convention; apex synced, Templater 2.26.0) — `ovm init`: Templater, Shell commands, Meta Bind (pinned, sha256),
      settings and templates copied if missing
- [x] `items/anfs-v5b1-tasks.md` — merged 2026-10-22 (pjm's source line in the user repo waits for the person) — `ovm tasks`: open `- [ ]` tasks with pjm's ten fields (after 04)

### Then: stacks (`units/stacks.md`, decided 2026-10-19)

- [x] `items/anfs-x74c-stacks.md` and `items/anfs-cg77-container-manifest.md`, as two jobs at once (merged
      2026-10-19; see their `log.md`)
- [x] Small jobs once 01 and 03 are merged (2026-10-19, merged):
  - [x] `ppm list`: `PACKAGE STATUS VERSION` (`installed`, `outdated`, `-`), as `anfs list` is
        for stacks; its `--json` readers (01's stack record) in the same change
  - [x] stack's containers: each README keeps only what cannot be derived (why, first run,
        gotchas); data dirs, ports and image come from `compose.yml` through `pcm show`,
        description and attribution from `container.yml`
- [x] `items/anfs-ohgz-system.md` — the toolkit is the `system` stack; implode is `anfs remove system`
- [x] anfs-ui into core, before boxes (decided 2026-10-19; done 2026-10-19):
  - [x] `containers/ui` in core (merged 2026-10-19): a Containerfile that builds the gems (`dev`
        target; `release` copies the code), the code mounted read-only from the source so it is
        developed on the host. Not in `system` yet (`pcm install` starts a service): `pcm up ui`
  - [x] `items/anfs-tz42-rpc.md` — `anfs rpc` (merged 2026-10-19)
  - [x] `items/anfs-smnb-socket.md` — the launchd / systemd socket, the token, pcm's `toolkit:` grant
        (merged 2026-10-19; loading it on this Mac is `ppm install core/anfs`, see its `log.md`)
  - [x] `items/anfs-sj57-anfs-ui-client.md`, reduced: the app calls the API instead of running the
        tools; `status: running` in `system`; every panel on the current lists; `.env.schema` for
        where it listens (loopback by default). Merged 2026-10-19; for you to try (its `log.md`)
- [ ] `setup` (`units/setup.md`, decided 2026-10-19): onboarding becomes ordinary commands. `-i`
      asks for what is missing; a manifest's `setup:` lists what to run; offboarding is its reverse
  - [x] `items/anfs-dkhj-interactive.md` — `-i, --interactive` on every command (merged 2026-10-19; try
        it at a terminal, see `log.md`)
  - [x] `items/anfs-1ha4-git-account.md` — the first slice: `git account` and `ssh-key` as commands (merged
        2026-10-19; to try: `ppm install stack/git stack/ssh`, `git account add -i`)
  - [ ] `setup/02-setup` — `setup:` in `stack.yml`, the runner, its record and reverse — plan to write
  - [ ] `setup/03-steps` — the onboard steps as `add` commands; `anfs onboard` goes — plan to write
  - [ ] open questions 1 and 2 (a space's setup), then `04-spaces`, `05-forms`
  - input: r-20261022-4 in BACKLOG.md (partitia: a per-space fnox.toml with a 1Password
    provider on the space's service-account token, a discoverable provider name, inheritance by
    app dirs, activation on cd, no unlock prompt with the token set); the person wants it covered
- [ ] `items/anfs-9mr4-boxes.md` — a stack onto a container or VM; replaces `items/anfs-t8hc-boxes.md`
- [ ] `items/anfs-xkgt-roundtrips.md`

### Then: features

- [ ] `items/anfs-tys9-run-exec-snapshot.md` — first read the plan and its six questions
- [ ] `container-images/02-pcm-image` — plan to write
- [ ] `toolkit-api` — first settle its questions 2 and 3; plans to write
- [ ] `deploy` — moved to `ROADMAP-apps.md` section 2 (2026-10-19), as `pim`
  - input: r-20261022-7 in BACKLOG.md (cnfs: production provisioning with `pcm provision`'s
    interface, one app definition across footprints, pcm-style commands, secrets from the space
    via fnox, wildcard DNS/TLS for tenant subdomains, per-tenant migration and backup in releases)
- [ ] `metal` — plans to write
- [ ] **pcm: every web service behind the proxy** (decided 2026-10-27, after the ui stopped answering when the Mac's IP changed): stack/traefik already exists (`x-pcm.provides: proxy`, `x-pcm.ingress`, `pcm up` starts it first, routes from labels over the podman socket), but no service in core uses it and the ui, Grafana and authentik publish their own ports on 0.0.0.0. The work: the ui (core/containers/ui) and the stack web services declare `ingress:` and publish nothing; the proxy is the only listener, with hosts, IPs and networks (CIDR, e.g. 172.31.3.0/24) in one place; TLS there (a local CA such as mkcert/step-ca, or Tailscale certs; ACME on servers); the ui's own host check accepts what the proxy forwards. Limits to say in the plan: behind podman's port forwarder the proxy does not see the client's address either, so "which machines may connect" stays a host firewall's job; TCP services (postgres, valkey) are not HTTP (Traefik TCP routers, or loopback only); a core service depending on stack/traefik needs layering checked (core may not depend on stack: pcm's `provides: proxy` is the indirection). Plan to write
- [ ] **CI/CD, pending a private GitLab** (decided 2026-10-24; the GitHub repos are public, but the person plans a private GitLab and CI goes there): the full suite with `slow` and without `timing` on Linux and macOS, runtime's `go test -race`, the runs' history kept as an artifact. Also where pmm's and pcm's suites run (see Last). Until then the full suite runs on this Mac after each merge (`notes/dev-speed/post-merge.md`)

### Last

- [ ] **Test `pcm up` and `pcm machine resize` on this Mac** (merged untested 2026-10-19, with
      `stacks/03`): an idle podman machine too small for what starts is resized, then started;
      with containers running, `pcm up` refuses with the numbers; `pcm machine resize` by hand
      (and its confirm). Needs a container with `memory:` in its `container.yml`
- [ ] `audit`, first pass: the "first hour" and "why not what exists" lenses (moved here
      2026-10-19)
- [ ] **How pmm's and pcm's tests are run from now on (you and me).** Their bats suites are off
      since 2026-10-19: they took most of the test time and ran on every change. Decide how you
      run them by hand (`ANFS_TESTS_PMM_PCM=1 packages/anfs/tests/all pmm pcm`) or how CI/CD
      runs them, and when (before a merge that touches pmm or pcm, nightly, before a release).
      Until then no agent runs them, and each plan's log says they were not run
- [ ] **Review testing together (you and me), before any VM or long-running test is launched.**
      The test categories (unit bats with stubs, the e2e scripts, the round trips, boxes, tart,
      Linux hosts, CI), and for each: what it proves, how it runs, when (while working, before a
      merge, nightly, before a release) and where (this Mac, the Debian box, CI). The outcome
      decides how the deferred tests below are run
- [ ] **The deferred VM tests** (decided 2026-10-19: none run until everything above is built,
      they take too long). Every plan's Verification items that boot a VM or a test box: `pmm`'s
      e2e (Debian, Fedora), two jobs' e2e at once, the round trips (Debian, Fedora, macOS), the
      tart build, `anfs work install` into boxes, a Linux host. Each plan's log lists its own
      as deferred; collect them here when they are run

- [ ] **ppm audit (after the dust settles):** what ppm still does that predates the anfs tool
      suite and belongs in the shared libraries (candidates: `core.sh`'s helpers, the legacy list
      name hook, the source hooks, anything `file`-like left after linker/03)
- [ ] `linker/04-dry-run` — `-n` on every command that changes files, records or repos (moved here
      2026-10-22; questions in the conversation: scope incl. runtime up/down, one contract, one vocabulary)
- [ ] **The opt-in shell `mv` wrapper** (`ANFS_SHELL_MV=true`; linker 03 section 5 and
      `units/linker.md` 3.2): moved here from linker/03 (2026-10-22)
- [ ] **One platform function:** `os()` (macos/linux) and `platform()` (macos/distro) are one
      question; merge them in `lib/anfs/platform.sh` and refactor the callers (moved there, unmerged,
      in linker/02)
- [ ] **An `anfs-tools` skill in core** (beside `pcm-containers` and `pmm-images`; asked for
      2026-10-22 from the cnfs session that built `partitia`): writing or changing an anfs tool
      in `~/.local/bin`, as a short authoring checklist with `ventoy` as the model. What it
      gathers from AGENTS.md, by link rather than copy: the bootstrap header and lib order, the
      command line (`cli_cmd`/`cli_group`, kinds and `complete_<kind>`, `--passthrough`), lists
      ("Lists and --json": first column the resource, `STATUS` second, never `NOTE`), messages
      and the log, `<tool>.env` and the `config` group, the XDG rule, shell integration (the
      `sh/` tier, the `cd` wrapper through `_anfs_cd`, `zcomp`), and bats isolation (temp
      `HOME`, `ANFS_LOG=off`, stubs). Motivation: gem-local had drifted (`NOTE`, fixed in stack
      764d5b3)
- [x] **`pcm show` fails on a created container** (taken into `items/anfs-9ozx-run.md`, 2026-10-22; fixed in items/anfs-9ozx-run.md, with a test pinning the format) (podman 6.1.1): `inspect.sh:199`'s format uses
      `{{$.Name}}` inside `range .Mounts`, and `$` is now the list of inspect results, so the
      mounts section errors (`can't evaluate field Name in type []interface {}`). Fix, tested
      by hand: `{{$n := .Name}}{{range .Mounts}}{{$n}}…`. ("Exited … 292 years ago" is podman's
      own `ps`, not pcm's)

- [ ] `audit`, in full
- [ ] `tutorial` — "From dotfiles to deployment"

### Done

- [x] Testing cut down (2026-10-19): `packages/anfs/tests/all` runs every bats file in parallel; pmm's and pcm's suites are off (core 1066363), so the full run was about 30 s then (about 2 minutes by 2026-10-24, measured: see "For an agent running this list")

- [x] `machine-images`: tested (the walk, the tart build, the Debian box, the amd64 PC: most
      checks run, all passed), merged into main in core, stack and docs, pushed (2026-10-19)
- [x] This Mac repaired after the merge (2026-10-19): pim's VM, disks and links gone; the core
      source renamed `anfs` → `core` here; `anfs-dev/dev` installed and the git hooks wired
      again; docs at `~/spaces/anfs-dev/docs`, infra and website at `~/spaces/anfs-admin/`.
      Kept aside in `~/.local/state/anfs-repair-2026-10-19/`
- [x] By hand: `core/dev` moved to `anfs-dev` with the docs space (core 15d1aaa); `pvm` moved
      from the user source to core (450241b)

- [x] `items/anfs-w6iv-fold-pim-into-pmm.md`, `04-iso-commands`, `02-image-definition`,
      `03-provisioners`: built on the branch 2026-10-13, Mac only

## The units

| # | Unit / plan | What it does | Needs from you first | Status |
| --- | --- | --- | --- | --- |
| 1 | `machine-images` / `01-fold-pim-into-pmm` | pim becomes `pmm image`; `run`, `exec`, the `snapshot` group; `machines/images/` and `machines/networks/` | Read `units/machine-images.md` and plan 01. Agree the command list in **step 1b** | merged 2026-10-19 (see `log.md`; what was not run is listed there) |
| 2 | `container-images` / `01-run-exec-snapshot` | pcm gets `run` and the `snapshot` group, so the two tools match | Read the plan and its six open questions | plan drafted 2026-10-13, awaiting review |
| 3 | `machine-images` / `04-iso-commands` | One `iso` group in `anfs`, `pmm` and `ventoy` | Nothing | merged 2026-10-19 (see `log.md`; what was not run is listed there) |
| 4 | `machine-images` / `02-image-definition` | Everything a build runs is in the image's directory; `show` prints the plan; `image new` | Skim the plan after step 1; it will read differently then | merged 2026-10-19 (see `log.md`; what was not run is listed there) |
| 5 | `machine-images` / `03-provisioners` | The provisioner contract; `sh` and `anfs` behind it | Nothing: the step variables are `ANFS_IMAGE_*` | merged 2026-10-19 (see `log.md`; what was not run is listed there) |
| 5a | `dev-source` / `02-work`, `01-move`, `03-boxes` | The `anfs <name>` seam and the tools as `anfs <resource>`, `anfs hooks`, `~/work/<job>/` and `anfs work`; then the rest of the move to `anfs-dev` (bats suites stay in core); then (03, superseded by `items/anfs-9mr4-boxes.md`) | `03-boxes` needs step 2 | `core/dev` and the docs space moved by hand 2026-10-17; `02-work` merged 2026-10-19 (VM checks deferred); `01-move` (the rest) next |
| 5c | `cli` / `01-one-shape` | psm without its `skills` group; `wsm repo`; every list's first column the resource as `source/name`, `STATUS` everywhere | Nothing | merged 2026-10-19 |
| 5d | `stacks` / `01`–`05` | `stacks/`: manifests of resources applied to a target; `anfs install\|remove\|list\|show -t`; `system` is the toolkit; `container.yml`; boxes; the round trips as stacks | Nothing | plans written 2026-10-19 |
| 5b | `machine-images` / `05-pmm-optional` | pmm and qemu leave the default install; pcm stays | Nothing | deprecated 2026-10-19: a new install strategy replaces it |
| 6 | `container-images` / `02-pcm-image` | `pcm image list\|build\|pull\|export\|remove\|prune` | Plan not written yet. Revisit the placeholder on provision steps in container builds | plan to write |
| 7 | `toolkit-api` / `01`–`05` | `anfs rpc`, the socket, anfs-ui as a container in a default install | The macOS test below, then settle the unit's open questions 2 and 3 | draft unit |
| 8 | `deploy` / `01-targets`, `02-proxmox-publish` | The deploy tool; a build becomes a template on a PVE host | Read `units/deploy.md` (not read yet). Name the tool (`pdm` is a placeholder) | plans written |
| 9 | `deploy` / `03-deployments` | Deployments over OpenTofu | Details are written after step 8, against the real host | outline |
| 10 | `metal` | Network install from an image definition; the old laptop; pcs | Plans are written after steps 5 and 8 | outline |
| A | `linker` / `01`–`03` | Our own linker replaces GNU stow in ppm, wsm and the bootstrap; per-platform files in `package.yml`; `anfs owner`, `anfs mv` (files, and a package between sources: `ppm move` goes), `anfs status` | Read `units/linker.md` (it answers the three questions on stow) | plans written |
| B | `profiles` / `01-profiles` | Hosts and roles in a source; `anfs profile apply` | Read `units/profiles.md` and its three open questions | plan written |
| Y | `audit` | Clean agents with none of our context judge the toolkit through seven lenses (first hour, why not what exists, architecture, safety, agent as user, ...); we answer each finding | A first pass (two lenses) can run once `machine-images` is merged; the full one before Z | placeholder |
| Z | `tutorial` | "From dotfiles to deployment": the whole toolkit as one story in chapters, a team and their agents taking a todo app from idea to deployment | Everything above built | placeholder |

## For an agent running this list

- **An orchestrator makes the job; an agent works only in it.** `anfs work new <job> <repo...>`
  (a source's alias: `core`, `stack`, `anfs-dev`; or a space's repository: `docs`) makes
  `~/work/<job>/` with a worktree of each repo on the branch `<job>`, and gives the job its number.
  `anfs work add <job> <repo>` brings in another. The agent is given the job's path (`anfs work
  path <job>`) and edits nothing outside it. The checkouts under `~/.local/share/anfs/sources/`
  are the live install (the tools on PATH are linked from them) and stay on main: never edit them,
  never `git worktree add` by hand, and never run `ppm install`, `anfs install`, `wsm install` or
  any `implode` on this host.
- **Every test runs through the job**: `anfs work run <job> core -- bats packages/<tool>/tests
  </dev/null` (the repo after the job is the worktree it runs in; without one, the job's
  directory, which holds the worktrees and no `packages/`). That sets the job's variables (`anfs work env <job>` prints them): its own
  `PMM_SOCK_DIR`, ssh port range, `TMPDIR` and `ROUNDTRIP_SRC_ROOT`, so two jobs' tests never
  meet each other or the live install. anfs-dev's suites: `anfs work run <job> anfs-dev -- bats
  packages/dev/tests </dev/null`.
- **Never touch real state.** `~/.local/share/pmm`, `~/.local/state/pmm`, `/tmp/pmm-<uid>` and
  tart's store hold running machines. The bats suites and `tests/e2e` isolate themselves, and
  core's `isolation.bats` fails a suite that names the live socket directory, points a `*_HOME`
  at a real home, writes under the real `~` or kills by pattern. Anything run by hand gets its
  `*_HOME` variables pointed at a temp dir. The ISO store (`~/.cache/anfs/isos`) is shared and
  read-only. No broad `pkill`; kill only the pids you started.
- **One plan per agent, in the checklist's order.** Read the unit file and the plan first. Commit on the branch as you go; do not push. Write its log when it is done: the item's `## Log`, or its `<id>-<slug>.log.md` when it is long (FORMAT.md 2.5).
- **pmm's and pcm's tests are off until further notice** (2026-10-19). Their helpers skip
  every test and `tests/all` leaves them out. Do not set `ANFS_TESTS_PMM_PCM`; a plan that
  changes pmm or pcm says in its log that their suites were not run. See "Last".
- **Tests while working: only the file you touch** (`bats <file> -f <name>` for one test).
- **The full run, once, at the end of a plan**: `anfs work run <job> core -- packages/anfs/tests/all` (every bats file but pmm's and pcm's, several at once: about 2 minutes, measured 2026-10-24, most of it `wsm/tests/listen.bats`'s fixed sleeps; it starts the files that took longest last time first, and each test has 120 s). A reviewer reads the code and runs only what it needs to check a finding; it does not run the full set.
- **Nothing that boots a VM or a test box runs** (pmm's e2e, the round trips, the harness, tart):
  those are deferred to the end of the list, after the testing review there. The log names each
  deferred item.
- **Stops for a person**: before a branch merges (then `anfs work remove <job>`, which refuses
  unmerged work); before any step whose "Needs from you first" is not done; before anything that
  needs hardware or a PVE host.
- bats is Homebrew's `bats-core`. Run it with `</dev/null`.
- **`ANFS_WORK` is never set in a test** (config/03): `anfs work run` unsets it, and so do the
  test helpers; a test that needs the switch sets it for one command only.

## Why this order

- **Step 1 first**: every other step uses its command names and directory layout.
- **Step 2 straight after**: step 1 changes pmm's snapshot commands. pcm should not stay on the
  old form for long, and the change is small.
- **Step 3 before 4**: it is small, nearly independent, and step 4 uses catalogue ids for ISOs.
- **Step 7 can move.** `toolkit-api` depends on nothing. It can run alongside steps 3 to 6, or
  jump ahead if the dashboard matters sooner. Its request examples use step 1's command names.
- **Step 5a when `machine-images` is merged**: that branch moves the images and rewrites the
  tests, so the split waits for it. It is the natural point to merge anyway: the unit is done.
  If step 2 has not run by then, its `ppm container` changes are made in `anfs-dev`.
- **`anfs work` is the first thing after the merge**, ahead of the move it was planned behind:
  agents do the work, and it is what gives each job its own trees, ports and sockets. The rest
  of the tooling (the move, the AGENTS.md rename, 5b) follows as jobs run through it.
- **A and B are lettered, not numbered: they depend on nothing above.** `linker` touches ppm,
  wsm and `install.sh`, which the `machine-images` branch does not, so it can run as its own job
  in parallel. `profiles` is better after `linker` plan 02 and step 5b.
- **Deploy and metal last**: they build on finished images, and you have not reviewed them.

## Decisions already made (so they are not reopened by accident)

- Packer is not used. pim's mechanism stays; it measured 151 s for Debian on Apple silicon.
- `pmm image` is the reference API; `pcm image` follows it. One list (no `builds`), `test` not
  `verify`, `export` not `publish`, `prune` not `clean`.
- `run <image>` is ad hoc, `up <machine>` is from a definition. `create` is gone
  (`run --no-start`). No command writes a machine or network definition.
- A machine made by `run` is recorded with its disk in `$PMM_DATA_HOME`, never in `~/.config`.
- A tool owns one top-level directory of a source: networks and images are under `machines/`.
  `containers/images/` is reserved, not used.
- `pmm network create` makes a network and records it in pmm's data, as `run` does a machine.
- A `Containerfile` lives with the code it builds; a source ships the service that pulls the image.
- Apps ship as containers and reach the host through the toolkit's one API.
- pmm never creates or changes a host bridge. Installed hosts are born with one (`metal`).
- What a provision step sees is `ANFS_IMAGE_*` (tool-neutral); pmm's own settings stay `PMM_IMAGE_*`.
- Packer and UTM are out of stack.
- Dev and test assets live in the `anfs-dev` source (`user.list`, not a default); each tool's
  bats suite and e2e stay beside its code in core.
- No backwards compatibility with pim.

## Still open

| Question | Where | Blocks |
| --- | --- | --- |
| What may an API caller do by default: read-only, or everything | `toolkit-api` question 3 | step 7 |
| The deploy tool's name | `deploy` | step 8 |
| Where amd64 images for Proxmox are built (the Mac emulates) | `deploy` plan 02 | step 8 |
| Does pcs deploy through the deploy tool | `metal` | step 10 |

## Someday

- **cloud.anfs.io** (the person, 2026-12-14): a hosted service doing for anfs hosts what herdr's
  cloud does for herdr (sign-in, invites, relays, a host list beyond one tailnet). Not now: anfs
  UIs stay on localhost and hosts are reached with Tailscale SSH (`items/anfs-n9lr-tailnet-ui.md`).

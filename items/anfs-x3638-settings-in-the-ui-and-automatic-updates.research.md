---
type: document
kind: research
created_at: "2026-12-20T10:29:09+08:00"
description: "What anfs has today for settings and updates, and what macOS, Homebrew, unattended-upgrades, Tailscale and Docker Desktop do that is worth copying"
generated: {by: claude-code, at: "2026-12-20T10:27:15+08:00"}
---

# Research: Settings in the ui, and automatic updates of anfs core: a check, a note, Install now or tonight

For [anfs-x3638](anfs-x3638-settings-in-the-ui-and-automatic-updates.md).

Read from core main (d31b454, anfs 0.49.0, ui 0.37.1) and the 0.50.0 work in progress
(`~/work/release-0.50-core`, core@38d2d28 plus uncommitted `src set-ref`). Nothing changed.

## What anfs has today

- **The installed code is the source checkout.** `~/.local/bin/anfs`, `ppm` and the libraries are
  links into `~/.local/share/anfs/sources/core/packages/*/home/`. Moving core's checkout moves the
  running tools at once; what does not follow by itself is what a package's hooks did (services
  written, binaries downloaded: anfsd from its pin), the containers (ui) and the person's data
  formats (space.yml, a store's FORMAT).
- **Sources already update themselves on use.** `ANFS_UPDATE_CACHE_DURATION=86400` (anfs.env):
  `ppm install`, `pcm up`, `anfs install` pull a source older than a day, fast-forward only, never
  dropping a commit (anfs-ox8c). On edge (core on main) the tools move under the person about
  daily already; the hooks, restarts and migrations do not. With a tag `ref:` (0.50.0's `anfs src
  set-ref core v0.50.0`) `src update` fetches and prunes tags and leaves HEAD at the tag: a stable
  host does not drift, so moving it is an explicit change of ref.
- **The release is one version.** `release.yml` at core's root (0.50.0) names the parts: core
  (anfs-io/system), runtime (anfsd, pinned by `packages/anfsd/pins.yml` with sha256 per platform)
  and events. A core tag implies the others, so the check needs core's tags only. Main carries
  `X.Y.0-dev.N`; `lib/anfs/version.sh` orders them as semver (`anfs_version_cmp`,
  `anfs_version_newer`), which the check reuses.
- **Settings**: `anfs.env` (shipped, commented defaults) and `anfs.local.env` (the host's), `anfs
  config list|get|set` (`lib/anfs/config.sh`); `settings.bats` holds every `${ANFS_X:-…}` to a
  line. Through `anfs rpc`, `config list` is a read and `config set` a write (the ui has
  `toolkit: write`).
- **Services**: `lib/anfs/service.sh` writes launchd agents and systemd user units for
  long-running services only (KeepAlive / Restart=on-failure). No timer and no one-shot: launchd's
  `StartInterval` / `StartCalendarInterval` and systemd's `.timer` (`OnCalendar=`,
  `RandomizedDelaySec=`, `Persistent=true`) are the missing piece.
- **Detached runs** (anfs-zpilh): `{"detach":[[...],...],"name":...}` runs a sequence outside the
  request, in its own process group (Linux: `systemd-run --user`), recorded under
  `$ANFS_STATE_HOME/rpc/detached/<name>/`; the ui's restart controller polls it and reloads. The
  update is a detach of the same shape, longer.
- **Events and notify**: `anfs_publish --host <type>` writes the host scope (`events/host/`), so
  `update.available` needs no space. `anfs notify` is the one notifier; anfsd delivers only for a
  space's `- {on: <type>, notify: person}` rules, off by default (anfs-hgiui decision 8). A host
  event has no space whose rules could turn it on: the gap Q3 of the plan asks about.
- **Busy**: leases (`lib/anfs/lease.sh`, `$ANFS_STATE_HOME/leases/<space>/<role>.json`, state
  listening/working, pid) say an agent holds a role without naming a harness; anfsd knows its
  dispatched runs; ppm and the sources take locks. An open terminal or an agent session that took
  no lease is invisible to core: a contract (a package's declared busy probe) is the layering-clean
  way to learn of one.
- **The ui**: a System page and menu (`/system`), the stale banner and Restart (`Views::StaleBanner`,
  `Anfs::Restart`), ruby_ui's components loaded whole (`lib/anfs/ruby_ui.rb`: `RubyUI::Switch`
  is there). The anfs-ui-page skill's list parts do not apply to Settings (no facets, no table);
  its route, show-page, rail, spec and headless Chrome rules do.
- **Gaps found**: no `ppm upgrade` that leaves the packages' third-party software alone; no
  downgrade path (`ppm upgrade` installs newer versions; a rollback reinstalls from the old tag,
  `ppm install -r`); `src set-ref` takes a tag or a branch, not a commit (an edge rollback needs
  one); anfsd has no drain (finish what runs, start nothing new).

## What others do, and what to copy

- **macOS Software Update.** A master "Automatic updates" with separate switches: check, download,
  install macOS updates (off by default), install app updates, install security responses and
  system files (on by default; no restart). When an update waits: "Update Now" or "Install
  Tonight"; tonight needs the Mac plugged in, and it asks again if it could not. *Copy*: the split
  between check (on) and install (asks); "tonight" as a choice per update, not a schedule the
  person configures; the condition check before an unattended install (power there; busy here).
  [Apple: keep your Mac up to date](https://support.apple.com/guide/mac-help/mchlpx1065/mac),
  [About background updates](https://support.apple.com/en-by/101591).
- **Homebrew autoupdate** (`brew autoupdate start 24h [--upgrade]`, a launchd agent). Default is
  `brew update` only (the catalog), `--upgrade` opt-in, `--only=` to scope it, `status` / `logs` /
  `stop`. *Copy*: the catalog refresh is harmless and can be automatic, the upgrade is opt-in; a
  `status` and a log of every run; `stop` keeps the unit. (anfs already sets
  `HOMEBREW_NO_AUTO_UPDATE=1` for its own brews: anfs's update must not upgrade unrelated brew
  software either.) [homebrew-autoupdate](https://github.com/Homebrew/homebrew-autoupdate).
- **unattended-upgrades** (Debian). Two systemd timers, `apt-daily.timer` (download) and
  `apt-daily-upgrade.timer` (install), each with `RandomizedDelaySec`, catching up after a missed
  run; `Origins-Pattern` limits what is installed (security only by default); reboot off by default,
  `Automatic-Reboot-Time` to choose when; a mail on failure. A known surprise: random delays and
  catch-up put a reboot at an hour nobody chose. *Copy*: separate check and install timers; a
  randomized delay on the check (many hosts do not hit GitHub at once); `Persistent=true`; an
  install restricted to its origin (core's packages only); restarts at a fixed hour the person
  knows, never a randomized one. [Ubuntu: automatic updates](https://documentation.ubuntu.com/server/how-to/software/automatic-updates),
  [Debian wiki: PeriodicUpdates](https://wiki.debian.org/PeriodicUpdates),
  [unattended-upgrades](https://github.com/mvo5/unattended-upgrades).
- **Tailscale auto-update** (`tailscale set --auto-update`). Per device, opt-in; the admin
  console's tailnet default applies to new devices only and never flips existing ones; releases
  roll out over days, not at once; `tailscale update` checks now. *Copy*: the setting is the host's,
  the hub at most suggests a default for new hosts; a staged roll-out (the hub's hosts one at a
  time); a "check now" beside the switch. [Update Tailscale](https://tailscale.com/kb/1067/update),
  [auto-update GA](https://tailscale.com/blog/auto-update-ga).
- **Docker Desktop.** "Automatically check for updates" (on: a badge on the dashboard and a note in
  the menu) and "Always download updates" (opt-in); newer versions add "Automatically update
  components" for parts that need no restart. *Copy*: a badge where the person already looks (the
  logo, the About popover) and not a pop-up; the split of what needs a restart from what does not
  (a core release whose only change is a package with no service or container could install
  without asking, later). [Docker Desktop release FAQs](https://docs.docker.com/desktop/troubleshoot-and-support/faqs/releases/),
  [Silent component updates](https://www.docker.com/blog/docker-desktop-silent-component-updates/).

Common to all five: checking is on by default and silent; installing what restarts something is
the person's choice, per device; a failure is visible where the person looks, and the previous
version stays installable.

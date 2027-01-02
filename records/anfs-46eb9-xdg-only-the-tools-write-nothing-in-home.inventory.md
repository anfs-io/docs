---
type: document
kind: findings
created_at: "2026-12-24T01:32:15+08:00"
description: "Every path a kernel or extensions tool writes under home outside XDG, with its XDG place or the program it belongs to"
generated: {by: claude-code, at: "2026-12-24T12:00:00+08:00"}
---

# Findings: the paths written in home outside XDG

For [anfs-46eb9](anfs-46eb9-xdg-only-the-tools-write-nothing-in-home.md).

A scan of kernel (main at 56a07d21) and extensions (main at dfb0613), 2026-12-24: every write
under `$HOME/` or `~/` in `distro/`, `install.sh`, `setup.d/` and every package's `home/`,
`install.sh`, `bin/` and `lib/`, every default of a setting that names a directory in home
(`WSM_SPACES_HOME`, `ANFS_WORK_HOME`, a tool's `*_HOME`), and the runbooks in the docs store's
items; runtime's Go for the same defaults. 24 paths: 7 are ours (6 moved on branch `46eb9`, 1
left for runtime), 17 another program's, which reads them only from that place.

## Ours: each to its XDG place

| # | Path | Written by | XDG place | On branch 46eb9 |
| --- | --- | --- | --- | --- |
| 1 | `~/spaces` (`WSM_SPACES_HOME`) | wsm (install, new, repo move), lib/anfs rename.sh, events.sh, dsm's stores.sh, agm's guard | `$XDG_DATA_HOME/anfs/spaces` | moved: paths.sh's `anfs_spaces_home`, every reader through it |
| 2 | `~/work` (`ANFS_WORK_HOME`) | agm work (new, add), lib/anfs work.sh, wsm rm's jobs | `$XDG_DATA_HOME/anfs/work` | moved: work.sh's `anfs_work_home` |
| 3 | `~/vaults` (`OVM_VAULTS_HOME`) | ovm new, init; the obsidian package's links | `$XDG_DATA_HOME/ovm/vaults` | moved |
| 4 | `~/mnt` (`REMOTEFS_MOUNT_HOME`) | remotefs add, mount | `$XDG_DATA_HOME/remotefs/mnt` | moved |
| 5 | `~/k61py-before.{ppm,stm,pcm,path,serve}` | anfs-k61py's runbook, step 0 (a person's commands) | `$XDG_STATE_HOME/anfs/k61py-before/` | the runbook says so; this Mac's five files are the person's to move |
| 6 | the shell's `WSM_SPACES_HOME` export | wsm's sh/20-tools/wsm.sh | (a variable, no file) | marked `WSM_SPACES_HOME_SHELL`, read from `wsm home path` |
| 7 | anfsd's plan shows `$HOME/work/<job>` as a job's directory | runtime, go/cmd/anfsd/commands.go:444 (display only: a run's real path comes from `agm work path`) | `$XDG_DATA_HOME/anfs/work` | not changed: runtime is not on this branch (a follow-up) |

Every one of 1 to 4 keeps its old place while it holds the files and the new one is empty (read
only: nothing is moved behind the person's back), so a machine set up before keeps working.
`wsm home move` moves 1 and 2 (`-n` the plan, `--back` the way back); 3 and 4 are each a `mv`
(nothing points into them but the person's own links), noted for the person.

## Another program's: written where that program reads it

Each is written only by the package that needs it, said in its plan and README, and taken out by
its remove (kernel AGENTS.md, "Every change to the machine is shown and reversible").

| # | Path | The program | Written by |
| --- | --- | --- | --- |
| 8 | `~/.ssh/known_hosts` | ssh | distro/bin/anfs's setup (a host's key, on first contact) |
| 9 | `~/.ssh/config.d/*.conf` | ssh (through anfs/ssh's `Include`) | pmm, 1password, cloud-infrastructure-manager (their `home/.ssh`) |
| 10 | `~/.claude/` (skills, settings, hooks) | Claude Code | psm (lib/anfs skill.sh), the claude package |
| 11 | `~/.claude.json` (its `projects` keys) | Claude Code | the claude package's wsm.d/claude/home, on `wsm home move` (new on this branch) |
| 12 | `~/.agents/skills/` | the harnesses' shared skills folder | psm (lib/anfs skill.sh), the claude and opencode packages |
| 13 | `~/.pi/agent/` | pi | the pi package, chorus's install |
| 14 | `~/.gemini/antigravity` | Antigravity (the skills CLI finds the IDE by it) | the antigravity package |
| 15 | `~/.gitconfig` | git (a person's identity, when they give it at setup) | the git package |
| 16 | `~/Library/LaunchAgents/*.plist` | macOS launchd | lib/anfs service.sh, rpc.sh, chorus's install |
| 17 | `~/Applications/Herdr.app` | macOS (an app bundle, no sudo) | the herdr-app package |
| 18 | `~/.avm/` | anchor's version manager | the solana package |
| 19 | `~/.bashrc`, `~/.bash_profile` | bash | the bash package |
| 20 | `~/.zshenv` | zsh (it reads `ZDOTDIR` there) | the zsh package |
| 21 | `~/.zsh_history` | zsh | zsh itself, where `HISTFILE` is unset |
| 22 | `~/.inputrc` | readline | the cli package (readline reads `INPUTRC`: it could go to `$XDG_CONFIG_HOME/readline/inputrc`, a follow-up) |
| 23 | `~/.gemrc` | RubyGems | the ruby package (RubyGems reads `GEMRC`: it could go to XDG config, a follow-up) |
| 24 | `~/.hammerspoon/` | Hammerspoon | the hammerspoon package |

## Not writes

Examples in help, READMEs and comments that name a path in home but write nothing there:
`~/bugs.md`, `~/src`, `~/Downloads`, `~/dev`, `~/models`, `~/isos`, `~/ventoy.img`, `~/build`,
and powerlevel10k's upstream template's `~/work` comments. The examples that named `~/spaces` now
say `wsm cd <space>` or `<spaces>/`.

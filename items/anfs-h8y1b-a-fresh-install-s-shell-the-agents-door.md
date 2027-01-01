---
type: item
id: anfs-h8y1b
title: "A fresh install's shell: the agents door brings anfs/zsh (or anfs/bash) for the login shell"
kind: plan
state: draft
unit_id: docs-cleanup
name: cashew
created_at: "2027-01-01T14:40:24+08:00"
generated: {by: claude, at: "2027-01-01T14:40:25+08:00"}
---

# A fresh install's shell: the agents door brings anfs/zsh (or anfs/bash) for the login shell

Seen on Cherry (clean macOS, new user, `install.sh --dev`, 2027-01-01): no door installs anfs/zsh (kernel distro/share/anfs/setup.d/*.yml, stacks/: none names it). So a fresh zsh user gets:
- no completion at all (anfs/zsh's 10-lib/completion.zsh holds compinit and the compdef queue; herdr's error, anfs-5y0ck, was the visible part);
- no PATH in a non-interactive login shell (`zsh -lc`: neither ~/.local/bin nor the package root's bin), because install.sh's line goes into ~/.zshrc only and anfs/zsh's ~/.zshenv is absent (this Mac has it, linked from anfs/zsh).

Proposed: the agents door (setup.d/agents.yml) installs anfs/zsh when the login shell is zsh (anfs/bash when bash), so every install's shell starts the same way as this Mac's.

## Log

### 2027-01-01

- landed: job cashew-shell, kernel 255b5720, extensions 0c34a83
  Q2 and Q3 built: install.sh writes a PATH-only block (# >>> anfs path >>>) at the top of ~/.zshenv, or ~/.bashrc above the interactive guard plus the login file, from the new `anfs shell path`; implode --all removes it byte for byte; --no-modify-rc prints it. install.sh --shell adds anfs/<login shell>; anfs setup offers anfs/zsh and anfs/bash unchecked (onboard.offer). Existing files kept as <file>.pre-anfs[.n], put back on remove (zsh 0.8.0, bash 0.5.0). Coordinator reran install-path 7/7, install-rc 10/10, install-brew 13/13, install-dev 7/7, extensions zsh+bash 45/45 after rebasing on c9adffa3. The kernel fix suite ran all 292 files under load and hit its hour; its failing files were rerun alone on branch and main: the same names, none new. Pushed kernel 255b5720, extensions 0c34a83. coordinator, 2027-01-01.

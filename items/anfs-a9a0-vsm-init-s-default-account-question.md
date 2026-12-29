---
type: item
id: anfs-a9a0
title: "vsm init's default-account question"
kind: task
state: done
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# vsm init's default-account question

**Done: vsm init's default-account question** (the person's live test 2026-12-15: "Default account
(personal bitwarden)" read as naming the new account; the default moved to Bitwarden): vsm 0.9.0
says why it asks, then a pick through core's `anfs_choose` (gum's picker, else a numbered list
taking the number, the name or its start), each account with its type and address, the first an
account there before; the name question says it names the new account and which are taken; the
plan's `DEFAULT account <name>: used when a command names none (was <name>)`. anfs 0.29.0: gum's
picker narrows as you type past 5 choices (`CLI_GUM_CHOOSE_MAX`), for every tool.
- **rpi-imager's profile choice** is its own numbered list (`read -r -p "Choose [1-N]"`): to
  `anfs_choose` when rpi-imager moves onto cli.sh (stack AGENTS.md: "Not yet"). No other stack
  tool asks to choose among fixed options by typed text (opm's questions are free-text names).


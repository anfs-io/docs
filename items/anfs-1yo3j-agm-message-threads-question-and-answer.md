---
type: item
id: anfs-1yo3j
title: "agm message: threads, question and answer kinds, waiting as a session state, headless never prompts"
kind: plan
state: draft
name: bay
created_at: "2026-12-24T17:18:29+08:00"
generated: {by: claude-code, at: "2026-12-24T17:18:29+08:00"}
---

# agm message: threads, question and answer kinds, waiting as a session state, headless never prompts

The person asked (2026-12-25): a headless coordinator (herdr running a harness) receives a message over the bus and acts on it; what happens when there is a back-and-forth between it and the remote caller? Found: `agm message` has no reply-to or thread, no question kind (`answer` handles approvals and dispatch only), nothing records that a session waits on an answer, and a harness's own prompts (a permission prompt, an ask-the-user dialog) in a headless session land in a pane nobody watches, so the session hangs.

**Decided:** (the person, 2026-12-25) yes to all: (1) threads: `agm message send --reply-to <id>`, `agm message ls --thread <id>`; (2) the kinds `question` and `answer`: `agm message answer <id> --text …` sends an answer that wakes the asker; (3) waiting is a session state: the asker ends its turn instead of polling, and a question past its deadline goes to the person (a message and a push); (4) a headless session never uses its harness's interactive prompts: it asks through `agm message` only (agm's coordinator instructions say so; a hook refuses the ask dialog when headless), its permissions from the run profile (anfs-qddyy, off deferred); (5) the new words (thread; the question and answer kinds) through the domain-modeling skill, settled by the person.
